"""StyliQ AI service.

Flutter  ->  this API  ->  Gemini
The Gemini key stays here; the app never sees it.
"""

import hashlib
import logging
import secrets
import time
from collections import OrderedDict

from fastapi import Depends, FastAPI, File, Header, HTTPException, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from fastapi.concurrency import run_in_threadpool

from .colors import extract_colors
from .config import Settings, get_settings
from .gemini_service import GeminiError, GeminiService, LLMClient
from .imaging import ImageError, prepare_image
from .recommender import WardrobeIncompleteError, recommend
from .schemas import (
    AnalyzeMeta,
    AnalyzeResponse,
    ColorInfo,
    GarmentAnalysis,
    ItemFields,
    RecommendRequest,
    RecommendResponse,
)

log = logging.getLogger("styliq")


class LRUCache:
    def __init__(self, size: int):
        self._size = max(1, size)
        self._data: OrderedDict[str, GarmentAnalysis] = OrderedDict()

    def get(self, key: str) -> GarmentAnalysis | None:
        value = self._data.get(key)
        if value is not None:
            self._data.move_to_end(key)
        return value

    def put(self, key: str, value: GarmentAnalysis) -> None:
        self._data[key] = value
        self._data.move_to_end(key)
        while len(self._data) > self._size:
            self._data.popitem(last=False)


def _item_fields(g: GarmentAnalysis, colors: ColorInfo) -> ItemFields:
    return ItemFields(
        category_slug=g.category.value,
        name=g.name,
        name_ar=g.name_ar,
        item_type=g.item_type,
        color_name=g.color_name or colors.primary.name,
        color_name_ar=g.color_name_ar or colors.primary.name_ar,
        color_hex=colors.primary.hex,
        secondary_color=colors.secondary.name if colors.secondary else "",
        material=g.material,
        material_ar=g.material_ar,
        pattern=g.pattern.value,
        season=g.season.value,
        style=g.style.value,
        occasion=", ".join(o.value for o in g.occasions),
        fit=g.fit.value,
        sleeves=g.sleeves.value,
    )


def create_app(llm: LLMClient | None = None, settings: Settings | None = None) -> FastAPI:
    settings = settings or get_settings()
    app = FastAPI(title="StyliQ AI Service", version="0.1.0")
    cache = LRUCache(settings.analysis_cache_size)
    holder: dict[str, LLMClient | None] = {"llm": llm}

    if settings.cors_origins:
        app.add_middleware(
            CORSMiddleware,
            allow_origins=[o.strip() for o in settings.cors_origins.split(",") if o.strip()],
            allow_methods=["GET", "POST"],
            allow_headers=["*"],
        )

    def get_llm() -> LLMClient | None:
        """Lazy: /health works even if the key is missing."""
        if holder["llm"] is None and settings.gemini_api_key:
            holder["llm"] = GeminiService(settings)
        return holder["llm"]

    def require_token(x_api_key: str | None = Header(default=None)) -> None:
        if settings.app_token and not (
            x_api_key and secrets.compare_digest(x_api_key, settings.app_token)
        ):
            raise HTTPException(status_code=401, detail="invalid_api_key")

    @app.get("/health")
    async def health() -> dict:
        return {"status": "ok", "gemini_configured": bool(settings.gemini_api_key or llm)}

    @app.post("/analyze-garment", response_model=AnalyzeResponse, dependencies=[Depends(require_token)])
    async def analyze_garment(file: UploadFile = File(...)) -> AnalyzeResponse:
        started = time.perf_counter()
        raw = await file.read(settings.max_upload_bytes + 1)
        if len(raw) > settings.max_upload_bytes:
            raise HTTPException(status_code=413, detail="file_too_large")
        try:
            prepared = prepare_image(raw, settings.image_max_side)
        except ImageError as exc:
            raise HTTPException(status_code=400, detail=f"invalid_image: {exc}") from exc

        # Colours: OpenCV, CPU-bound -> thread pool so the event loop stays free.
        colors = await run_in_threadpool(extract_colors, prepared.bgr)

        key = hashlib.sha256(prepared.jpeg).hexdigest()
        garment = cache.get(key)
        cached = garment is not None
        if garment is None:
            service = get_llm()
            if service is None:
                raise HTTPException(status_code=503, detail="gemini_not_configured")
            try:
                garment = await service.analyze_garment(prepared.jpeg)
            except GeminiError as exc:
                log.warning("analyze failed: %s", exc)
                # The app should let the user fill the fields manually.
                raise HTTPException(status_code=502, detail="ai_unavailable") from exc
            if garment.is_garment:
                cache.put(key, garment)

        if not garment.is_garment:
            raise HTTPException(status_code=422, detail="not_a_garment")

        return AnalyzeResponse(
            item=_item_fields(garment, colors),
            garment=garment,
            colors=colors,
            meta=AnalyzeMeta(
                model=getattr(get_llm(), "model", settings.gemini_model),
                cached=cached,
                duration_ms=int((time.perf_counter() - started) * 1000),
            ),
        )

    @app.post("/recommend", response_model=RecommendResponse, dependencies=[Depends(require_token)])
    async def recommend_outfits(req: RecommendRequest) -> RecommendResponse:
        try:
            return await recommend(req, get_llm())
        except WardrobeIncompleteError as exc:
            raise HTTPException(status_code=422, detail=f"wardrobe_incomplete: {exc}") from exc

    return app


app = create_app()
