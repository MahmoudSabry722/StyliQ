"""Schemas. Enum values match the strings the Flutter app already stores."""

from enum import Enum
from typing import Literal, Optional

from pydantic import BaseModel, Field, model_validator


# --------------------------------------------------------------------------
# Vocabulary (kept identical to the Flutter app: slugs, seasons, occasions)
# --------------------------------------------------------------------------
class Category(str, Enum):
    outerwear = "outerwear"
    tops = "tops"
    bottoms = "bottoms"
    dresses = "dresses"
    shoes = "shoes"
    bags = "bags"
    accessories = "accessories"


class Season(str, Enum):
    spring_summer = "Spring / Summer"
    autumn_winter = "Autumn / Winter"
    all_season = "All-Season"


class Occasion(str, Enum):
    work = "Work & Executive"
    university = "University & Campus"
    interview = "Job Interview"
    casual = "Casual Outing"
    date = "Romantic Date"
    party = "Party & Soirée"
    travel = "Travel & Transit"
    athletic = "Athletic & Club"
    cultural = "Special Cultural Event"
    gala = "Black Tie Gala"
    soiree = "Intimate Soirée"


class Pattern(str, Enum):
    solid = "Solid"
    striped = "Striped"
    checked = "Plaid / Checked"
    floral = "Floral"
    graphic = "Graphic / Print"
    textured = "Textured / Knit"
    other = "Other"


class Style(str, Enum):
    minimal_classic = "Minimal Classic"
    parisian_chic = "Parisian Chic"
    quiet_luxury = "Old Money / Quiet Luxury"
    modern_editorial = "Modern Editorial"
    relaxed_casual = "Relaxed Casual"
    avant_garde = "Avant-Garde"
    streetwear = "Streetwear"
    sporty = "Sporty"
    formal = "Formal"


class Fit(str, Enum):
    slim = "Slim"
    regular = "Regular"
    relaxed = "Relaxed"
    oversized = "Oversized"
    not_applicable = "N/A"


class Sleeves(str, Enum):
    sleeveless = "Sleeveless"
    short = "Short"
    three_quarter = "Three-quarter"
    long = "Long"
    not_applicable = "N/A"


# --------------------------------------------------------------------------
# /analyze-garment
# --------------------------------------------------------------------------
def _match_enum(enum_cls, value, fallback):
    if isinstance(value, enum_cls):
        return value.value
    if not isinstance(value, str):
        return fallback.value
    cleaned = value.strip().lower()
    if not cleaned:
        return fallback.value
    for member in enum_cls:
        if member.value.lower() == cleaned or member.name.lower() == cleaned:
            return member.value
    for member in enum_cls:
        if cleaned in member.value.lower() or member.value.lower() in cleaned:
            return member.value
    return fallback.value


class GarmentAnalysis(BaseModel):
    """What Gemini fills in from the photo (also used as its response schema)."""

    is_garment: bool
    category: Category
    item_type: str
    name: str
    name_ar: str
    color_name: str
    color_name_ar: str
    pattern: Pattern
    material: str
    material_ar: str
    season: Season
    style: Style
    occasions: list[Occasion]
    fit: Fit
    sleeves: Sleeves

    @model_validator(mode="before")
    @classmethod
    def _coerce_gemini_fields(cls, data):
        if not isinstance(data, dict):
            return data
        out = dict(data)
        for key in (
            "item_type",
            "name",
            "name_ar",
            "color_name",
            "color_name_ar",
            "material",
            "material_ar",
        ):
            if out.get(key) is None:
                out[key] = ""
        out["category"] = _match_enum(Category, out.get("category"), Category.tops)
        out["pattern"] = _match_enum(Pattern, out.get("pattern"), Pattern.other)
        out["season"] = _match_enum(Season, out.get("season"), Season.all_season)
        out["style"] = _match_enum(Style, out.get("style"), Style.minimal_classic)
        out["fit"] = _match_enum(Fit, out.get("fit"), Fit.regular)
        out["sleeves"] = _match_enum(
            Sleeves, out.get("sleeves"), Sleeves.not_applicable
        )
        raw_occ = out.get("occasions")
        if isinstance(raw_occ, list):
            parsed = []
            for entry in raw_occ:
                matched = _match_enum(Occasion, entry, Occasion.casual)
                if matched not in parsed:
                    parsed.append(matched)
            out["occasions"] = parsed or [Occasion.casual.value]
        else:
            out["occasions"] = [Occasion.casual.value]
        return out


class ColorSwatch(BaseModel):
    hex: str
    name: str
    name_ar: str
    share: float  # fraction of garment pixels, 0..1


class ColorInfo(BaseModel):
    primary: ColorSwatch
    secondary: Optional[ColorSwatch] = None
    palette: list[ColorSwatch]


class ItemFields(BaseModel):
    """Flat fields named like the `clothing_items` columns in the Flutter app."""

    category_slug: str
    name: str
    name_ar: str
    item_type: str
    color_name: str
    color_name_ar: str
    color_hex: str
    secondary_color: str
    material: str
    material_ar: str
    pattern: str
    season: str
    style: str
    occasion: str  # comma separated, like the app stores it
    fit: str
    sleeves: str


class AnalyzeMeta(BaseModel):
    model: str
    cached: bool
    duration_ms: int
    colors_source: str = "opencv"
    classification_source: str = "gemini"


class AnalyzeResponse(BaseModel):
    item: ItemFields
    garment: GarmentAnalysis
    colors: ColorInfo
    meta: AnalyzeMeta


# --------------------------------------------------------------------------
# /recommend
# --------------------------------------------------------------------------
class WardrobeItem(BaseModel):
    id: int
    name: str
    name_ar: str = ""
    category: Category
    color_hex: str = "#808080"
    color_name: str = ""
    pattern: str = "Solid"
    season: str = "All-Season"
    style: str = ""
    occasions: list[str] = Field(default_factory=list)
    material: str = ""


class Weather(BaseModel):
    temp_c: float
    condition: Literal["clear", "cloudy", "rain", "snow", "windy"] = "clear"


class Preferences(BaseModel):
    styles: list[str] = Field(default_factory=list)
    avoided_colors: list[str] = Field(default_factory=list)
    # How the user wants to feel today (Confident, Cozy, Playful, ...). Only
    # guides Gemini's choice; it never changes the validation or the scores.
    mood: str = Field(default="", max_length=30)
    directives: str = Field(default="", max_length=300)


class RecommendRequest(BaseModel):
    wardrobe: list[WardrobeItem] = Field(min_length=1, max_length=150)
    occasion: Occasion
    weather: Optional[Weather] = None
    preferences: Preferences = Field(default_factory=Preferences)
    count: int = Field(default=3, ge=1, le=5)
    language: Literal["en", "ar"] = "en"

    @model_validator(mode="after")
    def _unique_ids(self) -> "RecommendRequest":
        ids = [i.id for i in self.wardrobe]
        if len(ids) != len(set(ids)):
            raise ValueError("wardrobe item ids must be unique")
        return self


class OutfitScore(BaseModel):
    total: int
    color: int
    occasion: int
    weather: int
    style: int


class Outfit(BaseModel):
    item_ids: list[int]
    score: OutfitScore
    explanation: str
    source: Literal["gemini", "rules"]


class RecommendMeta(BaseModel):
    gemini_used: bool
    fallback_reason: Optional[str] = None
    duration_ms: int


class RecommendResponse(BaseModel):
    outfits: list[Outfit]
    meta: RecommendMeta


# What Gemini returns for /recommend (IDs only: validated by Python afterwards)
class GeminiOutfit(BaseModel):
    item_ids: list[int]
    explanation: str


class GeminiOutfits(BaseModel):
    outfits: list[GeminiOutfit]
