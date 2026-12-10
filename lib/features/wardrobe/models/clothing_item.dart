import 'package:equatable/equatable.dart';

/// Persisted wardrobe garment record stored in `clothing_items`.
class ClothingItem extends Equatable {
  const ClothingItem({
    this.id,
    required this.uuid,
    this.userId = 1,
    required this.categoryId,
    this.subcategoryId,
    this.categorySlug = 'tops',
    required this.name,
    this.nameAr = '',
    this.itemType = '',
    required this.colorName,
    this.colorNameAr = '',
    this.colorHex = '#C9A876',
    this.secondaryColor = '',
    this.brand = '',
    this.size = 'M',
    this.material = '',
    this.materialAr = '',
    this.pattern = 'Solid',
    this.season = 'All-Season',
    this.style = 'Minimal Classic',
    this.occasion = 'Everyday',
    this.edition = 'ATELIER ARCHIVE',
    this.careNotes = '',
    required this.imagePath,
    this.isAssetImage = false,
    this.wearCount = 0,
    this.isCurated = false,
    this.isFavorite = false,
    this.createdAt = '',
    this.updatedAt = '',
  });

  final int? id;
  final String uuid;
  final int userId;
  final int categoryId;
  final int? subcategoryId;
  final String categorySlug;
  final String name;
  final String nameAr;
  final String itemType;
  final String colorName;
  final String colorNameAr;
  final String colorHex;
  final String secondaryColor;
  final String brand;
  final String size;
  final String material;
  final String materialAr;
  final String pattern;
  final String season;
  final String style;
  final String occasion;
  final String edition;
  final String careNotes;
  final String imagePath;
  final bool isAssetImage;
  final int wearCount;
  final bool isCurated;
  final bool isFavorite;
  final String createdAt;
  final String updatedAt;

  String displayName({required bool isArabic}) =>
      (isArabic && nameAr.isNotEmpty) ? nameAr : name;

  String displayColor({required bool isArabic}) =>
      (isArabic && colorNameAr.isNotEmpty) ? colorNameAr : colorName;

  String displayMaterial({required bool isArabic}) =>
      (isArabic && materialAr.isNotEmpty) ? materialAr : material;

  ClothingItem copyWith({
    int? id,
    String? uuid,
    int? userId,
    int? categoryId,
    int? subcategoryId,
    bool clearSubcategory = false,
    String? categorySlug,
    String? name,
    String? nameAr,
    String? itemType,
    String? colorName,
    String? colorNameAr,
    String? colorHex,
    String? secondaryColor,
    String? brand,
    String? size,
    String? material,
    String? materialAr,
    String? pattern,
    String? season,
    String? style,
    String? occasion,
    String? edition,
    String? careNotes,
    String? imagePath,
    bool? isAssetImage,
    int? wearCount,
    bool? isCurated,
    bool? isFavorite,
    String? createdAt,
    String? updatedAt,
  }) {
    return ClothingItem(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      userId: userId ?? this.userId,
      categoryId: categoryId ?? this.categoryId,
      subcategoryId:
          clearSubcategory ? null : (subcategoryId ?? this.subcategoryId),
      categorySlug: categorySlug ?? this.categorySlug,
      name: name ?? this.name,
      nameAr: nameAr ?? this.nameAr,
      itemType: itemType ?? this.itemType,
      colorName: colorName ?? this.colorName,
      colorNameAr: colorNameAr ?? this.colorNameAr,
      colorHex: colorHex ?? this.colorHex,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      brand: brand ?? this.brand,
      size: size ?? this.size,
      material: material ?? this.material,
      materialAr: materialAr ?? this.materialAr,
      pattern: pattern ?? this.pattern,
      season: season ?? this.season,
      style: style ?? this.style,
      occasion: occasion ?? this.occasion,
      edition: edition ?? this.edition,
      careNotes: careNotes ?? this.careNotes,
      imagePath: imagePath ?? this.imagePath,
      isAssetImage: isAssetImage ?? this.isAssetImage,
      wearCount: wearCount ?? this.wearCount,
      isCurated: isCurated ?? this.isCurated,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap({bool includeId = false}) {
    final map = <String, Object?>{
      'uuid': uuid,
      'user_id': userId,
      'category_id': categoryId,
      'subcategory_id': subcategoryId,
      'name': name,
      'name_ar': nameAr,
      'item_type': itemType,
      'color_name': colorName,
      'color_name_ar': colorNameAr,
      'color_hex': colorHex,
      'secondary_color': secondaryColor,
      'brand': brand,
      'size': size,
      'material': material,
      'material_ar': materialAr,
      'pattern': pattern,
      'season': season,
      'style': style,
      'occasion': occasion,
      'edition': edition,
      'care_notes': careNotes,
      'image_path': imagePath,
      'is_asset_image': isAssetImage ? 1 : 0,
      'wear_count': wearCount,
      'is_curated': isCurated ? 1 : 0,
      'is_favorite': isFavorite ? 1 : 0,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
    if (includeId && id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory ClothingItem.fromMap(Map<String, Object?> map) {
    return ClothingItem(
      id: map['id'] as int?,
      uuid: (map['uuid'] as String?) ?? '',
      userId: (map['user_id'] as int?) ?? 1,
      categoryId: (map['category_id'] as int?) ?? 1,
      subcategoryId: map['subcategory_id'] as int?,
      categorySlug: (map['category_slug'] as String?) ?? 'tops',
      name: (map['name'] as String?) ?? '',
      nameAr: (map['name_ar'] as String?) ?? '',
      itemType: (map['item_type'] as String?) ?? '',
      colorName: (map['color_name'] as String?) ?? '',
      colorNameAr: (map['color_name_ar'] as String?) ?? '',
      colorHex: (map['color_hex'] as String?) ?? '#C9A876',
      secondaryColor: (map['secondary_color'] as String?) ?? '',
      brand: (map['brand'] as String?) ?? '',
      size: (map['size'] as String?) ?? 'M',
      material: (map['material'] as String?) ?? '',
      materialAr: (map['material_ar'] as String?) ?? '',
      pattern: (map['pattern'] as String?) ?? 'Solid',
      season: (map['season'] as String?) ?? 'All-Season',
      style: (map['style'] as String?) ?? 'Minimal Classic',
      occasion: (map['occasion'] as String?) ?? 'Everyday',
      edition: (map['edition'] as String?) ?? 'ATELIER ARCHIVE',
      careNotes: (map['care_notes'] as String?) ?? '',
      imagePath: (map['image_path'] as String?) ?? '',
      isAssetImage: ((map['is_asset_image'] as int?) ?? 0) == 1,
      wearCount: (map['wear_count'] as int?) ?? 0,
      isCurated: ((map['is_curated'] as int?) ?? 0) == 1,
      isFavorite: ((map['is_favorite'] as int?) ?? 0) == 1,
      createdAt: (map['created_at'] as String?) ?? '',
      updatedAt: (map['updated_at'] as String?) ?? '',
    );
  }

  @override
  List<Object?> get props => [
        id,
        uuid,
        userId,
        categoryId,
        subcategoryId,
        categorySlug,
        name,
        nameAr,
        itemType,
        colorName,
        colorNameAr,
        colorHex,
        secondaryColor,
        brand,
        size,
        material,
        materialAr,
        pattern,
        season,
        style,
        occasion,
        edition,
        careNotes,
        imagePath,
        isAssetImage,
        wearCount,
        isCurated,
        isFavorite,
        createdAt,
        updatedAt,
      ];
}
