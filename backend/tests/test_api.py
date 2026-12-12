from app.schemas import Category
from tests.conftest import FakeLLM, make_photo


def _wardrobe_json(wardrobe):
    return [w.model_dump(mode="json") for w in wardrobe]


# ---------------------------------------------------------------- health
def test_health_works_without_key(client_factory):
    r = client_factory().get("/health")
    assert r.status_code == 200 and r.json()["gemini_configured"] is False


# -------------------------------------------------------------- analyze
def test_analyze_combines_gemini_and_opencv(client_factory):
    llm = FakeLLM()
    c = client_factory(llm)
    r = c.post("/analyze-garment", files={"file": ("a.jpg", make_photo(), "image/jpeg")})
    assert r.status_code == 200, r.text
    body = r.json()
    # classification from Gemini, hex from OpenCV
    assert body["item"]["category_slug"] == "tops"
    assert body["item"]["name"] == "Red Cotton Tee"
    assert body["item"]["occasion"] == "Casual Outing, University & Campus"
    assert body["item"]["color_hex"].startswith("#") and len(body["item"]["color_hex"]) == 7
    assert body["colors"]["primary"]["share"] > 0.4
    assert body["meta"]["classification_source"] == "gemini"
    assert body["meta"]["colors_source"] == "opencv"


def test_same_photo_is_cached(client_factory):
    llm = FakeLLM()
    c = client_factory(llm)
    photo = make_photo()
    first = c.post("/analyze-garment", files={"file": ("a.jpg", photo, "image/jpeg")}).json()
    second = c.post("/analyze-garment", files={"file": ("a.jpg", photo, "image/jpeg")}).json()
    assert llm.analyze_calls == 1
    assert first["meta"]["cached"] is False and second["meta"]["cached"] is True


def test_analyze_error_paths(client_factory):
    c = client_factory(FakeLLM())
    assert c.post("/analyze-garment", files={"file": ("x.txt", b"hello", "text/plain")}).status_code == 400
    big = client_factory(FakeLLM(), max_upload_mb=1)
    assert big.post("/analyze-garment", files={"file": ("a.jpg", b"0" * (1024 * 1024 + 5), "image/jpeg")}).status_code == 413

    down = client_factory(FakeLLM(fail=True))
    r = down.post("/analyze-garment", files={"file": ("a.jpg", make_photo(), "image/jpeg")})
    assert r.status_code == 502 and r.json()["detail"] == "ai_unavailable"

    nokey = client_factory(None)
    r = nokey.post("/analyze-garment", files={"file": ("a.jpg", make_photo(), "image/jpeg")})
    assert r.status_code == 503


def test_not_a_garment_is_rejected(client_factory):
    from app.schemas import GarmentAnalysis
    llm = FakeLLM()
    llm.garment = llm.garment.model_copy(update={"is_garment": False})
    r = client_factory(llm).post("/analyze-garment", files={"file": ("a.jpg", make_photo(), "image/jpeg")})
    assert r.status_code == 422 and r.json()["detail"] == "not_a_garment"


def test_api_key_is_enforced_when_configured(client_factory):
    c = client_factory(FakeLLM(), app_token="s3cret")
    files = {"file": ("a.jpg", make_photo(), "image/jpeg")}
    assert c.post("/analyze-garment", files=files).status_code == 401
    assert c.post("/analyze-garment", files=files, headers={"X-API-Key": "wrong"}).status_code == 401
    assert c.post("/analyze-garment", files=files, headers={"X-API-Key": "s3cret"}).status_code == 200


def test_firebase_bearer_token_auth_and_rate_limit(client_factory):
    def fake_verifier(token: str):
        if token == "good-user-1":
            return {"sub": "uid-1"}
        if token == "good-user-2":
            return {"sub": "uid-2"}
        raise ValueError("bad token")

    c = client_factory(
        FakeLLM(),
        token_verifier=fake_verifier,
        require_firebase_auth=True,
        rate_limit_requests=2,
        rate_limit_window_s=60,
    )
    files = {"file": ("a.jpg", make_photo(), "image/jpeg")}

    # Missing or invalid token -> 401
    assert c.post("/analyze-garment", files=files).status_code == 401
    assert c.post("/analyze-garment", files=files, headers={"Authorization": "Bearer bad"}).status_code == 401

    # Valid user 1 gets 2 requests then 429 on 3rd
    h1 = {"Authorization": "Bearer good-user-1"}
    assert c.post("/analyze-garment", files=files, headers=h1).status_code == 200
    assert c.post("/analyze-garment", files=files, headers=h1).status_code == 200
    r_limited = c.post("/analyze-garment", files=files, headers=h1)
    assert r_limited.status_code == 429
    assert int(r_limited.headers["Retry-After"]) >= 1

    # Separate Firebase user has an independent quota
    h2 = {"Authorization": "Bearer good-user-2"}
    assert c.post("/analyze-garment", files=files, headers=h2).status_code == 200


def test_single_dress_wardrobe_is_accepted(client_factory, wardrobe):
    dress = next(w for w in wardrobe if w.category == Category.dresses)
    r = client_factory(None).post("/recommend", json=_req([dress], count=1))
    assert r.status_code == 200
    assert r.json()["outfits"]


# ------------------------------------------------------------- recommend
def _req(wardrobe, **over):
    body = {"wardrobe": _wardrobe_json(wardrobe), "occasion": "Work & Executive", "count": 3}
    body.update(over)
    return body


def test_gemini_proposals_are_validated(client_factory, wardrobe):
    llm = FakeLLM(outfits=[
        ([1, 2, 999], "hallucinated id"),     # unknown id -> rejected
        ([1, 3, 2], "two tops"),               # invalid composition -> rejected
        ([1, 2, 5], "Crisp and professional."),  # valid
    ])
    r = client_factory(llm).post("/recommend", json=_req(wardrobe))
    assert r.status_code == 200, r.text
    body = r.json()
    gemini = [o for o in body["outfits"] if o["source"] == "gemini"]
    assert len(gemini) == 1
    assert set(gemini[0]["item_ids"]) == {1, 2, 5}
    assert gemini[0]["explanation"] == "Crisp and professional."
    # every returned outfit only references real items and is sorted by score
    ids = {w.id for w in wardrobe}
    for o in body["outfits"]:
        assert set(o["item_ids"]) <= ids
        assert 0 <= o["score"]["total"] <= 100
    totals = [o["score"]["total"] for o in body["outfits"]]
    assert totals == sorted(totals, reverse=True)
    assert body["meta"]["gemini_used"] is True


def test_rules_fallback_when_gemini_is_down(client_factory, wardrobe):
    r = client_factory(FakeLLM(fail=True)).post("/recommend", json=_req(wardrobe))
    body = r.json()
    assert r.status_code == 200
    assert body["meta"]["gemini_used"] is False
    assert body["meta"]["fallback_reason"]
    assert len(body["outfits"]) == 3
    assert all(o["source"] == "rules" for o in body["outfits"])


def test_works_with_no_gemini_configured(client_factory, wardrobe):
    r = client_factory(None).post("/recommend", json=_req(wardrobe))
    assert r.status_code == 200
    assert r.json()["meta"]["fallback_reason"] == "gemini_not_configured"


def test_cold_weather_adds_outerwear_and_shoes(client_factory, wardrobe):
    cats = {w.id: w.category for w in wardrobe}
    r = client_factory(FakeLLM(outfits=[([1, 2], "x")])).post(
        "/recommend", json=_req(wardrobe, weather={"temp_c": 6, "condition": "clear"})
    )
    for o in r.json()["outfits"]:
        kinds = {cats[i] for i in o["item_ids"]}
        assert Category.outerwear in kinds, o
        assert Category.shoes in kinds, o


def test_hot_weather_skips_the_coat(client_factory, wardrobe):
    cats = {w.id: w.category for w in wardrobe}
    r = client_factory(None).post(
        "/recommend", json=_req(wardrobe, weather={"temp_c": 35, "condition": "clear"})
    )
    for o in r.json()["outfits"]:
        assert Category.outerwear not in {cats[i] for i in o["item_ids"]}


def test_avoided_colours_never_appear(client_factory, wardrobe):
    llm = FakeLLM(outfits=[([9, 2], "uses the avoided top")])
    r = client_factory(llm).post(
        "/recommend",
        json=_req(wardrobe, occasion="Casual Outing", preferences={"avoided_colors": ["Neon"]}),
    )
    for o in r.json()["outfits"]:
        assert 9 not in o["item_ids"]


def test_arabic_explanations_for_rule_outfits(client_factory, wardrobe):
    r = client_factory(None).post("/recommend", json=_req(wardrobe, language="ar"))
    text = r.json()["outfits"][0]["explanation"]
    assert any("\u0600" <= ch <= "\u06ff" for ch in text)
    assert "لـا" not in text and "لـ" not in text.split(":")[0]


def test_arabic_explanation_uses_arabic_item_names(client_factory, wardrobe):
    data = _req(wardrobe, language="ar")
    for w in data["wardrobe"]:
        w["name_ar"] = "قطعة " + str(w["id"])
    text = client_factory(None).post("/recommend", json=data).json()["outfits"][0]["explanation"]
    assert "قطعة" in text and "White Shirt" not in text


def test_incomplete_wardrobe_is_422(client_factory, wardrobe):
    only_tops = [w for w in wardrobe if w.category == Category.tops]
    r = client_factory(None).post("/recommend", json=_req(only_tops))
    assert r.status_code == 422


def test_duplicate_ids_are_422(client_factory, wardrobe):
    data = _req(wardrobe)
    data["wardrobe"][1]["id"] = data["wardrobe"][0]["id"]
    assert client_factory(None).post("/recommend", json=data).status_code == 422


import pytest
from app.schemas import Occasion


@pytest.mark.parametrize("occasion", [o.value for o in Occasion])
def test_every_app_occasion_is_accepted(client_factory, wardrobe, occasion):
    """The Flutter app offers 11 occasions: none may be rejected with 422."""
    r = client_factory(None).post("/recommend", json=_req(wardrobe, occasion=occasion, language="ar"))
    assert r.status_code == 200, r.text
    assert r.json()["outfits"]


def test_mood_is_optional_and_reaches_the_prompt(client_factory, wardrobe):
    from app.prompts import recommend_prompt
    from app.schemas import Occasion, Preferences
    r = client_factory(None).post(
        "/recommend", json=_req(wardrobe, preferences={"mood": "Cozy"})
    )
    assert r.status_code == 200
    prompt = recommend_prompt(
        [wardrobe[0]], Occasion.casual, None, Preferences(mood="Cozy"), 3, "en"
    )
    assert "Mood today: Cozy" in prompt
    assert "Mood today: not specified" in recommend_prompt(
        [wardrobe[0]], Occasion.casual, None, Preferences(), 3, "en"
    )
