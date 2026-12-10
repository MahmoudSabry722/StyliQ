"""Thin wrapper around the Gemini API (google-genai SDK).

* Structured output: Gemini must answer in JSON matching a Pydantic schema.
* Retries with backoff on rate limits / transient server errors.
* Every failure is turned into GeminiError so callers can fall back.
"""

import asyncio
import logging
from typing import Protocol, TypeVar

from google import genai
from google.genai import errors, types
from pydantic import BaseModel, ValidationError

from . import prompts
from .config import Settings
from .schemas import (
    GarmentAnalysis,
    GeminiOutfits,
    Occasion,
    Preferences,
    WardrobeItem,
    Weather,
)

log = logging.getLogger("styliq.gemini")
T = TypeVar("T", bound=BaseModel)

RETRYABLE = {429, 500, 502, 503, 504}


class GeminiError(RuntimeError):
    """Gemini call failed. The message is safe to show in logs/clients."""


class LLMClient(Protocol):
    """Interface the rest of the app depends on (easy to fake in tests)."""

    model: str

    async def analyze_garment(self, jpeg: bytes) -> GarmentAnalysis: ...

    async def suggest_outfits(
        self,
        wardrobe: list[WardrobeItem],
        occasion: Occasion,
        weather: Weather | None,
        prefs: Preferences,
        count: int,
        language: str,
    ) -> GeminiOutfits: ...


class GeminiService:
    def __init__(self, settings: Settings):
        if not settings.gemini_api_key:
            raise GeminiError("GEMINI_API_KEY is not configured")
        self.model = settings.gemini_model
        self._retries = settings.gemini_max_retries
        self._client = genai.Client(
            api_key=settings.gemini_api_key,
            http_options=types.HttpOptions(timeout=settings.gemini_timeout_s * 1000),
        )

    async def _generate(
        self, contents: list | str, schema: type[T], system: str
    ) -> T:
        config = types.GenerateContentConfig(
            system_instruction=system,
            response_mime_type="application/json",
            response_schema=schema,
            temperature=0.2,
        )
        for attempt in range(self._retries + 1):
            try:
                resp = await self._client.aio.models.generate_content(
                    model=self.model, contents=contents, config=config
                )
                text = (resp.text or "").strip()
                if not text:
                    raise GeminiError("empty response from Gemini")
                if text.startswith("```"):
                    lines = text.splitlines()
                    if len(lines) >= 3 and lines[-1].strip().startswith("```"):
                        text = "\n".join(lines[1:-1]).strip()
                return schema.model_validate_json(text)
            except GeminiError:
                raise
            except ValidationError as exc:
                raise GeminiError("Gemini returned an invalid structure") from exc
            except errors.APIError as exc:
                if exc.code in RETRYABLE and attempt < self._retries:
                    delay = 0.8 * (2**attempt)
                    log.warning("Gemini %s, retrying in %.1fs", exc.code, delay)
                    await asyncio.sleep(delay)
                    continue
                raise GeminiError(f"Gemini API error {exc.code}") from exc
            except Exception as exc:  # timeouts, network, blocked content...
                raise GeminiError(f"Gemini call failed: {type(exc).__name__}") from exc
        raise GeminiError("Gemini call failed")  # pragma: no cover

    async def analyze_garment(self, jpeg: bytes) -> GarmentAnalysis:
        contents = [
            types.Part.from_bytes(data=jpeg, mime_type="image/jpeg"),
            prompts.analyze_prompt(),
        ]
        return await self._generate(contents, GarmentAnalysis, prompts.ANALYZE_SYSTEM)

    async def suggest_outfits(
        self,
        wardrobe: list[WardrobeItem],
        occasion: Occasion,
        weather: Weather | None,
        prefs: Preferences,
        count: int,
        language: str,
    ) -> GeminiOutfits:
        prompt = prompts.recommend_prompt(
            wardrobe, occasion, weather, prefs, count, language
        )
        return await self._generate(prompt, GeminiOutfits, prompts.RECOMMEND_SYSTEM)
