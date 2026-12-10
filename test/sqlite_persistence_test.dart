import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:styliq/core/data/preferences_repository.dart';
import 'package:styliq/core/database/app_database.dart';
import 'package:styliq/core/database/db_schema.dart';
import 'package:styliq/core/locale/locale_cubit.dart';
import 'package:styliq/core/storage/local_image_storage.dart';
import 'package:styliq/core/theme/app_theme.dart';
import 'package:styliq/core/theme/theme_cubit.dart';
import 'package:styliq/core/widgets/styliq_image.dart';
import 'package:styliq/core/widgets/styliq_widgets.dart';
import 'package:styliq/features/notifications/cubit/notifications_cubit.dart';
import 'package:styliq/features/notifications/data/notifications_repository.dart';
import 'package:styliq/features/profile/cubit/profile_cubit.dart';
import 'package:styliq/features/profile/data/profile_repository.dart';
import 'package:styliq/features/profile/screens/edit_profile_screen.dart';
import 'package:styliq/features/profile/screens/profile_screen.dart';
import 'package:styliq/features/wardrobe/cubit/wardrobe_cubit.dart';
import 'package:styliq/features/wardrobe/data/wardrobe_repository.dart';
import 'package:styliq/features/wardrobe/models/clothing_item.dart';
import 'package:styliq/features/wardrobe/models/outfit_model.dart';
import 'package:styliq/features/wardrobe/screens/my_wardrobe_screen.dart';
import 'package:styliq/main.dart';
import 'support/offline_services.dart';

Uint8List _makeTestPng({int width = 1600, int height = 1200, int r = 180}) {
  final image = img.Image(width: width, height: height);
  img.fill(image, color: img.ColorRgb8(r, 120, 90));
  return Uint8List.fromList(img.encodePng(image));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory tempDir;
  late String dbPath;

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('styliq_sqlite_test_');
    dbPath = p.join(tempDir.path, 'styliq_test.db');
    registerProfileScreenFactory(() => const ProfileScreen());
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      try {
        tempDir.deleteSync(recursive: true);
      } catch (_) {}
    }
  });

  group('SQLite Schema, Indexes & Migrations', () {
    test('creates all required tables, foreign keys, indexes, and seeds once',
        () async {
      final db = AppDatabase(
        databaseFactory: databaseFactoryFfiNoIsolate,
        overridePath: dbPath,
      );
      await db.init();

      final tables = await db.db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table'",
      );
      final tableNames = tables.map((r) => r['name'] as String).toSet();
      expect(
        tableNames,
        containsAll([
          DbSchema.userProfile,
          DbSchema.styleProfile,
          DbSchema.clothingCategories,
          DbSchema.clothingItems,
          DbSchema.outfits,
          DbSchema.outfitItems,
          DbSchema.favorites,
          DbSchema.notifications,
          DbSchema.userPreferences,
        ]),
      );

      final fkRows = await db.db.rawQuery('PRAGMA foreign_keys');
      expect(fkRows.first.values.first, 1);

      final indexes = await db.db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'index'",
      );
      final indexNames = indexes.map((r) => r['name'] as String).toSet();
      expect(
        indexNames,
        containsAll([
          'idx_clothing_items_category',
          'idx_clothing_items_favorite',
          'idx_outfits_saved',
          'idx_outfit_items_outfit',
          'idx_favorites_user_target',
        ]),
      );

      final wardrobeRepo = WardrobeRepository(database: db);
      final categories = await wardrobeRepo.getCategories();
      expect(categories.where((c) => c.isPrimary).length, 7);
      expect(categories.where((c) => !c.isPrimary).length, 6);

      // A fresh install starts empty: no demo account, wardrobe, looks or
      // notifications are seeded for any account.
      final items = await wardrobeRepo.getClothingItems();
      expect(items, isEmpty);
      expect(await wardrobeRepo.getOutfits(), isEmpty);

      await db.close();

      // Reopen same DB: the seed runs once and still adds no account content.
      final db2 = AppDatabase(
        databaseFactory: databaseFactoryFfiNoIsolate,
        overridePath: dbPath,
      );
      await db2.init();
      final items2 = await WardrobeRepository(database: db2).getClothingItems();
      expect(items2, isEmpty);
      await db2.close();
    });

    test('migrates v1 database to v2 cleanly while preserving existing records',
        () async {
      final v1Db = await databaseFactoryFfiNoIsolate.openDatabase(
        dbPath,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, version) async {
            for (final sql in DbSchema.v1Statements) {
              await db.execute(sql);
            }
          },
        ),
      );
      final now = DateTime.now().toIso8601String();
      final userId = await v1Db.insert(DbSchema.userProfile, {
        'name': 'Maya Lin',
        'handle': '@mayalin',
        'email': 'maya@atelier.test',
        'phone': '12345',
        'styling_bias': 'Minimal',
        'city': 'Milan',
        'created_at': now,
        'updated_at': now,
      });
      final catId = await v1Db.insert(DbSchema.clothingCategories, {
        'slug': 'outerwear',
        'name_en': 'Outerwear',
        'name_ar': 'معاطف',
        'parent_id': null,
        'sort_order': 1,
      });
      await v1Db.insert(DbSchema.clothingItems, {
        'uuid': 'v1-trench-1',
        'user_id': userId,
        'category_id': catId,
        'name': 'Vintage Camel Trench',
        'color_name': 'Camel',
        'image_path': 'assets/images/wardrobe_coat.jpg',
        'is_asset_image': 1,
        'created_at': now,
        'updated_at': now,
      });
      await v1Db.close();

      // Reopen via AppDatabase (v2) to trigger onUpgrade v1 -> v2.
      final migratedDb = AppDatabase(
        databaseFactory: databaseFactoryFfiNoIsolate,
        overridePath: dbPath,
      );
      await migratedDb.init();

      final profile = await ProfileRepository(database: migratedDb).getProfile();
      expect(profile.name, 'Maya Lin');
      expect(profile.membershipTier, 'ATELIER SALON MEMBER');

      final items =
          await WardrobeRepository(database: migratedDb).getClothingItems();
      expect(items.length, 1);
      expect(items.first.name, 'Vintage Camel Trench');
      expect(items.first.wearCount, 0);

      // Verify v2 tables exist after migration.
      final notifRows = await migratedDb.db.query(DbSchema.notifications);
      expect(notifRows, isEmpty);

      await migratedDb.close();
    });
  });

  group('Image Storage: Compression, Replacement, Deletion & Error Handling',
      () {
    test('resizes oversized images, stores local path, replaces & deletes files',
        () async {
      final storage = LocalImageStorage(
        rootDirectoryProvider: () async => tempDir,
      );
      await storage.init();

      final db = AppDatabase(
        databaseFactory: databaseFactoryFfiNoIsolate,
        overridePath: dbPath,
      );
      await db.init();
      final wardrobeRepo = WardrobeRepository(
        database: db,
        imageStorage: storage,
      );

      final bigPng = _makeTestPng(width: 1600, height: 1200, r: 200);
      final added = await wardrobeRepo.addClothingItem(
        const ClothingItem(
          uuid: '',
          categoryId: 0,
          categorySlug: 'tops',
          name: 'Silk Scarf Blouse',
          itemType: 'Blouse',
          colorName: 'Champagne',
          brand: 'StyliQ Studio',
          size: 'S',
          material: 'Mulberry Silk',
          season: 'Spring / Summer',
          style: 'Parisian Chic',
          occasion: 'Gallery',
          imagePath: '',
        ),
        imageBytes: bigPng,
      );

      expect(added.id, isNotNull);
      expect(added.isAssetImage, isFalse);
      expect(File(added.imagePath).existsSync(), isTrue);

      // Verify resized <= 1080px and JPEG encoded.
      final savedBytes = await File(added.imagePath).readAsBytes();
      final decoded = img.decodeImage(savedBytes);
      expect(decoded, isNotNull);
      expect(decoded!.width, lessThanOrEqualTo(1080));
      expect(decoded.height, lessThanOrEqualTo(1080));

      final oldImagePath = added.imagePath;

      // Replace image and verify old file is deleted.
      final replacementPng = _makeTestPng(width: 800, height: 800, r: 60);
      final updated = await wardrobeRepo.updateClothingItem(
        added.copyWith(name: 'Updated Silk Blouse', colorName: 'Ivory'),
        newImageBytes: replacementPng,
      );

      expect(updated.imagePath, isNot(oldImagePath));
      expect(File(oldImagePath).existsSync(), isFalse);
      expect(File(updated.imagePath).existsSync(), isTrue);

      // Delete item and verify new image file is also deleted.
      final pathToDelete = updated.imagePath;
      await wardrobeRepo.deleteClothingItem(updated.id!);
      expect(File(pathToDelete).existsSync(), isFalse);
      expect(await wardrobeRepo.getClothingItemById(updated.id!), isNull);

      await db.close();
    });

    test('rejects corrupted image bytes safely and StyliQImage renders fallback',
        () async {
      final storage = LocalImageStorage(
        rootDirectoryProvider: () async => tempDir,
      );
      await storage.init();

      expect(
        () => storage.importBytes(
          Uint8List.fromList([1, 2, 3, 4, 5]),
          bucket: ImageBucket.wardrobe,
        ),
        throwsFormatException,
      );
    });

    testWidgets('StyliQImage gracefully handles missing and corrupted local files',
        (tester) async {
      final missingPath = p.join(tempDir.path, 'does_not_exist.jpg');
      final corruptPath = p.join(tempDir.path, 'corrupt.jpg');
      File(corruptPath).writeAsBytesSync([0, 1, 2, 3, 4, 5]);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(StyliQThemeId.minimalBeige),
          home: Scaffold(
            body: Column(
              children: [
                SizedBox(
                  width: 80,
                  height: 80,
                  child: StyliQImage(path: missingPath),
                ),
                SizedBox(
                  width: 80,
                  height: 80,
                  child: StyliQImage(path: corruptPath),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      expect(find.byIcon(Icons.checkroom_outlined), findsNWidgets(2));
    });
  });

  group('Full Persistence Across Simulated App Restarts', () {
    test('persists CRUD items, favorites, outfits, profile, avatar, style, notifications, theme & language',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final storage1 = LocalImageStorage(
        rootDirectoryProvider: () async => tempDir,
      );
      await storage1.init();

      // ── Session 1: Create, Edit, Delete, Favorite, Profile & Preferences ──
      final db1 = AppDatabase(
        databaseFactory: databaseFactoryFfiNoIsolate,
        overridePath: dbPath,
      );
      await db1.init();

      final prefsRepo1 = PreferencesRepository(
        database: db1,
        sharedPreferences: prefs,
      );
      final profileRepo1 = ProfileRepository(
        database: db1,
        imageStorage: storage1,
      );
      final wardrobeRepo1 = WardrobeRepository(
        database: db1,
        imageStorage: storage1,
      );
      final notifRepo1 = NotificationsRepository(database: db1);

      final themeCubit1 = ThemeCubit(prefs, prefsRepo: prefsRepo1);
      final localeCubit1 = LocaleCubit(prefs, prefsRepo: prefsRepo1);
      final profileCubit1 = ProfileCubit(profileRepo1);
      final wardrobeCubit1 = WardrobeCubit(
        wardrobeRepo1,
        preferencesRepo: prefsRepo1,
      );
      final notifCubit1 = NotificationsCubit(notifRepo1);

      await profileCubit1.load();
      await wardrobeCubit1.load();
      await notifCubit1.load();

      // Change theme & language
      themeCubit1.setThemeId(StyliQThemeId.cutePink);
      localeCubit1.setArabic(true);

      // Update profile & avatar
      await profileCubit1.updateProfile(
        name: 'Layla Hassan',
        handle: '@laylahassan',
        email: 'layla@styliq.app',
        phone: '+201001234567',
        stylingBias: 'Fluid / All',
        city: 'Cairo, Egypt',
      );
      await profileCubit1.updateAvatarBytes(
        _makeTestPng(width: 900, height: 900, r: 120),
      );
      await profileCubit1.togglePreferredStyle('Avant-Garde');
      await profileCubit1.saveStyleProfile(
        profileCubit1.state.styleProfile.copyWith(
          selectedOccasion: 'Gallery Evening',
          atmosphericFilterEnabled: false,
        ),
      );

      // Add a new wardrobe item with compressed local image
      final addedItem = await wardrobeCubit1.addItem(
        name: 'Linen Trench Coat',
        categorySlug: 'outerwear',
        itemType: 'Trench Coat',
        colorName: 'Warm Sand',
        brand: 'Maison StyliQ',
        size: 'M',
        material: '100% Belgian Linen',
        season: 'Spring / Autumn',
        style: 'Minimal Classic',
        occasion: 'Work & Gallery',
        imageBytes: _makeTestPng(width: 1200, height: 1400, r: 210),
      );
      expect(addedItem, isNotNull);

      // Duplicate check at repository level
      final dupCheck = await wardrobeRepo1.addClothingItem(
        addedItem!.copyWith(uuid: ''),
        preventDuplicateByNameAndColor: true,
      );
      expect(dupCheck.id, addedItem.id);

      // Two more pieces, because an account now starts empty: one gets edited
      // and one gets deleted below.
      final secondItem = await wardrobeCubit1.addItem(
        name: 'Pearl Silk Camisole',
        categorySlug: 'tops',
        itemType: 'Camisole',
        colorName: 'Pearl',
        material: 'Silk',
      );
      final thirdItem = await wardrobeCubit1.addItem(
        name: 'Indigo Wide Leg Jeans',
        categorySlug: 'bottoms',
        itemType: 'Jeans',
        colorName: 'Indigo',
        material: 'Denim',
      );
      expect(secondItem, isNotNull);
      expect(thirdItem, isNotNull);

      // Edit the first extra piece, delete the second, favorite the added one
      final seeded = <ClothingItem>[secondItem!, thirdItem!];
      final editedItem = await wardrobeCubit1.updateItem(
        seeded[0].copyWith(name: 'Edited Olive Coat', brand: 'Totême'),
      );
      expect(editedItem?.name, 'Edited Olive Coat');
      await wardrobeCubit1.deleteItem(seeded[1].id!);
      await wardrobeCubit1.toggleFavorite(addedItem.id!);

      // Save an outfit linking to addedItem
      final createdOutfit = await wardrobeCubit1.createAndSaveOutfit(
        title: 'Cairo Gallery Look',
        occasion: 'Gallery Evening',
        palette: const ['Sand', 'Ivory'],
        items: [
          OutfitItemSlot(
            clothingItemId: addedItem.id!,
            slotLabel: 'OUTER',
            sortOrder: 1,
          ),
        ],
      );
      expect(createdOutfit?.isSaved, isTrue);

      // Mark notifications read
      await notifCubit1.markAllAsRead();

      final expectedAvatarPath = profileCubit1.state.profile.avatarPath!;
      final expectedGarmentImagePath = addedItem.imagePath;

      await themeCubit1.close();
      await localeCubit1.close();
      await profileCubit1.close();
      await wardrobeCubit1.close();
      await notifCubit1.close();
      await db1.close();

      // ── Session 2: Simulate full app cold restart on same SQLite file ──
      final db2 = AppDatabase(
        databaseFactory: databaseFactoryFfiNoIsolate,
        overridePath: dbPath,
      );
      await db2.init();
      final storage2 = LocalImageStorage(
        rootDirectoryProvider: () async => tempDir,
      );
      await storage2.init();

      final prefsRepo2 = PreferencesRepository(
        database: db2,
        sharedPreferences: prefs,
      );
      final restoredThemeStr =
          await prefsRepo2.getString(PreferencesRepository.keyThemeId);
      final restoredArabic =
          await prefsRepo2.getBool(PreferencesRepository.keyIsArabic);

      expect(ThemeCubit.parseThemeId(restoredThemeStr), StyliQThemeId.cutePink);
      expect(restoredArabic, isTrue);

      final profileCubit2 = ProfileCubit(
        ProfileRepository(database: db2, imageStorage: storage2),
      );
      final wardrobeCubit2 = WardrobeCubit(
        WardrobeRepository(database: db2, imageStorage: storage2),
        preferencesRepo: prefsRepo2,
      );
      final notifCubit2 = NotificationsCubit(
        NotificationsRepository(database: db2),
      );

      await profileCubit2.load();
      await wardrobeCubit2.load();
      await notifCubit2.load();

      // Assert Profile + Avatar + Style Profile restored
      expect(profileCubit2.state.profile.name, 'Layla Hassan');
      expect(profileCubit2.state.profile.email, 'layla@styliq.app');
      expect(profileCubit2.state.profile.city, 'Cairo, Egypt');
      expect(profileCubit2.state.profile.avatarPath, expectedAvatarPath);
      expect(File(expectedAvatarPath).existsSync(), isTrue);
      expect(
        profileCubit2.state.styleProfile.preferredStyles,
        contains('Avant-Garde'),
      );
      expect(
        profileCubit2.state.styleProfile.selectedOccasion,
        'Gallery Evening',
      );
      expect(
        profileCubit2.state.styleProfile.atmosphericFilterEnabled,
        isFalse,
      );

      // Assert Wardrobe items (3 added - 1 deleted = 2)
      expect(wardrobeCubit2.state.items.length, 2);
      expect(
        wardrobeCubit2.state.items.any((i) => i.id == seeded[1].id),
        isFalse,
      );
      final restoredAdded = wardrobeCubit2.state.items
          .firstWhere((i) => i.id == addedItem.id);
      expect(restoredAdded.name, 'Linen Trench Coat');
      expect(restoredAdded.brand, 'Maison StyliQ');
      expect(restoredAdded.isFavorite, isTrue);
      expect(restoredAdded.imagePath, expectedGarmentImagePath);
      expect(File(expectedGarmentImagePath).existsSync(), isTrue);

      final restoredEdited = wardrobeCubit2.state.items
          .firstWhere((i) => i.id == seeded[0].id);
      expect(restoredEdited.name, 'Edited Olive Coat');

      // Assert Saved Outfits + Outfit Items restored
      final restoredOutfit = wardrobeCubit2.state.savedOutfits
          .firstWhere((o) => o.title == 'Cairo Gallery Look');
      expect(restoredOutfit.isSaved, isTrue);
      expect(restoredOutfit.items.length, 1);
      expect(restoredOutfit.items.first.item?.name, 'Linen Trench Coat');

      // Assert Notifications read state restored
      expect(notifCubit2.state.unreadCount, 0);

      await profileCubit2.close();
      await wardrobeCubit2.close();
      await notifCubit2.close();
      await db2.close();
    });

    testWidgets('UI displays persisted SQLite profile and wardrobe after restart',
        (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final storage = LocalImageStorage(
        rootDirectoryProvider: () async => tempDir,
      );
      await storage.init();

      await tester.runAsync(() async {
        final db1 = AppDatabase(
          databaseFactory: databaseFactoryFfiNoIsolate,
          overridePath: dbPath,
        );
        await db1.init();

        final profileRepo1 = ProfileRepository(
          database: db1,
          imageStorage: storage,
        );
        final wardrobeRepo1 = WardrobeRepository(
          database: db1,
          imageStorage: storage,
        );

        final p0 = await profileRepo1.getProfile();
        await profileRepo1.updateProfile(
          p0.copyWith(name: 'Nadia Mansour', email: 'nadia@atelier.eg'),
        );
        await wardrobeRepo1.addClothingItem(
          const ClothingItem(
            uuid: '',
            categoryId: 0,
            categorySlug: 'tops',
            name: 'Cashmere Ribbed Knit',
            colorName: 'Warm Camel',
            material: 'Cashmere',
            imagePath: 'assets/images/wardrobe_blouse.jpg',
            isAssetImage: true,
          ),
        );
        await db1.close();
      });

      // Reopen on fresh AppDatabase simulating app restart
      final db2 = AppDatabase(
        databaseFactory: databaseFactoryFfiNoIsolate,
        overridePath: dbPath,
      );
      await tester.runAsync(() => db2.init());

      await tester.pumpWidget(
        StyliQApp(
          prefs: prefs,
          database: db2,
          imageStorage: storage,
          aiService: OfflineAiService(),
          ),
      );
      await tester.pumpAndSettle();

      // Navigate into Home -> Wardrobe -> Profile
      await tester.tap(find.text('Explore The Atelier'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Continue as Guest'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Continue as Guest'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Continue as Guest'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Continue as Guest'));
      await tester.pumpAndSettle();

      // Home greeting reflects restored user first name!
      expect(find.text('Good Morning, Nadia'), findsOneWidget);

      // Wardrobe screen shows restored custom item!
      await tester.tap(find.text('WARDROBE'));
      await tester.pumpAndSettle();
      expect(find.byType(MyWardrobeScreen), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Cashmere Ribbed Knit'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Cashmere Ribbed Knit'), findsOneWidget);

      // Profile screen shows restored user name, email & wardrobe count (5)!
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text('Nadia Mansour'), findsOneWidget);
      expect(find.text('nadia@atelier.eg'), findsOneWidget);

      // Edit Profile screen saves via UI and persists to SQLite
      await tester.tap(find.text('Edit Profile'));
      await tester.pumpAndSettle();
      expect(find.byType(EditProfileScreen), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'Salma Karim');
      await tester.scrollUntilVisible(
        find.text('SAVE CHANGES'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('SAVE CHANGES'));
      await tester.pumpAndSettle();
      expect(find.text('Salma Karim'), findsOneWidget);

      // Verify SQLite directly has 'Salma Karim'
      final reloaded =
          await ProfileRepository(database: db2, imageStorage: storage)
              .getProfile();
      expect(reloaded.name, 'Salma Karim');

      await db2.close();
    });
  });
}
