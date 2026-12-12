"""StyliQ AI service.

Flutter  ->  this API  ->  Gemini
The Gemini key stays here; the app never sees it.
"""

import hashlib
import logging
import secrets
import time
from collections import OrderedDict

from fastapi import Depends, FastAPI, File, Header, HTTPException, Request, UploadFile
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
from .security import (
    SlidingWindowRateLimiter,
    TokenVerifier,
    client_ip_from_request,
    make_firebase_verifier,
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


def create_app(
    llm: LLMClient | None = None,
    settings: Settings | None = None,
    token_verifier: TokenVerifier | None = None,
) -> FastAPI:
    settings = settings or get_settings()
    app = FastAPI(title="StyliQ AI Service", version="0.1.0")
    cache = LRUCache(settings.analysis_cache_size)
    holder: dict[str, LLMClient | None] = {"llm": llm}
    verifier: TokenVerifier | None = token_verifier or (
        make_firebase_verifier(settings.firebase_project_id)
        if settings.firebase_project_id
        else None
    )
    limiter = SlidingWindowRateLimiter(
        max_requests=settings.rate_limit_requests,
        window_s=settings.rate_limit_window_s,
    )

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

    async def require_access(
        request: Request,
        authorization: str | None = Header(default=None),
        x_api_key: str | None = Header(default=None),
    ) -> None:
        ip = client_ip_from_request(request)
        subject: str | None = None

        bearer = ""
        if authorization and authorization.lower().startswith("bearer "):
            bearer = authorization[7:].strip()

        if bearer and verifier is not None:
            try:
                claims = await run_in_threadpool(verifier, bearer)
            except Exception as exc:
                raise HTTPException(
                    status_code=401, detail="invalid_firebase_token"
                ) from exc
            uid = str(
                claims.get("uid") or claims.get("sub") or claims.get("user_id") or ""
            ).strip()
            if not uid:
                raise HTTPException(status_code=401, detail="invalid_firebase_token")
            subject = f"user:{uid}"
        elif settings.require_firebase_auth:
            raise HTTPException(status_code=401, detail="firebase_auth_required")
        elif settings.app_token:
            if not (x_api_key and secrets.compare_digest(x_api_key, settings.app_token)):
                raise HTTPException(status_code=401, detail="invalid_api_key")
            subject = f"ip:{ip}"
        elif verifier is not None:
            raise HTTPException(status_code=401, detail="missing_auth_token")
        else:
            subject = f"ip:{ip}"

        retry_after = limiter.check(subject)
        if retry_after is not None:
            raise HTTPException(
                status_code=429,
                detail="rate_limited",
                headers={"Retry-After": str(retry_after)},
            )

    @app.get("/health")
    async def health() -> dict:
        return {
            "status": "ok",
            "gemini_configured": bool(settings.gemini_api_key or llm),
            "firebase_auth_enabled": verifier is not None,
        }

    @app.post("/analyze-garment", response_model=AnalyzeResponse, dependencies=[Depends(require_access)])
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

    @app.post("/recommend", response_model=RecommendResponse, dependencies=[Depends(require_access)])
    async def recommend_outfits(req: RecommendRequest) -> RecommendResponse:
        try:
            return await recommend(req, get_llm())
        except WardrobeIncompleteError as exc:
            raise HTTPException(status_code=422, detail=f"wardrobe_incomplete: {exc}") from exc

    return app


app = create_app()
