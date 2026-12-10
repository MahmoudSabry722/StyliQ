import 'dart:convert';

import 'package:equatable/equatable.dart';

import 'clothing_item.dart';

/// Links a [ClothingItem] to an [Outfit] slot in `outfit_items`.
class OutfitItemSlot extends Equatable {
  const OutfitItemSlot({
    this.id,
    this.outfitId,
    required this.clothingItemId,
    this.slotLabel = 'PIECE',
    this.sortOrder = 0,
    this.item,
  });

  final int? id;
  final int? outfitId;
  final int clothingItemId;
  final String slotLabel;
  final int sortOrder;
  final ClothingItem? item;

  Map<String, Object?> toMap(int resolvedOutfitId) => {
        'outfit_id': resolvedOutfitId,
        'clothing_item_id': clothingItemId,
        'slot_label': slotLabel,
        'sort_order': sortOrder,
      };

  factory OutfitItemSlot.fromMap(
    Map<String, Object?> map, {
    ClothingItem? item,
  }) {
    return OutfitItemSlot(
      id: map['id'] as int?,
      outfitId: map['outfit_id'] as int?,
      clothingItemId: (map['clothing_item_id'] as int?) ?? 0,
      slotLabel: (map['slot_label'] as String?) ?? 'PIECE',
      sortOrder: (map['sort_order'] as int?) ?? 0,
      item: item,
    );
  }

  @override
  List<Object?> get props =>
      [id, outfitId, clothingItemId, slotLabel, sortOrder, item];
}

/// Persisted outfit combination stored in `outfits`.
class Outfit extends Equatable {
  const Outfit({
    this.id,
    required this.uuid,
    this.userId = 1,
    required this.title,
    this.titleAr = '',
    this.subtitle = '',
    this.subtitleAr = '',
    this.occasion = 'Casual',
    this.season = 'Autumn / Winter',
    this.styleTag = 'Minimal Classic',
    this.palette = const [],
    this.matchPct = 95,
    this.coverImagePath = 'assets/images/splash_cashmere.jpg',
    this.isCoverAsset = true,
    this.isSaved = false,
    this.isTodaysPick = false,
    this.scheduledDate,
    this.notes = '',
    this.items = const [],
    this.createdAt = '',
    this.updatedAt = '',
  });

  final int? id;
  final String uuid;
  final int userId;
  final String title;
  final String titleAr;
  final String subtitle;
  final String subtitleAr;
  final String occasion;
  final String season;
  final String styleTag;
  final List<String> palette;
  final int matchPct;
  final String coverImagePath;
  final bool isCoverAsset;
  final bool isSaved;
  final bool isTodaysPick;
  final String? scheduledDate;
  final String notes;
  final List<OutfitItemSlot> items;
  final String createdAt;
  final String updatedAt;

  String displayTitle({required bool isArabic}) =>
      (isArabic && titleAr.isNotEmpty) ? titleAr : title;

  String displaySubtitle({required bool isArabic}) =>
      (isArabic && subtitleAr.isNotEmpty) ? subtitleAr : subtitle;

  Outfit copyWith({
    int? id,
    String? uuid,
    int? userId,
    String? title,
    String? titleAr,
    String? subtitle,
    String? subtitleAr,
    String? occasion,
    String? season,
    String? styleTag,
    List<String>? palette,
    int? matchPct,
    String? coverImagePath,
    bool? isCoverAsset,
    bool? isSaved,
    bool? isTodaysPick,
    String? scheduledDate,
    List<OutfitItemSlot>? items,
    String? notes,
    String? createdAt,
    String? updatedAt,
  }) {
    return Outfit(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      titleAr: titleAr ?? this.titleAr,
      subtitle: subtitle ?? this.subtitle,
      subtitleAr: subtitleAr ?? this.subtitleAr,
      occasion: occasion ?? this.occasion,
      season: season ?? this.season,
      styleTag: styleTag ?? this.styleTag,
      palette: palette ?? this.palette,
      matchPct: matchPct ?? this.matchPct,
      coverImagePath: coverImagePath ?? this.coverImagePath,
      isCoverAsset: isCoverAsset ?? this.isCoverAsset,
      isSaved: isSaved ?? this.isSaved,
      isTodaysPick: isTodaysPick ?? this.isTodaysPick,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      notes: notes ?? this.notes,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap({bool includeId = false}) {
    final map = <String, Object?>{
      'uuid': uuid,
      'user_id': userId,
      'title': title,
      'title_ar': titleAr,
      'subtitle': subtitle,
      'subtitle_ar': subtitleAr,
      'occasion': occasion,
      'season': season,
      'style_tag': styleTag,
      'palette_json': jsonEncode(palette),
      'match_pct': matchPct,
      'cover_image_path': coverImagePath,
      'is_cover_asset': isCoverAsset ? 1 : 0,
      'is_saved': isSaved ? 1 : 0,
      'is_todays_pick': isTodaysPick ? 1 : 0,
      'scheduled_date': scheduledDate,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
    if (includeId && id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory Outfit.fromMap(
    Map<String, Object?> map, {
    List<OutfitItemSlot> items = const [],
  }) {
    List<String> palette = const [];
    final raw = map['palette_json'];
    if (raw is String && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          palette = decoded.whereType<String>().toList(growable: false);
        }
      } catch (_) {}
    }

    return Outfit(
      id: map['id'] as int?,
      uuid: (map['uuid'] as String?) ?? '',
      userId: (map['user_id'] as int?) ?? 1,
      title: (map['title'] as String?) ?? '',
      titleAr: (map['title_ar'] as String?) ?? '',
      subtitle: (map['subtitle'] as String?) ?? '',
      subtitleAr: (map['subtitle_ar'] as String?) ?? '',
      occasion: (map['occasion'] as String?) ?? 'Casual',
      season: (map['season'] as String?) ?? 'Autumn / Winter',
      styleTag: (map['style_tag'] as String?) ?? 'Minimal Classic',
      palette: palette,
      matchPct: (map['match_pct'] as int?) ?? 95,
      coverImagePath:
          (map['cover_image_path'] as String?) ?? 'assets/images/splash_cashmere.jpg',
      isCoverAsset: ((map['is_cover_asset'] as int?) ?? 1) == 1,
      isSaved: ((map['is_saved'] as int?) ?? 0) == 1,
      isTodaysPick: ((map['is_todays_pick'] as int?) ?? 0) == 1,
      scheduledDate: map['scheduled_date'] as String?,
      notes: (map['notes'] as String?) ?? '',
      items: items,
      createdAt: (map['created_at'] as String?) ?? '',
      updatedAt: (map['updated_at'] as String?) ?? '',
    );
  }

  @override
  List<Object?> get props => [
        id,
        uuid,
        userId,
        title,
        titleAr,
        subtitle,
        subtitleAr,
        occasion,
        season,
        styleTag,
        palette,
        matchPct,
        coverImagePath,
        isCoverAsset,
        isSaved,
        isTodaysPick,
        scheduledDate,
        notes,
        items,
        createdAt,
        updatedAt,
      ];
}
