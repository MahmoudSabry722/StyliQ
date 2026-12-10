# StyliQ AI Service

Backend بـFastAPI بيربط تطبيق Flutter بـGemini. مفتاح Gemini بيفضل على السيرفر بس.

```
Flutter  →  FastAPI  →  Gemini (تحليل الصور + اقتراح Outfits)
                    →  OpenCV  (الألوان)
                    →  Python  (التحقق والتقييم والترتيب)
```

## التشغيل

```bash
python -m venv .venv && source .venv/bin/activate      # Windows: .venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env                                   # وحط GEMINI_API_KEY (من Google AI Studio)
uvicorn app.main:app --reload --port 8000
pytest                                                 # 40 اختبار (من غير ما يحتاج مفتاح)
```

- الـDocs التفاعلية: `http://localhost:8000/docs`
- `GEMINI_MODEL`: راجعوا اسم الموديل الحالي من AI Studio، الأسماء بتتغير.
- من Android Emulator الـURL هو `http://10.0.2.2:8000`. من موبايل حقيقي استخدموا IP اللابتوب أو سيرفر منشور (Render / Railway / Cloud Run، فيه `Dockerfile`).

## الـEndpoints

### `POST /analyze-garment` (multipart: `file`)
بياخد صورة قطعة، ويرجع حقول بأسماء أعمدة `clothing_items` في التطبيق:

```json
{
  "item": {
    "category_slug": "tops", "name": "Red Cotton Tee", "name_ar": "تيشيرت قطن أحمر",
    "item_type": "Cotton Tee", "color_name": "Brick Red", "color_name_ar": "أحمر طوبي",
    "color_hex": "#C72827", "secondary_color": "",
    "material": "Cotton", "material_ar": "قطن", "pattern": "Solid",
    "season": "All-Season", "style": "Relaxed Casual",
    "occasion": "Casual Outing, University & Campus", "fit": "Regular", "sleeves": "Short"
  },
  "garment": { "...": "رد Gemini الخام" },
  "colors": { "primary": {"hex": "#C72827", "name": "Red", "share": 0.98}, "secondary": null, "palette": [] },
  "meta": { "model": "...", "cached": false, "duration_ms": 1800,
            "classification_source": "gemini", "colors_source": "opencv" }
}
```

| الكود | المعنى | تتصرفوا إزاي في Flutter |
|---|---|---|
| 400 | الملف مش صورة سليمة | رسالة للمستخدم |
| 413 | الملف أكبر من `MAX_UPLOAD_MB` | رسالة للمستخدم |
| 422 `not_a_garment` | الصورة مش قطعة ملابس | اطلب صورة تانية |
| 502 `ai_unavailable` | Gemini وقع أو الحصة خلصت | **سيبوا المستخدم يملّي الحقول بإيده** (الشاشة بتدعم ده) |
| 503 `gemini_not_configured` | المفتاح مش متظبط على السيرفر | مشكلة إعداد |

الألوان (`color_hex` وSecondary) من OpenCV، مش من Gemini. نفس الصورة بتترجع من الـCache من غير ما تتحسب من Gemini تاني.

### `POST /recommend`
```json
{
  "wardrobe": [{"id": 1, "name": "White Shirt", "name_ar": "قميص أبيض", "category": "tops",
                "color_hex": "#F5F5F5", "color_name": "White", "season": "All-Season",
                "style": "Minimal Classic", "occasions": ["Work & Executive"]}],
  "occasion": "Work & Executive",
  "weather": {"temp_c": 10, "condition": "clear"},
  "preferences": {"styles": ["Minimal Classic"], "avoided_colors": ["neon"], "mood": "Confident"},
  "count": 3,
  "language": "ar"
}
```
بيرجع `outfits`: كل واحد فيه `item_ids` (IDs من الدولاب بس) و`score` (total/color/occasion/weather/style) و`explanation` و`source` (`gemini` أو `rules`).
`occasion` لازم تكون واحدة من الـ11 اللي في شاشة Choose Occasion: `Work & Executive`, `University & Campus`, `Job Interview`, `Casual Outing`, `Romantic Date`, `Party & Soirée`, `Travel & Transit`, `Athletic & Club`, `Special Cultural Event`, `Black Tie Gala`, `Intimate Soirée`.
`condition`: `clear` / `cloudy` / `rain` / `snow` / `windy`.

## إزاي الاقتراحات بتتحقق (مهم للتقرير)

1. Gemini بيقترح Outfits كـ**IDs** من الدولاب بس.
2. Python بيرفض أي Outfit فيه ID مش موجود، أو تركيبته غلط (مثلاً قميصين، أو فستان مع بنطلون)، أو فيه لون المستخدم بيتجنبه.
3. لو ناقص حذاء، أو معطف والجو بارد/ممطر، Python بيضيفهم بنفسه.
4. كل Outfit بيتقيّم بنفس المعادلة: **35% تناسق ألوان + 25% مناسبة + 25% طقس + 15% ستايل** (الكود في `app/scoring.py`، وكل رقم له تفسير).
5. لو Gemini وقع أو رجّع Outfits قليلة، `generate_rule_based` بيكمل، فالتطبيق دايماً بياخد رد (`meta.fallback_reason` بيوضح السبب).

## ربطه بـFlutter

الربط متنفذ في التطبيق نفسه (راجعوا `docs/AI_INTEGRATION_AR.md` في جذر الريبو):
`lib/features/ai/data/ai_service.dart` (dio) وشاشتي AI Analysis وAI Stylist.
غيّروا عنوان السيرفر بـ`--dart-define=STYLIQ_API_URL=...` من غير تعديل كود.

## ملاحظات أمان وتشغيل

- **متحطوش `.env` في Git.** مفتاح Gemini على السيرفر بس.
- `APP_TOKEN` (هيدر `X-API-Key`) حماية بسيطة. لو الـSecret جوه التطبيق فهو مش سري فعلاً، فالخطوة الأحسن إنكم تتحققوا من **Firebase ID Token** على السيرفر (مستخدمين Firebase Auth أصلاً) وتحطوا Rate Limit لكل مستخدم عشان محدش يستهلك الحصة.
- الـFree Tier في Gemini ممكن جوجل تستخدم المحتوى فيه لتحسين منتجاتها (راجعوا الشروط الحالية)، وصور الدولاب شخصية، فاذكروا ده في Privacy Policy.
- أسماء القطع اللي المستخدم بيكتبها بتدخل في الـPrompt. الـPrompt بيطلب من Gemini يتجاهل أي تعليمات جواها، والرد بيتراجع في Python (IDs فقط) فالضرر محدود.

## الحدود الحالية

- الجودة الفعلية لتصنيف Gemini على صور دولابكم **لسه ما اتقاستش**: جهزوا 50-100 صورة بتصنيف يدوي وقيسوا الدقة (ده فصل تقييم كويس للتقرير).
- الـ`Cache` في الذاكرة (بيتمسح مع إعادة تشغيل السيرفر).
- استخراج اللون بيفترض خلفية سادة (والتطبيق بيطلب كده من المستخدم).
