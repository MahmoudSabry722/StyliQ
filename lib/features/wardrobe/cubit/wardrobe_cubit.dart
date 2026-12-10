import 'dart:convert';
import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/data/preferences_repository.dart';
import '../data/wardrobe_repository.dart';
import '../models/clothing_category.dart';
import '../models/clothing_item.dart';
import '../models/outfit_model.dart';

enum WardrobeStatus { initial, loading, ready, saving, error }

class WardrobeFilterCriteria extends Equatable {
  const WardrobeFilterCriteria({
    this.categorySlug = 'all',
    this.colors = const {},
    this.season = 'all',
    this.materials = const {},
    this.styleArchetype = '',
    this.sortBy = 'recent',
  });

  final String categorySlug;
  final Set<String> colors;
  final String season;
  final Set<String> materials;
  final String styleArchetype;
  final String sortBy;

  bool get hasAdvancedFilters =>
      colors.isNotEmpty ||
      (season.isNotEmpty && season != 'all') ||
      materials.isNotEmpty ||
      styleArchetype.isNotEmpty;

  WardrobeFilterCriteria copyWith({
    String? categorySlug,
    Set<String>? colors,
    String? season,
    Set<String>? materials,
    String? styleArchetype,
    String? sortBy,
  }) {
    return WardrobeFilterCriteria(
      categorySlug: categorySlug ?? this.categorySlug,
      colors: colors ?? this.colors,
      season: season ?? this.season,
      materials: materials ?? this.materials,
      styleArchetype: styleArchetype ?? this.styleArchetype,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  Map<String, Object?> toJson() => {
        'categorySlug': categorySlug,
        'colors': colors.toList(),
        'season': season,
        'materials': materials.toList(),
        'styleArchetype': styleArchetype,
        'sortBy': sortBy,
      };

  factory WardrobeFilterCriteria.fromJson(Map<String, dynamic> map) {
    return WardrobeFilterCriteria(
      categorySlug: (map['categorySlug'] as String?) ?? 'all',
      colors: ((map['colors'] as List?)?.whereType<String>() ?? const []).toSet(),
      season: (map['season'] as String?) ?? 'all',
      materials:
          ((map['materials'] as List?)?.whereType<String>() ?? const []).toSet(),
      styleArchetype: (map['styleArchetype'] as String?) ?? '',
      sortBy: (map['sortBy'] as String?) ?? 'recent',
    );
  }

  @override
  List<Object?> get props => [
        categorySlug,
        colors,
        season,
        materials,
        styleArchetype,
        sortBy,
      ];
}

class WardrobeState extends Equatable {
  const WardrobeState({
    this.status = WardrobeStatus.initial,
    this.categories = const [],
    this.items = const [],
    this.outfits = const [],
    this.stats = const WardrobeStats(),
    this.activeCategorySlug = 'all',
    this.searchQuery = '',
    this.filterCriteria = const WardrobeFilterCriteria(),
    this.errorMessage,
  });

  final WardrobeStatus status;
  final List<ClothingCategory> categories;
  final List<ClothingItem> items;
  final List<Outfit> outfits;
  final WardrobeStats stats;
  final String activeCategorySlug;
  final String searchQuery;
  final WardrobeFilterCriteria filterCriteria;
  final String? errorMessage;

  List<ClothingCategory> get primaryCategories =>
      categories.where((c) => c.isPrimary).toList(growable: false);

  List<ClothingItem> get favoriteItems =>
      items.where((i) => i.isFavorite).toList(growable: false);

  List<Outfit> get savedOutfits =>
      outfits.where((o) => o.isSaved).toList(growable: false);

  Outfit? get todaysPick {
    for (final o in outfits) {
      if (o.isTodaysPick) return o;
    }
    return outfits.isNotEmpty ? outfits.first : null;
  }

  List<ClothingItem> get filteredItems {
    final q = searchQuery.trim().toLowerCase();
    final filtered = items.where((item) {
      if (activeCategorySlug != 'all' &&
          item.categorySlug.toLowerCase() != activeCategorySlug.toLowerCase()) {
        return false;
      }
      if (filterCriteria.colors.isNotEmpty) {
        final itemColor = item.colorName.toLowerCase();
        final matchesColor = filterCriteria.colors.any(
          (fc) =>
              itemColor.contains(fc.toLowerCase().split(' ').first) ||
              fc.toLowerCase().contains(itemColor.split(' ').first),
        );
        if (!matchesColor) return false;
      }
      if (filterCriteria.season.isNotEmpty &&
          filterCriteria.season != 'all' &&
          !item.season
              .toLowerCase()
              .contains(filterCriteria.season.toLowerCase()) &&
          !item.season.toLowerCase().contains('all')) {
        return false;
      }
      if (filterCriteria.materials.isNotEmpty) {
        final mat = item.material.toLowerCase();
        final matchesMat = filterCriteria.materials.any(
          (fm) =>
              mat.contains(fm.toLowerCase().split(' ').last) ||
              fm.toLowerCase().contains(mat),
        );
        if (!matchesMat) return false;
      }
      if (filterCriteria.styleArchetype.isNotEmpty &&
          !item.style
              .toLowerCase()
              .contains(filterCriteria.styleArchetype.toLowerCase()) &&
          !filterCriteria.styleArchetype
              .toLowerCase()
              .contains(item.style.toLowerCase())) {
        return false;
      }
      if (q.isNotEmpty) {
        final haystack = [
          item.name,
          item.nameAr,
          item.colorName,
          item.colorNameAr,
          item.material,
          item.materialAr,
          item.brand,
          item.itemType,
          item.season,
          item.style,
          item.occasion,
        ].join(' ').toLowerCase();
        if (!haystack.contains(q)) return false;
      }
      return true;
    }).toList();

    switch (filterCriteria.sortBy) {
      case 'most_worn':
        filtered.sort((a, b) => b.wearCount.compareTo(a.wearCount));
      case 'least_worn':
        filtered.sort((a, b) => a.wearCount.compareTo(b.wearCount));
      default:
        filtered.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
    }
    return filtered;
  }

  WardrobeState copyWith({
    WardrobeStatus? status,
    List<ClothingCategory>? categories,
    List<ClothingItem>? items,
    List<Outfit>? outfits,
    WardrobeStats? stats,
    String? activeCategorySlug,
    String? searchQuery,
    WardrobeFilterCriteria? filterCriteria,
    String? errorMessage,
    bool clearError = false,
  }) {
    return WardrobeState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      items: items ?? this.items,
      outfits: outfits ?? this.outfits,
      stats: stats ?? this.stats,
      activeCategorySlug: activeCategorySlug ?? this.activeCategorySlug,
      searchQuery: searchQuery ?? this.searchQuery,
      filterCriteria: filterCriteria ?? this.filterCriteria,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        categories,
        items,
        outfits,
        stats,
        activeCategorySlug,
        searchQuery,
        filterCriteria,
        errorMessage,
      ];
}

class WardrobeCubit extends Cubit<WardrobeState> {
  WardrobeCubit(
    this._repo, {
    PreferencesRepository? preferencesRepo,
    WardrobeState? initialState,
  })  : _prefsRepo = preferencesRepo,
        super(initialState ?? const WardrobeState());

  final WardrobeRepository _repo;
  final PreferencesRepository? _prefsRepo;

  Future<void> load({bool force = false}) async {
    if (!force &&
        (state.status == WardrobeStatus.ready ||
            state.status == WardrobeStatus.loading)) {
      return;
    }
    emit(state.copyWith(status: WardrobeStatus.loading, clearError: true));
    try {
      final results = await Future.wait([
        _repo.getCategories(),
        _repo.getClothingItems(),
        _repo.getStats(),
        if (_prefsRepo != null)
          _prefsRepo.getString(PreferencesRepository.keyWardrobeFilterJson)
        else
          Future<String?>.value(null),
      ]);

      final categories = results[0] as List<ClothingCategory>;
      final items = results[1] as List<ClothingItem>;
      final stats = results[2] as WardrobeStats;
      final raw = results[3] as String?;
      final outfits = await _repo.getOutfits(preloadedItems: items);

      WardrobeFilterCriteria filter = state.filterCriteria;
      if (raw != null && raw.isNotEmpty) {
        try {
          final decoded = jsonDecode(raw);
          if (decoded is Map<String, dynamic>) {
            filter = WardrobeFilterCriteria.fromJson(decoded);
          }
        } catch (_) {}
      }

      emit(state.copyWith(
        status: WardrobeStatus.ready,
        categories: categories,
        items: items,
        outfits: outfits,
        stats: stats,
        filterCriteria: filter,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: WardrobeStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  void setCategoryFilter(String slug) {
    emit(state.copyWith(activeCategorySlug: slug));
  }

  void setSearchQuery(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  Future<void> applyFilterCriteria(WardrobeFilterCriteria criteria) async {
    emit(state.copyWith(
      filterCriteria: criteria,
      activeCategorySlug: criteria.categorySlug,
    ));
    await _prefsRepo?.setString(
      PreferencesRepository.keyWardrobeFilterJson,
      jsonEncode(criteria.toJson()),
    );
  }

  Future<ClothingItem?> addItem({
    required String name,
    String nameAr = '',
    required String categorySlug,
    String itemType = '',
    required String colorName,
    String colorNameAr = '',
    String colorHex = '#C9A876',
    String secondaryColor = '',
    String brand = '',
    String size = 'M',
    String material = '',
    String materialAr = '',
    String pattern = 'Solid',
    String season = 'All-Season',
    String style = 'Minimal Classic',
    String occasion = 'Everyday',
    String careNotes = '',
    String imagePath = 'assets/images/wardrobe_blouse.jpg',
    bool isAssetImage = true,
    Uint8List? imageBytes,
    String? sourceImagePath,
  }) async {
    emit(state.copyWith(status: WardrobeStatus.saving, clearError: true));
    try {
      final category = await _repo.getOrCreateCategoryBySlug(categorySlug);
      final draft = ClothingItem(
        uuid: '',
        categoryId: category.id,
        categorySlug: category.slug,
        name: name.trim(),
        nameAr: nameAr.trim(),
        itemType: itemType.trim(),
        colorName: colorName.trim(),
        colorNameAr: colorNameAr.trim(),
        colorHex: colorHex,
        secondaryColor: secondaryColor.trim(),
        brand: brand.trim(),
        size: size.trim(),
        material: material.trim(),
        materialAr: materialAr.trim(),
        pattern: pattern.trim(),
        season: season.trim(),
        style: style.trim(),
        occasion: occasion.trim(),
        careNotes: careNotes.trim(),
        imagePath: imagePath,
        isAssetImage: isAssetImage,
      );
      final created = await _repo.addClothingItem(
        draft,
        imageBytes: imageBytes,
        sourceImagePath: sourceImagePath,
      );
      await _reloadCollection();
      return created;
    } catch (e) {
      emit(state.copyWith(
        status: WardrobeStatus.error,
        errorMessage: e.toString(),
      ));
      return null;
    }
  }

  Future<ClothingItem?> updateItem(
    ClothingItem item, {
    String? newCategorySlug,
    Uint8List? newImageBytes,
    String? newSourceImagePath,
  }) async {
    emit(state.copyWith(status: WardrobeStatus.saving, clearError: true));
    try {
      var target = item;
      if (newCategorySlug != null &&
          newCategorySlug.toLowerCase() != item.categorySlug.toLowerCase()) {
        final category = await _repo.getOrCreateCategoryBySlug(newCategorySlug);
        target = item.copyWith(
          categoryId: category.id,
          categorySlug: category.slug,
        );
      }
      final updated = await _repo.updateClothingItem(
        target,
        newImageBytes: newImageBytes,
        newSourceImagePath: newSourceImagePath,
      );
      await _reloadCollection();
      return updated;
    } catch (e) {
      emit(state.copyWith(
        status: WardrobeStatus.error,
        errorMessage: e.toString(),
      ));
      return null;
    }
  }

  Future<void> deleteItem(int itemId) async {
    emit(state.copyWith(status: WardrobeStatus.saving, clearError: true));
    try {
      await _repo.deleteClothingItem(itemId);
      await _reloadCollection();
    } catch (e) {
      emit(state.copyWith(
        status: WardrobeStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  /// Returns the new favourite state, or null when the write failed.
  Future<bool?> toggleFavorite(int itemId) async {
    try {
      final isFav = await _repo.toggleClothingFavorite(itemId);
      final updatedItems = state.items
          .map((item) =>
              item.id == itemId ? item.copyWith(isFavorite: isFav) : item)
          .toList(growable: false);
      final stats = await _repo.getStats();
      emit(state.copyWith(
        status: WardrobeStatus.ready,
        items: updatedItems,
        stats: stats,
      ));
      return isFav;
    } catch (e) {
      emit(state.copyWith(
        status: WardrobeStatus.error,
        errorMessage: e.toString(),
      ));
      return null;
    }
  }

  Future<bool> toggleOutfitSaved(int outfitId) async {
    try {
      final saved = await _repo.toggleOutfitSaved(outfitId);
      final updatedOutfits = state.outfits
          .map((o) => o.id == outfitId ? o.copyWith(isSaved: saved) : o)
          .toList(growable: false);
      final stats = await _repo.getStats();
      emit(state.copyWith(
        status: WardrobeStatus.ready,
        outfits: updatedOutfits,
        stats: stats,
      ));
      return saved;
    } catch (e) {
      emit(state.copyWith(
        status: WardrobeStatus.error,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }

  Future<Outfit?> createAndSaveOutfit({
    required String title,
    String titleAr = '',
    String subtitle = '',
    String subtitleAr = '',
    String occasion = 'Casual',
    String season = 'Autumn / Winter',
    String styleTag = 'Minimal Classic',
    List<String> palette = const [],
    int matchPct = 96,
    String coverImagePath = 'assets/images/splash_cashmere.jpg',
    bool isCoverAsset = true,
    bool isSaved = true,
    List<OutfitItemSlot> items = const [],
    String notes = '',
  }) async {
    if (items.isEmpty) {
      // Saving without pieces would write an outfit row with no outfit_items,
      // so the look would open empty. Refuse instead of saving half a look.
      emit(state.copyWith(
        status: WardrobeStatus.error,
        errorMessage: 'An outfit needs at least one piece.',
      ));
      return null;
    }
    try {
      final saved = await _repo.saveOutfit(
        Outfit(
          uuid: '',
          title: title,
          titleAr: titleAr,
          subtitle: subtitle,
          subtitleAr: subtitleAr,
          occasion: occasion,
          season: season,
          styleTag: styleTag,
          palette: palette,
          matchPct: matchPct,
          coverImagePath: coverImagePath,
          isCoverAsset: isCoverAsset,
          isSaved: isSaved,
          items: items,
          notes: notes,
        ),
      );
      await _reloadCollection();
      return saved;
    } catch (e) {
      emit(state.copyWith(
        status: WardrobeStatus.error,
        errorMessage: e.toString(),
      ));
      return null;
    }
  }

  Future<void> deleteOutfit(int outfitId) async {
    try {
      await _repo.deleteOutfit(outfitId);
      await _reloadCollection();
    } catch (e) {
      emit(state.copyWith(
        status: WardrobeStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _reloadCollection() async {
    final results = await Future.wait([
      _repo.getCategories(),
      _repo.getClothingItems(),
      _repo.getStats(),
    ]);
    final categories = results[0] as List<ClothingCategory>;
    final items = results[1] as List<ClothingItem>;
    final stats = results[2] as WardrobeStats;
    final outfits = await _repo.getOutfits(preloadedItems: items);
    emit(state.copyWith(
      status: WardrobeStatus.ready,
      categories: categories,
      items: items,
      outfits: outfits,
      stats: stats,
    ));
  }
}
