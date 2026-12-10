/// What the AI service returns for a garment photo (`POST /analyze-garment`,
/// the `item` object). Field names mirror `ClothingItem` / `clothing_items`.
class GarmentAnalysisResult {
  const GarmentAnalysisResult({
    required this.categorySlug,
    required this.name,
    this.nameAr = '',
    this.itemType = '',
    required this.colorName,
    this.colorNameAr = '',
    required this.colorHex,
    this.secondaryColor = '',
    this.material = '',
    this.materialAr = '',
    this.pattern = 'Solid',
    this.season = 'All-Season',
    this.style = 'Minimal Classic',
    this.occasion = '',
    this.fit = '',
    this.sleeves = '',
  });

  /// Primary category slugs the app and backend agree on.
  static const Set<String> categorySlugs = {
    'outerwear',
    'tops',
    'bottoms',
    'dresses',
    'shoes',
    'bags',
    'accessories',
  };

  static final RegExp _hex = RegExp(r'^#[0-9a-fA-F]{6}$');
  static const String defaultHex = '#C9A876';

  final String categorySlug;
  final String name;
  final String nameAr;
  final String itemType;
  final String colorName;
  final String colorNameAr;
  final String colorHex;
  final String secondaryColor;
  final String material;
  final String materialAr;
  final String pattern;
  final String season;
  final String style;

  /// Comma separated, the way the app stores `occasion`.
  final String occasion;
  final String fit;
  final String sleeves;

  factory GarmentAnalysisResult.fromJson(Map<String, dynamic> json) {
    final item = json['item'];
    if (item is! Map) {
      throw const FormatException('Analysis response has no "item".');
    }

    String text(String key, [String fallback = '']) {
      final v = item[key];
      return v is String ? v.trim() : fallback;
    }

    final slug = text('category_slug', 'tops');
    final hex = text('color_hex');
    return GarmentAnalysisResult(
      categorySlug: categorySlugs.contains(slug) ? slug : 'tops',
      name: text('name'),
      nameAr: text('name_ar'),
      itemType: text('item_type'),
      colorName: text('color_name'),
      colorNameAr: text('color_name_ar'),
      colorHex: _hex.hasMatch(hex) ? hex.toUpperCase() : defaultHex,
      secondaryColor: text('secondary_color'),
      material: text('material'),
      materialAr: text('material_ar'),
      pattern: text('pattern', 'Solid'),
      season: text('season', 'All-Season'),
      style: text('style', 'Minimal Classic'),
      occasion: text('occasion'),
      fit: text('fit'),
      sleeves: text('sleeves'),
    );
  }
}
