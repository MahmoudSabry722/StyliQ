import cv2
import numpy as np
import pytest
from fastapi.testclient import TestClient

from app.config import Settings
from app.gemini_service import GeminiError
from app.main import create_app
from app.schemas import (
    Category,
    Fit,
    GarmentAnalysis,
    GeminiOutfit,
    GeminiOutfits,
    Occasion,
    Pattern,
    Season,
    Sleeves,
    Style,
    WardrobeItem,
)


class FakeLLM:
    model = "fake-model"

    def __init__(self, outfits=None, garment=None, fail=False):
        self.outfits = outfits or []
        self.garment = garment or GarmentAnalysis(
            is_garment=True,
            category=Category.tops,
            item_type="Cotton Tee",
            name="Red Cotton Tee",
            name_ar="تيشيرت قطن أحمر",
            color_name="Brick Red",
            color_name_ar="أحمر طوبي",
            pattern=Pattern.solid,
            material="Cotton",
            material_ar="قطن",
            season=Season.all_season,
            style=Style.relaxed_casual,
            occasions=[Occasion.casual, Occasion.university],
            fit=Fit.regular,
            sleeves=Sleeves.short,
        )
        self.fail = fail
        self.analyze_calls = 0

    async def analyze_garment(self, jpeg):
        self.analyze_calls += 1
        if self.fail:
            raise GeminiError("boom")
        return self.garment

    async def suggest_outfits(self, wardrobe, occasion, weather, prefs, count, language):
        if self.fail:
            raise GeminiError("boom")
        return GeminiOutfits(outfits=[GeminiOutfit(item_ids=i, explanation=e) for i, e in self.outfits])


def item(id, name, cat, hex_, color, occasions, season="All-Season", style="Minimal Classic"):
    return WardrobeItem(
        id=id, name=name, category=cat, color_hex=hex_, color_name=color,
        occasions=occasions, season=season, style=style,
    )


WORK = [Occasion.work.value, Occasion.interview.value]
CASUAL = [Occasion.casual.value]


@pytest.fixture
def wardrobe():
    c = Category
    return [
        item(1, "White Shirt", c.tops, "#F5F5F5", "White", WORK),
        item(2, "Navy Trousers", c.bottoms, "#1F2A44", "Navy", WORK),
        item(3, "Red Tee", c.tops, "#C0392B", "Red", CASUAL, style="Relaxed Casual"),
        item(4, "Blue Jeans", c.bottoms, "#2F5DA8", "Blue", CASUAL, style="Relaxed Casual"),
        item(5, "Black Loafers", c.shoes, "#1A1A1A", "Black", WORK),
        item(6, "White Sneakers", c.shoes, "#FFFFFF", "White", CASUAL, style="Relaxed Casual"),
        item(7, "Camel Coat", c.outerwear, "#C19A6B", "Camel", WORK, season="Autumn / Winter"),
        item(8, "Green Dress", c.dresses, "#3E8E41", "Green", [Occasion.party.value]),
        item(9, "Neon Orange Top", c.tops, "#FF6A00", "Neon Orange", CASUAL),
    ]


def make_photo(bg=(200, 200, 200), fg=(40, 40, 200), size=400) -> bytes:
    """Plain background with a coloured 'garment' (BGR) and a bit of noise."""
    img = np.full((size, size, 3), bg, np.uint8)
    cv2.rectangle(img, (100, 80), (300, 340), fg, -1)
    noise = np.random.default_rng(1).normal(0, 4, img.shape)
    img = np.clip(img.astype(np.float32) + noise, 0, 255).astype(np.uint8)
    ok, enc = cv2.imencode(".jpg", img)
    assert ok
    return enc.tobytes()


@pytest.fixture
def client_factory():
    def _make(llm=None, token_verifier=None, **settings_kwargs):
        settings = Settings(gemini_api_key="", **settings_kwargs)
        return TestClient(
            create_app(llm=llm, settings=settings, token_verifier=token_verifier)
        )
    return _make
