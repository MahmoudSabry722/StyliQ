"""Outfit structure: validation, completion, a rule-based generator and explanations."""

from collections import Counter

from .schemas import Category, Occasion, OutfitScore, RecommendRequest, WardrobeItem
from .scoring import (
    item_occasion_fit,
    needs_outerwear,
    score_outfit,
    season_ok,
)

DISPLAY_ORDER = {
    Category.outerwear: 0,
    Category.dresses: 1,
    Category.tops: 1,
    Category.bottoms: 2,
    Category.shoes: 3,
    Category.bags: 4,
    Category.accessories: 5,
}

OCCASION_AR = {
    Occasion.work: "العمل",
    Occasion.university: "الجامعة",
    Occasion.interview: "مقابلة العمل",
    Occasion.casual: "الخروجة العادية",
    Occasion.date: "الموعد الرومانسي",
    Occasion.party: "السهرة",
    Occasion.travel: "السفر",
    Occasion.athletic: "النادي والرياضة",
    Occasion.cultural: "الفعالية الثقافية",
    Occasion.gala: "الحفل الرسمي",
    Occasion.soiree: "الأمسية الخاصة",
}


def is_avoided(item: WardrobeItem, avoided: list[str]) -> bool:
    text = f"{item.color_name} {item.name}".lower()
    return any(a.strip() and a.strip().lower() in text for a in avoided)


def composition_ok(items: list[WardrobeItem]) -> bool:
    """A wearable base (dress, or top+bottom) with no duplicated categories."""
    cats = Counter(i.category for i in items)
    for single in (
        Category.outerwear,
        Category.tops,
        Category.bottoms,
        Category.dresses,
        Category.shoes,
        Category.bags,
    ):
        if cats[single] > 1:
            return False
    if cats[Category.accessories] > 2:
        return False
    has_dress = cats[Category.dresses] == 1
    if has_dress and (cats[Category.tops] or cats[Category.bottoms]):
        return False
    return has_dress or (cats[Category.tops] == 1 and cats[Category.bottoms] == 1)


def complete_outfit(
    items: list[WardrobeItem], pool: list[WardrobeItem], req: RecommendRequest
) -> list[WardrobeItem]:
    """Add shoes (always) and outerwear (when cold/wet) if the outfit lacks them.

    Picks the candidate that gives the best overall score, so a missing piece is
    filled deterministically instead of trusting the model.
    """
    out = list(items)
    present = {i.category for i in out}
    wants = [
        (Category.shoes, True),
        (Category.outerwear, needs_outerwear(req.weather)),
    ]
    for cat, needed in wants:
        if not needed or cat in present:
            continue
        options = [p for p in pool if p.category == cat]
        if not options:
            continue
        best = max(
            options,
            key=lambda p: score_outfit(out + [p], req.occasion, req.weather, req.preferences).total,
        )
        out.append(best)
        present.add(cat)
    return out


def sort_for_display(items: list[WardrobeItem]) -> list[WardrobeItem]:
    return sorted(items, key=lambda i: DISPLAY_ORDER[i.category])


def _prior(item: WardrobeItem, req: RecommendRequest) -> float:
    t = req.weather.temp_c if req.weather else 20.0
    return 0.5 * item_occasion_fit(item, req.occasion) + 0.5 * season_ok(item.season, t)


def generate_rule_based(
    pool: list[WardrobeItem], req: RecommendRequest, per_category: int = 8
) -> list[tuple[list[WardrobeItem], OutfitScore]]:
    """Fallback / filler generator: best-prior items per category, then combine."""
    by_cat: dict[Category, list[WardrobeItem]] = {}
    for item in pool:
        by_cat.setdefault(item.category, []).append(item)
    for cat in by_cat:
        by_cat[cat] = sorted(by_cat[cat], key=lambda i: _prior(i, req), reverse=True)[
            :per_category
        ]

    bases: list[list[WardrobeItem]] = [[d] for d in by_cat.get(Category.dresses, [])]
    for top in by_cat.get(Category.tops, []):
        for bottom in by_cat.get(Category.bottoms, []):
            bases.append([top, bottom])

    seen: set[frozenset[int]] = set()
    results: list[tuple[list[WardrobeItem], OutfitScore]] = []
    for base in bases:
        items = complete_outfit(base, pool, req)
        key = frozenset(i.id for i in items)
        if key in seen or not composition_ok(items):
            continue
        seen.add(key)
        results.append(
            (items, score_outfit(items, req.occasion, req.weather, req.preferences))
        )
    results.sort(key=lambda r: r[1].total, reverse=True)
    return results


def explain(items: list[WardrobeItem], score: OutfitScore, req: RecommendRequest) -> str:
    ar = req.language == "ar"
    names = " + ".join(
        (i.name_ar if ar and i.name_ar else i.name) for i in sort_for_display(items)
    )
    t = req.weather.temp_c if req.weather else None
    has_outer = any(i.category == Category.outerwear for i in items)

    if ar:
        color = (
            "الألوان متناسقة مع بعض" if score.color >= 80
            else "في تباين بسيط في الألوان" if score.color >= 60
            else "مزيج ألوان جريء"
        )
        weather = ""
        if t is not None:
            weather = f" مناسب لجو {t:.0f}°" + (" مع طبقة خارجية." if has_outer else ".")
        return f"لمناسبة {OCCASION_AR[req.occasion]}: {names}. {color}.{weather}"

    color = (
        "The colours sit well together" if score.color >= 80
        else "A little colour contrast" if score.color >= 60
        else "A bold colour mix"
    )
    weather = ""
    if t is not None:
        weather = f" Suited to {t:.0f}°C" + (" with an outer layer." if has_outer else ".")
    return f"For {req.occasion.value}: {names}. {color}.{weather}"
