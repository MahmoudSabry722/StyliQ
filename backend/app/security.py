"""Production auth (Firebase ID Token verification) and rate limiting helpers."""

from collections import deque
import math
import time
from typing import Any, Callable

from fastapi import Request
from google.auth.transport import requests as google_requests
from google.oauth2 import id_token as google_id_token

TokenVerifier = Callable[[str], dict[str, Any]]


def make_firebase_verifier(project_id: str) -> TokenVerifier:
    """Returns a synchronous Firebase ID token verifier for [project_id]."""
    transport = google_requests.Request()

    def _verify(token: str) -> dict[str, Any]:
        claims = google_id_token.verify_firebase_token(
            token, transport, audience=project_id
        )
        if not isinstance(claims, dict):
            raise ValueError("invalid firebase claims")
        return claims

    return _verify


def client_ip_from_request(request: Request) -> str:
    forwarded = request.headers.get("x-forwarded-for", "")
    if forwarded:
        first = forwarded.split(",")[0].strip()
        if first:
            return first
    return request.client.host if request.client else "unknown"


class SlidingWindowRateLimiter:
    """Thread-safe-enough single-process sliding-window rate limiter."""

    def __init__(
        self,
        max_requests: int,
        window_s: int,
        clock: Callable[[], float] = time.monotonic,
    ):
        self._max = max_requests
        self._window = max(1, window_s)
        self._clock = clock
        self._hits: dict[str, deque[float]] = {}

    def check(self, key: str) -> int | None:
        """Records one hit for [key]. Returns Retry-After seconds if limited."""
        if self._max <= 0:
            return None
        now = self._clock()
        cutoff = now - self._window
        bucket = self._hits.setdefault(key, deque())
        while bucket and bucket[0] <= cutoff:
            bucket.popleft()
        if len(bucket) >= self._max:
            retry_after = max(1, math.ceil(bucket[0] + self._window - now))
            return retry_after
        bucket.append(now)
        return None
