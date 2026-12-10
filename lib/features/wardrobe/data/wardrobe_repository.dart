import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/db_schema.dart';
import '../../../core/session/user_session.dart';
import '../../../core/storage/local_image_storage.dart';
import '../models/clothing_category.dart';
import '../models/clothing_item.dart';
import '../models/outfit_model.dart';

/// Aggregated counts derived directly from SQLite tables.
class WardrobeStats extends Equatable {
  const WardrobeStats({
    this.totalItems = 0,
    this.categoryCounts = const {},
    this.favoriteItemsCount = 0,
    this.savedOutfitsCount = 0,
  });

  final int totalItems;
  final Map<String, int> categoryCounts;
  final int favoriteItemsCount;
  final int savedOutfitsCount;

  int countFor(String slug) => categoryCounts[slug] ?? 0;

  @override
  List<Object?> get props => [
        totalItems,
        categoryCounts,
        favoriteItemsCount,
        savedOutfitsCount,
      ];
}

/// SQLite-backed repository for wardrobe items, categories, outfits, and favorites.
class WardrobeRepository {
  WardrobeRepository({
    AppDatabase? database,
    LocalImageStorage? imageStorage,
  })  : _db = database ?? AppDatabase.instance,
        _images = imageStorage ?? LocalImageStorage.instance;

  final AppDatabase _db;
  final LocalImageStorage _images;
  int _uuidCounter = 0;

  String _nextUuid(String prefix) {
    _uuidCounter++;
    return '$prefix-${DateTime.now().microsecondsSinceEpoch}-$_uuidCounter';
  }

  Future<List<ClothingCategory>> getCategories({bool primaryOnly = false}) async {
    await _db.init();
    final rows = await _db.db.query(
      DbSchema.clothingCategories,
      where: primaryOnly ? 'parent_id IS NULL' : null,
      orderBy: 'sort_order ASC, id ASC',
    );
    return rows.map(ClothingCategory.fromMap).toList(growable: false);
  }

  Future<ClothingCategory> getOrCreateCategoryBySlug(String slug) async {
    await _db.init();
    final normalized = slug.trim().toLowerCase();
    final existing = await _db.db.query(
      DbSchema.clothingCategories,
      where: 'slug = ?',
      whereArgs: [normalized],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      return ClothingCategory.fromMap(existing.first);
    }
    final id = await _db.db.insert(
      DbSchema.clothingCategories,
      {
        'slug': normalized,
        'name_en': _titleCase(normalized),
        'name_ar': _titleCase(normalized),
        'parent_id': null,
        'sort_order': 99,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    if (id == 0) {
      final retry = await _db.db.query(
        DbSchema.clothingCategories,
        where: 'slug = ?',
        whereArgs: [normalized],
        limit: 1,
      );
      return ClothingCategory.fromMap(retry.first);
    }
    return ClothingCategory(
      id: id,
      slug: normalized,
      nameEn: _titleCase(normalized),
      nameAr: _titleCase(normalized),
      sortOrder: 99,
    );
  }

  Future<List<ClothingItem>> getClothingItems({
    String? categorySlug,
    String? query,
    String? season,
    String? style,
    bool favoritesOnly = false,
    String sortBy = 'recent',
  }) async {
    await _db.init();
    final whereClauses = <String>['i.user_id = ?'];
    final args = <Object?>[UserSession.instance.localUserId];

    if (categorySlug != null &&
        categorySlug.isNotEmpty &&
        categorySlug != 'all') {
      whereClauses.add('c.slug = ?');
      args.add(categorySlug.toLowerCase());
    }
    if (favoritesOnly) {
      whereClauses.add('i.is_favorite = 1');
    }
    if (season != null && season.isNotEmpty && season != 'all') {
      whereClauses.add('LOWER(i.season) LIKE ?');
      args.add('%${season.toLowerCase()}%');
    }
    if (style != null && style.isNotEmpty) {
      whereClauses.add('LOWER(i.style) LIKE ?');
      args.add('%${style.toLowerCase()}%');
    }
    if (query != null && query.trim().isNotEmpty) {
      final q = '%${query.trim().toLowerCase()}%';
      whereClauses.add(
        '(LOWER(i.name) LIKE ? OR LOWER(i.name_ar) LIKE ? OR '
        'LOWER(i.color_name) LIKE ? OR LOWER(i.color_name_ar) LIKE ? OR '
        'LOWER(i.material) LIKE ? OR LOWER(i.brand) LIKE ? OR '
        'LOWER(i.item_type) LIKE ?)',
      );
      args.addAll([q, q, q, q, q, q, q]);
    }

    final whereSql =
        whereClauses.isEmpty ? '' : 'WHERE ${whereClauses.join(' AND ')}';
    final orderSql = switch (sortBy) {
      'most_worn' => 'ORDER BY i.wear_count DESC, i.id DESC',
      'least_worn' => 'ORDER BY i.wear_count ASC, i.id DESC',
      _ => 'ORDER BY i.created_at DESC, i.id DESC',
    };

    final rows = await _db.db.rawQuery('''
      SELECT i.*, c.slug AS category_slug
      FROM ${DbSchema.clothingItems} i
      INNER JOIN ${DbSchema.clothingCategories} c ON i.category_id = c.id
      $whereSql
      $orderSql
    ''', args);

    return rows.map(ClothingItem.fromMap).toList(growable: false);
  }

  Future<ClothingItem?> getClothingItemById(int id) async {
    await _db.init();
    final rows = await _db.db.rawQuery('''
      SELECT i.*, c.slug AS category_slug
      FROM ${DbSchema.clothingItems} i
      INNER JOIN ${DbSchema.clothingCategories} c ON i.category_id = c.id
      WHERE i.id = ? AND i.user_id = ?
      LIMIT 1
    ''', [id, UserSession.instance.localUserId]);
    if (rows.isEmpty) return null;
    return ClothingItem.fromMap(rows.first);
  }

  /// Inserts a new [ClothingItem], importing/compressing [imageBytes] or
  /// [sourceImagePath] into persistent local storage when provided.
  /// Prevents duplicate entries by matching existing UUID or exact name+category+color.
  Future<ClothingItem> addClothingItem(
    ClothingItem item, {
    Uint8List? imageBytes,
    String? sourceImagePath,
    bool preventDuplicateByNameAndColor = false,
  }) async {
    await _db.init();

    var resolvedImagePath = item.imagePath;
    var resolvedIsAsset = item.isAssetImage;

    if (imageBytes != null && imageBytes.isNotEmpty) {
      resolvedImagePath = await _images.importBytes(
        imageBytes,
        bucket: ImageBucket.wardrobe,
      );
      resolvedIsAsset = false;
    } else if (sourceImagePath != null && sourceImagePath.isNotEmpty) {
      if (LocalImageStorage.isAssetPath(sourceImagePath)) {
        resolvedImagePath = sourceImagePath;
        resolvedIsAsset = true;
      } else {
        resolvedImagePath = await _images.importFile(
          sourceImagePath,
          bucket: ImageBucket.wardrobe,
        );
        resolvedIsAsset = false;
      }
    } else if (resolvedImagePath.isEmpty) {
      resolvedImagePath = 'assets/images/wardrobe_blouse.jpg';
      resolvedIsAsset = true;
    }

    final category = item.categoryId > 0
        ? null
        : await getOrCreateCategoryBySlug(item.categorySlug);
    final categoryId = item.categoryId > 0 ? item.categoryId : category!.id;
    final now = DateTime.now().toIso8601String();
    final uuid = item.uuid.isEmpty ? _nextUuid('item') : item.uuid;

    try {
      final inserted = await _db.transaction((txn) async {
        if (preventDuplicateByNameAndColor) {
          final dup = await txn.query(
            DbSchema.clothingItems,
            where:
                'LOWER(name) = ? AND category_id = ? AND LOWER(color_name) = ? '
                    'AND user_id = ?',
            whereArgs: [
              item.name.trim().toLowerCase(),
              categoryId,
              item.colorName.trim().toLowerCase(),
              UserSession.instance.localUserId,
            ],
            limit: 1,
          );
          if (dup.isNotEmpty) {
            return ClothingItem.fromMap({
              ...dup.first,
              'category_slug': item.categorySlug,
            });
          }
        }

        final candidate = item.copyWith(
          uuid: uuid,
          userId: UserSession.instance.localUserId,
          categoryId: categoryId,
          imagePath: resolvedImagePath,
          isAssetImage: resolvedIsAsset,
          createdAt: item.createdAt.isEmpty ? now : item.createdAt,
          updatedAt: now,
        );

        final id = await txn.insert(
          DbSchema.clothingItems,
          candidate.toMap(),
          conflictAlgorithm: ConflictAlgorithm.abort,
        );

        if (candidate.isFavorite) {
          await txn.insert(
            DbSchema.favorites,
            {
              'user_id': candidate.userId,
              'target_type': 'clothing_item',
              'target_id': id,
              'created_at': now,
            },
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }

        return candidate.copyWith(id: id);
      });
      return inserted;
    } catch (e) {
      // Clean up newly imported file if DB insert failed.
      if (!resolvedIsAsset && resolvedImagePath != item.imagePath) {
        await _images.deleteManagedImage(resolvedImagePath);
      }
      rethrow;
    }
  }

  /// Updates an existing [ClothingItem], optionally replacing its persisted image.
  Future<ClothingItem> updateClothingItem(
    ClothingItem item, {
    Uint8List? newImageBytes,
    String? newSourceImagePath,
  }) async {
    if (item.id == null) {
      throw ArgumentError('Cannot update ClothingItem without an id.');
    }
    await _db.init();

    var resolvedImagePath = item.imagePath;
    var resolvedIsAsset = item.isAssetImage;
    String? oldManagedImageToDelete;

    if (newImageBytes != null && newImageBytes.isNotEmpty) {
      resolvedImagePath = await _images.importBytes(
        newImageBytes,
        bucket: ImageBucket.wardrobe,
      );
      resolvedIsAsset = false;
      oldManagedImageToDelete = item.imagePath;
    } else if (newSourceImagePath != null && newSourceImagePath.isNotEmpty) {
      if (LocalImageStorage.isAssetPath(newSourceImagePath)) {
        resolvedImagePath = newSourceImagePath;
        resolvedIsAsset = true;
      } else {
        resolvedImagePath = await _images.importFile(
          newSourceImagePath,
          bucket: ImageBucket.wardrobe,
        );
        resolvedIsAsset = false;
      }
      if (resolvedImagePath != item.imagePath) {
        oldManagedImageToDelete = item.imagePath;
      }
    }

    final now = DateTime.now().toIso8601String();
    final updated = item.copyWith(
      userId: UserSession.instance.localUserId,
      imagePath: resolvedImagePath,
      isAssetImage: resolvedIsAsset,
      updatedAt: now,
    );

    await _db.transaction((txn) async {
      await txn.update(
        DbSchema.clothingItems,
        updated.toMap(),
        where: 'id = ? AND user_id = ?',
        whereArgs: [updated.id, updated.userId],
      );
      if (updated.isFavorite) {
        await txn.insert(
          DbSchema.favorites,
          {
            'user_id': updated.userId,
            'target_type': 'clothing_item',
            'target_id': updated.id!,
            'created_at': now,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      } else {
        await txn.delete(
          DbSchema.favorites,
          where: 'user_id = ? AND target_type = ? AND target_id = ?',
          whereArgs: [updated.userId, 'clothing_item', updated.id!],
        );
      }
    });

    if (oldManagedImageToDelete != null) {
      await _deleteImageIfUnreferenced(oldManagedImageToDelete);
    }

    return updated;
  }

  /// Toggles favorite status of [itemId] inside a transaction.
  Future<bool> toggleClothingFavorite(int itemId, {int? userId}) async {
    await _db.init();
    final uid = userId ?? UserSession.instance.localUserId;
    final now = DateTime.now().toIso8601String();
    return _db.transaction((txn) async {
      final rows = await txn.query(
        DbSchema.clothingItems,
        columns: ['is_favorite'],
        where: 'id = ? AND user_id = ?',
        whereArgs: [itemId, uid],
        limit: 1,
      );
      if (rows.isEmpty) {
        // Nothing was toggled. Throwing keeps the caller from reporting a
        // success that never happened.
        throw StateError('No wardrobe item $itemId for user $uid.');
      }
      final current = ((rows.first['is_favorite'] as int?) ?? 0) == 1;
      final next = !current;

      await txn.update(
        DbSchema.clothingItems,
        {'is_favorite': next ? 1 : 0, 'updated_at': now},
        where: 'id = ? AND user_id = ?',
        whereArgs: [itemId, uid],
      );

      if (next) {
        await txn.insert(
          DbSchema.favorites,
          {
            'user_id': uid,
            'target_type': 'clothing_item',
            'target_id': itemId,
            'created_at': now,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      } else {
        await txn.delete(
          DbSchema.favorites,
          where: 'user_id = ? AND target_type = ? AND target_id = ?',
          whereArgs: [uid, 'clothing_item', itemId],
        );
      }
      return next;
    });
  }

  /// Deletes a clothing item and its dependent favorite/outfit links
  /// transactionally, then removes its managed image file if unreferenced.
  Future<void> deleteClothingItem(int itemId) async {
    await _db.init();
    final uid = UserSession.instance.localUserId;
    String? imagePathToDelete;

    await _db.transaction((txn) async {
      final rows = await txn.query(
        DbSchema.clothingItems,
        columns: ['image_path', 'is_asset_image'],
        where: 'id = ? AND user_id = ?',
        whereArgs: [itemId, uid],
        limit: 1,
      );
      if (rows.isEmpty) return;

      final isAsset = ((rows.first['is_asset_image'] as int?) ?? 0) == 1;
      if (!isAsset) {
        imagePathToDelete = rows.first['image_path'] as String?;
      }

      await txn.delete(
        DbSchema.favorites,
        where: 'user_id = ? AND target_type = ? AND target_id = ?',
        whereArgs: [uid, 'clothing_item', itemId],
      );
      await txn.delete(
        DbSchema.outfitItems,
        where: 'clothing_item_id = ?',
        whereArgs: [itemId],
      );
      await txn.delete(
        DbSchema.clothingItems,
        where: 'id = ? AND user_id = ?',
        whereArgs: [itemId, uid],
      );
    });

    if (imagePathToDelete != null) {
      await _deleteImageIfUnreferenced(imagePathToDelete!);
    }
  }

  Future<void> _deleteImageIfUnreferenced(String imagePath) async {
    if (imagePath.isEmpty || LocalImageStorage.isAssetPath(imagePath)) return;
    final refCount = Sqflite.firstIntValue(
          await _db.db.rawQuery(
            'SELECT COUNT(*) FROM ${DbSchema.clothingItems} WHERE image_path = ?',
            [imagePath],
          ),
        ) ??
        0;
    if (refCount == 0) {
      await _images.deleteManagedImage(imagePath);
    }
  }

  Future<List<Outfit>> getOutfits({
    bool savedOnly = false,
    List<ClothingItem>? preloadedItems,
  }) async {
    await _db.init();
    final uid = UserSession.instance.localUserId;
    final outfitWhere = savedOnly ? 'user_id = ? AND is_saved = 1' : 'user_id = ?';
    final outfitFuture = _db.db.query(
      DbSchema.outfits,
      where: outfitWhere,
      whereArgs: [uid],
      orderBy: 'is_todays_pick DESC, created_at DESC, id DESC',
    );
    final itemsFuture = preloadedItems != null
        ? Future.value(preloadedItems)
        : getClothingItems();
    final slotsFuture = _db.db.rawQuery(
      '''
      SELECT s.* FROM ${DbSchema.outfitItems} s
      INNER JOIN ${DbSchema.outfits} o ON o.id = s.outfit_id
      WHERE o.user_id = ?
      ORDER BY s.sort_order ASC, s.id ASC
      ''',
      [uid],
    );

    final results = await Future.wait([outfitFuture, itemsFuture, slotsFuture]);
    final outfitRows = results[0] as List<Map<String, Object?>>;
    if (outfitRows.isEmpty) return const [];

    final allItems = results[1] as List<ClothingItem>;
    final itemsById = {
      for (final item in allItems)
        if (item.id != null) item.id!: item,
    };

    final slotRows = results[2] as List<Map<String, Object?>>;
    final slotsByOutfit = <int, List<OutfitItemSlot>>{};
    for (final row in slotRows) {
      final outfitId = row['outfit_id'] as int;
      final itemId = row['clothing_item_id'] as int;
      slotsByOutfit.putIfAbsent(outfitId, () => []).add(
            OutfitItemSlot.fromMap(row, item: itemsById[itemId]),
          );
    }

    return outfitRows.map((row) {
      final id = row['id'] as int;
      return Outfit.fromMap(row, items: slotsByOutfit[id] ?? const []);
    }).toList(growable: false);
  }

  /// Creates or updates an [Outfit] and its [OutfitItemSlot] links in a transaction.
  Future<Outfit> saveOutfit(Outfit outfit) async {
    await _db.init();
    final now = DateTime.now().toIso8601String();
    final uuid = outfit.uuid.isEmpty ? _nextUuid('outfit') : outfit.uuid;
    final uid = UserSession.instance.localUserId;

    return _db.transaction((txn) async {
      late int outfitId;
      if (outfit.id != null) {
        outfitId = outfit.id!;
        await txn.update(
          DbSchema.outfits,
          outfit.copyWith(uuid: uuid, userId: uid, updatedAt: now).toMap(),
          where: 'id = ? AND user_id = ?',
          whereArgs: [outfitId, uid],
        );
        await txn.delete(
          DbSchema.outfitItems,
          where: 'outfit_id = ?',
          whereArgs: [outfitId],
        );
      } else {
        final candidate = outfit.copyWith(
          uuid: uuid,
          userId: uid,
          createdAt: outfit.createdAt.isEmpty ? now : outfit.createdAt,
          updatedAt: now,
        );
        outfitId = await txn.insert(
          DbSchema.outfits,
          candidate.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      for (final slot in outfit.items) {
        await txn.insert(
          DbSchema.outfitItems,
          slot.toMap(outfitId),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }

      if (outfit.isSaved) {
        await txn.insert(
          DbSchema.favorites,
          {
            'user_id': uid,
            'target_type': 'outfit',
            'target_id': outfitId,
            'created_at': now,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      } else {
        await txn.delete(
          DbSchema.favorites,
          where: 'user_id = ? AND target_type = ? AND target_id = ?',
          whereArgs: [uid, 'outfit', outfitId],
        );
      }

      return outfit.copyWith(
        id: outfitId,
        uuid: uuid,
        userId: uid,
        createdAt: outfit.createdAt.isEmpty ? now : outfit.createdAt,
        updatedAt: now,
      );
    });
  }

  Future<bool> toggleOutfitSaved(int outfitId, {int? userId}) async {
    await _db.init();
    final uid = userId ?? UserSession.instance.localUserId;
    final now = DateTime.now().toIso8601String();
    return _db.transaction((txn) async {
      final rows = await txn.query(
        DbSchema.outfits,
        columns: ['is_saved'],
        where: 'id = ? AND user_id = ?',
        whereArgs: [outfitId, uid],
        limit: 1,
      );
      if (rows.isEmpty) return false;
      final current = ((rows.first['is_saved'] as int?) ?? 0) == 1;
      final next = !current;

      await txn.update(
        DbSchema.outfits,
        {'is_saved': next ? 1 : 0, 'updated_at': now},
        where: 'id = ? AND user_id = ?',
        whereArgs: [outfitId, uid],
      );

      if (next) {
        await txn.insert(
          DbSchema.favorites,
          {
            'user_id': uid,
            'target_type': 'outfit',
            'target_id': outfitId,
            'created_at': now,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      } else {
        await txn.delete(
          DbSchema.favorites,
          where: 'user_id = ? AND target_type = ? AND target_id = ?',
          whereArgs: [uid, 'outfit', outfitId],
        );
      }
      return next;
    });
  }

  Future<void> deleteOutfit(int outfitId) async {
    await _db.init();
    final uid = UserSession.instance.localUserId;
    await _db.transaction((txn) async {
      await txn.delete(
        DbSchema.favorites,
        where: 'user_id = ? AND target_type = ? AND target_id = ?',
        whereArgs: [uid, 'outfit', outfitId],
      );
      await txn.delete(
        DbSchema.outfitItems,
        where: 'outfit_id = ?',
        whereArgs: [outfitId],
      );
      await txn.delete(
        DbSchema.outfits,
        where: 'id = ? AND user_id = ?',
        whereArgs: [outfitId, uid],
      );
    });
  }

  Future<WardrobeStats> getStats() async {
    await _db.init();
    final uid = UserSession.instance.localUserId;
    final results = await Future.wait([
      _db.db.rawQuery(
        'SELECT COUNT(*) FROM ${DbSchema.clothingItems} WHERE user_id = ?',
        [uid],
      ),
      _db.db.rawQuery(
        'SELECT COUNT(*) FROM ${DbSchema.clothingItems} '
            'WHERE is_favorite = 1 AND user_id = ?',
        [uid],
      ),
      _db.db.rawQuery(
        'SELECT COUNT(*) FROM ${DbSchema.outfits} '
            'WHERE is_saved = 1 AND user_id = ?',
        [uid],
      ),
      _db.db.rawQuery('''
        SELECT c.slug, COUNT(i.id) AS total
        FROM ${DbSchema.clothingCategories} c
        LEFT JOIN ${DbSchema.clothingItems} i
          ON i.category_id = c.id AND i.user_id = ?
        WHERE c.parent_id IS NULL
        GROUP BY c.id, c.slug
      ''', [uid]),
    ]);

    final totalItems = Sqflite.firstIntValue(results[0]) ?? 0;
    final favItems = Sqflite.firstIntValue(results[1]) ?? 0;
    final savedOutfits = Sqflite.firstIntValue(results[2]) ?? 0;
    final catRows = results[3];

    final counts = <String, int>{};
    for (final row in catRows) {
      counts[row['slug'] as String] = (row['total'] as int?) ?? 0;
    }

    return WardrobeStats(
      totalItems: totalItems,
      categoryCounts: counts,
      favoriteItemsCount: favItems,
      savedOutfitsCount: savedOutfits,
    );
  }

  String _titleCase(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }
}
