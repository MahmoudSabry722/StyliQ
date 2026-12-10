import 'package:equatable/equatable.dart';

/// Clothing category or subcategory stored in `clothing_categories`.
class ClothingCategory extends Equatable {
  const ClothingCategory({
    required this.id,
    required this.slug,
    required this.nameEn,
    required this.nameAr,
    this.parentId,
    this.sortOrder = 0,
  });

  final int id;
  final String slug;
  final String nameEn;
  final String nameAr;
  final int? parentId;
  final int sortOrder;

  bool get isPrimary => parentId == null;

  String label({required bool isArabic}) => isArabic ? nameAr : nameEn;

  Map<String, Object?> toMap() => {
        'id': id,
        'slug': slug,
        'name_en': nameEn,
        'name_ar': nameAr,
        'parent_id': parentId,
        'sort_order': sortOrder,
      };

  factory ClothingCategory.fromMap(Map<String, Object?> map) {
    return ClothingCategory(
      id: (map['id'] as int?) ?? 0,
      slug: (map['slug'] as String?) ?? 'tops',
      nameEn: (map['name_en'] as String?) ?? 'Tops',
      nameAr: (map['name_ar'] as String?) ?? 'علوي',
      parentId: map['parent_id'] as int?,
      sortOrder: (map['sort_order'] as int?) ?? 0,
    );
  }

  @override
  List<Object?> get props => [id, slug, nameEn, nameAr, parentId, sortOrder];
}
