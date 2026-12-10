import pytest

from app.colors import extract_colors
from app.imaging import ImageError, prepare_image
from app.outfits import composition_ok, is_avoided
from app.schemas import Category, Occasion, Preferences, Weather
from app.scoring import color_harmony, needs_outerwear, season_ok, weather_fit
from tests.conftest import item, make_photo


# ---------------------------------------------------------------- colours
def test_dominant_colour_is_the_garment_not_the_background():
    img = prepare_image(make_photo(bg=(200, 200, 200), fg=(40, 40, 200)))  # red in BGR
    colors = extract_colors(img.bgr)
    r = int(colors.primary.hex[1:3], 16)
    g = int(colors.primary.hex[3:5], 16)
    b = int(colors.primary.hex[5:7], 16)
    assert r > 140 and g < 90 and b < 90, colors.primary
    assert colors.primary.name in {"Red", "Burgundy", "Orange"}
    assert colors.primary.share > 0.5


def test_works_on_dark_background_and_light_garment():
    img = prepare_image(make_photo(bg=(30, 30, 30), fg=(235, 235, 235)))
    assert extract_colors(img.bgr).primary.name in {"White", "Ivory", "Light Grey"}


def test_rejects_garbage_and_tiny_images():
    with pytest.raises(ImageError):
        prepare_image(b"not an image")
    with pytest.raises(ImageError):
        prepare_image(b"")


def test_large_images_are_downscaled():
    big = make_photo(size=2400)
    prepared = prepare_image(big, max_side=1024)
    assert max(prepared.bgr.shape[:2]) == 1024


# ---------------------------------------------------------------- scoring
def test_neutrals_beat_clashing_loud_colours():
    calm = color_harmony(["#F5F5F5", "#1F2A44", "#1A1A1A"])
    loud = color_harmony(["#FF0000", "#00FF00", "#0000FF"])
    assert calm > loud
    assert 0 <= loud <= 1 and 0 <= calm <= 1


def test_invalid_hex_does_not_crash():
    assert 0 <= color_harmony(["nope", "#12"]) <= 1


def test_season_logic():
    assert season_ok("Autumn / Winter", 8) == 1.0
    assert season_ok("Autumn / Winter", 32) < 0.2
    assert season_ok("Spring / Summer", 30) == 1.0
    assert season_ok("All-Season", 30) == 1.0
    assert season_ok("Fall / Winter", 5) == 1.0


def test_cold_weather_wants_outerwear(wardrobe):
    base = [wardrobe[0], wardrobe[1]]
    with_coat = base + [wardrobe[6]]
    cold = Weather(temp_c=8)
    hot = Weather(temp_c=34)
    assert weather_fit(with_coat, cold) > weather_fit(base, cold)
    assert weather_fit(base, hot) > weather_fit(with_coat, hot)
    assert needs_outerwear(cold) and not needs_outerwear(hot)
    assert needs_outerwear(Weather(temp_c=15, condition="rain"))


# ----------------------------------------------------------- composition
def test_composition_rules(wardrobe):
    shirt, trousers, red, jeans, loafers, sneakers, coat, dress, neon = wardrobe
    assert composition_ok([shirt, trousers])
    assert composition_ok([dress, loafers])
    assert not composition_ok([shirt])  # no bottom
    assert not composition_ok([shirt, red, trousers])  # two tops
    assert not composition_ok([dress, shirt])  # dress + top
    assert not composition_ok([shirt, trousers, loafers, sneakers])  # two shoes


def test_avoided_colours(wardrobe):
    neon = wardrobe[8]
    assert is_avoided(neon, ["neon"])
    assert is_avoided(neon, ["Neon Orange"])
    assert not is_avoided(wardrobe[0], ["neon"])
    assert not is_avoided(neon, ["", "  "])


def test_secondary_colour_is_detected_on_two_tone_garment():
    import cv2, numpy as np
    img = np.full((400, 400, 3), 210, np.uint8)
    cv2.rectangle(img, (80, 60), (320, 230), (40, 40, 200), -1)   # red (BGR) top part
    cv2.rectangle(img, (80, 230), (320, 350), (160, 60, 20), -1)  # blue bottom part
    ok, enc = cv2.imencode(".jpg", img)
    colors = extract_colors(prepare_image(enc.tobytes()).bgr)
    assert colors.secondary is not None
    got = {colors.primary.name, colors.secondary.name}
    assert "Red" in got and got & {"Blue", "Navy"}, got
    assert colors.primary.hex != colors.secondary.hex


def test_occasion_families_give_partial_credit(wardrobe):
    from app.schemas import Occasion
    from app.scoring import item_occasion_fit
    office = wardrobe[0]  # tagged Work & Executive / Job Interview
    assert item_occasion_fit(office, Occasion.work) == 1.0
    assert item_occasion_fit(office, Occasion.cultural) == 0.7   # same "formal" family
    assert item_occasion_fit(office, Occasion.athletic) == 0.2
    free = item(99, "Hoodie", Category.tops, "#808080", "Grey", ["Weekend Casual, Everyday"])
    assert item_occasion_fit(free, Occasion.casual) == 0.7
    assert item_occasion_fit(free, Occasion.gala) == 0.2
    assert item_occasion_fit(item(98, "x", Category.tops, "#000", "Black", []), Occasion.gala) == 0.5
