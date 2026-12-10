"""Rule-based outfit scoring. No AI here: every number is explainable.

total = 35% colour harmony + 25% occasion fit + 25% weather fit + 15% style
Each component is 0..1 internally and reported as 0..100.
"""

import colorsys
from collections import Counter
from itertools import combinations
from statistics import mean

from .schemas import (
    Category,
    Occasion,
    OutfitScore,
    Preferences,
    WardrobeItem,
    Weather,
)

W_COLOR, W_OCCASION, W_WEATHER, W_STYLE = 0.35, 0.25, 0.25, 0.15

NEUTRAL_SAT = 0.18
DARK_L = 0.15
LIGHT_L = 0.88


# ------------------------------------------------------------------ colour
def _hls(hex_color: str) -> tuple[float, float, float]:
    h = hex_color.lstrip("#")
    if len(h) == 3:
        h = "".join(c * 2 for c in h)
    try:
        if len(h) != 6:
            raise ValueError
        r, g, b = (int(h[i : i + 2], 16) / 255 for i in (0, 2, 4))
    except ValueError:
        return 0.0, 0.5, 0.0  # unknown colour: treat as neutral grey
    hue, light, sat = colorsys.rgb_to_hls(r, g, b)
    return hue * 360.0, light, sat


def _is_neutral(c: tuple[float, float, float]) -> bool:
    _, light, sat = c
    return sat < NEUTRAL_SAT or light < DARK_L or light > LIGHT_L


def _hue_gap(a: float, b: float) -> float:
    d = abs(a - b) % 360
    return min(d, 360 - d)


def _pair_score(a: tuple[float, float, float], b: tuple[float, float, float]) -> float:
    na, nb = _is_neutral(a), _is_neutral(b)
    if na and nb:
        return 0.85
    if na or nb:
        return 0.90
    gap = _hue_gap(a[0], b[0])
    if gap <= 25:  # same family / analogous
        score = 0.85
    elif gap >= 150:  # complementary
        score = 0.75
    elif gap >= 100:
        score = 0.55
    else:
        score = 0.45
    if a[2] > 0.6 and b[2] > 0.6:  # two loud colours together
        score -= 0.15
    return score


def color_harmony(hexes: list[str]) -> float:
    cols = [_hls(h) for h in hexes]
    if len(cols) < 2:
        return 0.8
    score = mean(_pair_score(a, b) for a, b in combinations(cols, 2))
    families: list[float] = []
    for c in cols:
        if _is_neutral(c):
            continue
        if all(_hue_gap(c[0], f) > 30 for f in families):
            families.append(c[0])
    if len(families) >= 3:  # too many different colours
        score -= 0.15
    return max(0.0, min(1.0, score))


# ---------------------------------------------------------------- occasion
# Occasions belong to "families" so an item tagged for the office still counts
# (partially) for an interview, and free text like "Weekend Casual, Everyday"
# written by users or older app data is understood too.
_FAMILY_KEYWORDS: dict[str, tuple[str, ...]] = {
    "formal": ("work", "executive", "office", "interview", "cultural", "gala", "business", "formal"),
    "casual": ("casual", "campus", "university", "everyday", "weekend", "travel", "relaxed", "daily"),
    "evening": ("party", "soir", "date", "romantic", "gala", "evening", "dinner"),
    "sport": ("athletic", "club", "sport", "gym"),
}


def _families(text: str) -> set[str]:
    t = text.lower()
    return {fam for fam, words in _FAMILY_KEYWORDS.items() if any(w in t for w in words)}


def item_occasion_fit(item: WardrobeItem, occasion: Occasion) -> float:
    tokens = [o.strip().lower() for o in item.occasions if o.strip()]
    if not tokens:
        return 0.5
    wanted = occasion.value.lower()
    if wanted in tokens:
        return 1.0
    fam = _families(wanted)
    if any(fam & _families(t) for t in tokens):
        return 0.7
    return 0.2


def occasion_fit(items: list[WardrobeItem], occasion: Occasion) -> float:
    return mean(item_occasion_fit(i, occasion) for i in items)


# ----------------------------------------------------------------- weather
def season_ok(season: str, temp_c: float) -> float:
    s = season.lower()
    warm = "summer" in s or "spring" in s
    cold = "winter" in s or "autumn" in s or "fall" in s
    if warm == cold:  # "all-season" or unknown
        return 1.0
    if cold:
        return 1.0 if temp_c <= 18 else 0.5 if temp_c <= 24 else 0.1
    return 1.0 if temp_c >= 18 else 0.5 if temp_c >= 12 else 0.15


def needs_outerwear(weather: Weather | None) -> bool:
    if weather is None:
        return False
    wet = weather.condition in ("rain", "snow")
    return weather.temp_c < 12 or (weather.temp_c < 18 and wet)


def weather_fit(items: list[WardrobeItem], weather: Weather | None) -> float:
    if weather is None:
        return 0.7
    t = weather.temp_c
    clothes = [i for i in items if i.category not in (Category.bags, Category.accessories)]
    seasonal = mean(season_ok(i.season, t) for i in clothes) if clothes else 0.7
    has_outer = any(i.category == Category.outerwear for i in items)
    if t < 12:
        outer = 1.0 if has_outer else 0.3
    elif t < 18:
        outer = 1.0 if has_outer else 0.7
    elif t < 27:
        outer = 0.8 if has_outer else 1.0
    else:
        outer = 0.2 if has_outer else 1.0
    if weather.condition in ("rain", "snow") and not has_outer and t < 25:
        outer *= 0.8
    return 0.6 * seasonal + 0.4 * outer


# ------------------------------------------------------------------- style
_STYLE_GROUPS: dict[str, str] = {
    "casual": "casual",
    "relaxed casual": "casual",
    "minimal": "casual",
    "classic": "classic",
    "minimal classic": "classic",
    "parisian chic": "classic",
    "old money / quiet luxury": "classic",
    "elegant": "classic",
    "warm tailoring": "classic",
    "smart casual": "smart_casual",
    "modern editorial": "smart_casual",
    "formal": "formal",
    "sporty": "sporty",
    "streetwear": "streetwear",
    "avant-garde": "streetwear",
}


def _style_group(value: str) -> str:
    key = value.strip().lower()
    if key in _STYLE_GROUPS:
        return _STYLE_GROUPS[key]
    for k, grp in _STYLE_GROUPS.items():
        if k in key or key in k:
            return grp
    return key


def style_fit(items: list[WardrobeItem], prefs: Preferences) -> float:
    styles = [i.style.strip().lower() for i in items if i.style.strip()]
    if not styles:
        return 0.6
    coherence = Counter(styles).most_common(1)[0][1] / len(styles)
    if not prefs.styles:
        return coherence
    wanted_raw = {s.strip().lower() for s in prefs.styles if s.strip()}
    wanted_groups = {_style_group(s) for s in wanted_raw}
    matches = (
        sum(
            1
            for s in styles
            if s in wanted_raw or _style_group(s) in wanted_groups
        )
        / len(styles)
    )
    return 0.7 * coherence + 0.3 * matches


# ------------------------------------------------------------------- total
def score_outfit(
    items: list[WardrobeItem],
    occasion: Occasion,
    weather: Weather | None,
    prefs: Preferences,
) -> OutfitScore:
    c = color_harmony([i.color_hex for i in items])
    o = occasion_fit(items, occasion)
    w = weather_fit(items, weather)
    s = style_fit(items, prefs)
    total = W_COLOR * c + W_OCCASION * o + W_WEATHER * w + W_STYLE * s
    pct = lambda x: int(round(max(0.0, min(1.0, x)) * 100))  # noqa: E731
    return OutfitScore(total=pct(total), color=pct(c), occasion=pct(o), weather=pct(w), style=pct(s))
