"""Runtime settings, read from environment variables or a local .env file."""

from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    # Gemini. The key lives ONLY on the server, never in the Flutter app.
    gemini_api_key: str = ""
    # Model names change over time: verify the current one in Google AI Studio.
    gemini_model: str = "gemini-3.8-flash"
    gemini_timeout_s: int = 30
    gemini_max_retries: int = 2

    # Uploads
    max_upload_mb: int = 8
    image_max_side: int = 1024  # longest side sent to Gemini, in pixels

    # Caching of garment analyses (keyed by image hash)
    analysis_cache_size: int = 256

    # Optional shared secret. If set, clients must send it as `X-API-Key`.
    # (Better next step: verify Firebase ID tokens instead.)
    app_token: str = ""

    # Comma separated origins, only needed if you run Flutter Web.
    cors_origins: str = ""

    @property
    def max_upload_bytes(self) -> int:
        return self.max_upload_mb * 1024 * 1024


@lru_cache
def get_settings() -> Settings:
    return Settings()
