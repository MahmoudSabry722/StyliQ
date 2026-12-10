import '../../profile/models/style_profile.dart';
import '../../wardrobe/models/clothing_item.dart';
import '../../weather/data/weather_snapshot.dart';
import '../models/garment_analysis_result.dart';
import 'occasions.dart';
import 'weather_advice.dart';

/// Builds the JSON body of `POST /recommend` from the app's own models.
class RecommendPayload {
  const RecommendPayload._();

  /// The backend accepts at most 150 wardrobe items per request.
  static const int maxItems = 150;

  static final RegExp _hex = RegExp(r'^#[0-9a-fA-F]{6}$');

  /// Items the backend can use: they need an id and a known category.
  static List<ClothingItem> usableItems(Iterable<ClothingItem> items) => [
    for (final i in items)
      if (i.id != null &&
          GarmentAnalysisResult.categorySlugs.contains(
            i.categorySlug.toLowerCase(),
          ))
        i,
  ];

  /// True if at least one outfit base exists: a dress, or a top + a bottom.
  static bool hasOutfitBase(Iterable<ClothingItem> items) {
    final cats = {
      for (final i in usableItems(items)) i.categorySlug.toLowerCase(),
    };
    return cats.contains('dresses') ||
        (cats.contains('tops') && cats.contains('bottoms'));
  }

  static Map<String, dynamic> itemToJson(ClothingItem i) => {
    'id': i.id,
    'name': i.name,
    'name_ar': i.nameAr,
    'category': i.categorySlug.toLowerCase(),
    'color_hex': _hex.hasMatch(i.colorHex) ? i.colorHex : '#808080',
    'color_name': i.colorName,
    'pattern': i.pattern,
    'season': i.season,
    'style': i.style,
    'occasions': [
      for (final o in i.occasion.split(','))
        if (o.trim().isNotEmpty) o.trim(),
    ],
    'material': i.material,
  };

  static String _clip(String value, int maxLen) {
    final trimmed = value.trim();
    return trimmed.length <= maxLen ? trimmed : trimmed.substring(0, maxLen);
  }

  static Map<String, dynamic> build({
    required Iterable<ClothingItem> wardrobe,
    required StyleProfile style,
    required bool isArabic,
    WeatherSnapshot? weather,
    int count = 3,
  }) {
    final items = usableItems(wardrobe).take(maxItems);
    final directives = _clip(style.stylistDirectives, 300);
    return {
      'wardrobe': [for (final i in items) itemToJson(i)],
      'occasion': Occasions.normalize(style.selectedOccasion),
      if (weather != null)
        'weather': {
          'temp_c': weather.temperatureC,
          'condition': WeatherAdvice.backendCondition(
            weather.weatherCode,
            weather.windKph,
          ),
        },
      'preferences': {
        'styles': style.preferredStyles,
        'avoided_colors': style.avoidedColors,
        'mood': _clip(style.mood, 30),
        if (directives.isNotEmpty) 'directives': directives,
      },
      'count': count.clamp(1, 5),
      'language': isArabic ? 'ar' : 'en',
    };
  }
}
