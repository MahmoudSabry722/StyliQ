"""Recommendation pipeline.

1. Gemini proposes outfits as lists of wardrobe IDs (+ a short explanation).
2. Python validates every one: IDs exist, no duplicates, wearable structure,
   no avoided colours. Missing shoes / outerwear are added deterministically.
3. Python scores and ranks all outfits with the same explainable formula.
4. If Gemini fails or gives too few valid outfits, a rule-based generator
   fills in, so the app always gets an answer.
"""

import logging
import time

from .gemini_service import GeminiError, LLMClient
from .outfits import (
    complete_outfit,
    composition_ok,
    explain,
    generate_rule_based,
    is_avoided,
    sort_for_display,
)
from .schemas import (
    Category,
    Outfit,
    RecommendMeta,
    RecommendRequest,
    RecommendResponse,
)
from .scoring import score_outfit

log = logging.getLogger("styliq.recommender")


class WardrobeIncompleteError(ValueError):
    """Not enough pieces to make any outfit."""


def _has_base(pool) -> bool:
    cats = {i.category for i in pool}
    return Category.dresses in cats or (Category.tops in cats and Category.bottoms in cats)


async def recommend(req: RecommendRequest, llm: LLMClient | None) -> RecommendResponse:
    started = time.perf_counter()
    pool = [i for i in req.wardrobe if not is_avoided(i, req.preferences.avoided_colors)]
    if not _has_base(pool):
        raise WardrobeIncompleteError(
            "need a dress, or a top and a bottom (after removing avoided colours)"
        )
    by_id = {i.id: i for i in pool}

    candidates: dict[frozenset[int], Outfit] = {}
    gemini_used = False
    fallback_reason: str | None = None

    # 1) + 2) + 3): Gemini proposals, validated and scored by Python
    if llm is None:
        fallback_reason = "gemini_not_configured"
    else:
        try:
            proposed = await llm.suggest_outfits(
                pool, req.occasion, req.weather, req.preferences, req.count, req.language
            )
            gemini_used = True
            for p in proposed.outfits:
                ids = list(dict.fromkeys(p.item_ids))  # drop duplicates, keep order
                if not ids or any(i not in by_id for i in ids):
                    continue  # hallucinated id -> reject the whole outfit
                items = [by_id[i] for i in ids]
                if not composition_ok(items):
                    continue
                items = sort_for_display(complete_outfit(items, pool, req))
                key = frozenset(i.id for i in items)
                if key in candidates:
                    continue
                score = score_outfit(items, req.occasion, req.weather, req.preferences)
                text = p.explanation.strip()[:300] or explain(items, score, req)
                candidates[key] = Outfit(
                    item_ids=[i.id for i in items],
                    score=score,
                    explanation=text,
                    source="gemini",
                )
        except GeminiError as exc:
            fallback_reason = str(exc)
            log.warning("Gemini unavailable, using rules: %s", exc)

    # 4) rules fill any gap (or everything, when Gemini failed)
    if len(candidates) < req.count:
        if fallback_reason is None and gemini_used:
            fallback_reason = "gemini_returned_too_few_valid_outfits"
        for items, score in generate_rule_based(pool, req):
            key = frozenset(i.id for i in items)
            if key in candidates:
                continue
            items = sort_for_display(items)
            candidates[key] = Outfit(
                item_ids=[i.id for i in items],
                score=score,
                explanation=explain(items, score, req),
                source="rules",
            )
            if len(candidates) >= req.count * 2:
                break

    ranked = sorted(candidates.values(), key=lambda o: o.score.total, reverse=True)
    return RecommendResponse(
        outfits=ranked[: req.count],
        meta=RecommendMeta(
            gemini_used=gemini_used,
            fallback_reason=fallback_reason,
            duration_ms=int((time.perf_counter() - started) * 1000),
        ),
    )
