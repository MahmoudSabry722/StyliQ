import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../session/user_session.dart';
import 'db_schema.dart';

/// Central SQLite database manager for StyliQ.
///
/// Handles database initialization, foreign-key enforcement, schema versioning,
/// v1 -> v2 migrations, transactions, and initial starter data seeding.
class AppDatabase {
  AppDatabase({
    DatabaseFactory? databaseFactory,
    this._overridePath,
  }) : _customFactory = databaseFactory;

  static final AppDatabase instance = AppDatabase();

  final DatabaseFactory? _customFactory;
  final String? _overridePath;

  Database? _db;
  Future<void>? _initFuture;
  static bool _ffiInitialized = false;

  bool get isInitialized => _db != null && _db!.isOpen;

  Database get db {
    final current = _db;
    if (current == null || !current.isOpen) {
      throw StateError(
        'AppDatabase is not initialized. Call await AppDatabase.init() first.',
      );
    }
    return current;
  }

  /// Ensures the SQLite database is opened, migrated, and seeded.
  /// Safe to call multiple times concurrently.
  Future<void> init() {
    if (_db != null && _db!.isOpen) return Future.value();
    _initFuture ??= _openDatabase();
    return _initFuture!;
  }

  Future<void> _openDatabase() async {
    try {
      final factory = _resolveFactory();
      final dbPath = await _resolvePath(factory);

      _db = await factory.openDatabase(
        dbPath,
        options: OpenDatabaseOptions(
          version: DbSchema.currentVersion,
          onConfigure: (db) async {
            await db.execute('PRAGMA foreign_keys = ON');
          },
          onCreate: (db, version) async {
            await _createLatestSchema(db);
            await _seedInitialData(db);
          },
          onUpgrade: (db, oldVersion, newVersion) async {
            await _migrate(db, oldVersion, newVersion);
          },
        ),
      );
    } catch (_) {
      _initFuture = null;
      rethrow;
    }
  }

  DatabaseFactory _resolveFactory() {
    if (_customFactory != null) return _customFactory;
    if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      if (!_ffiInitialized) {
        sqfliteFfiInit();
        _ffiInitialized = true;
      }
      if (Platform.environment.containsKey('FLUTTER_TEST')) {
        return databaseFactoryFfiNoIsolate;
      }
      return databaseFactoryFfi;
    }
    return databaseFactory;
  }

  Future<String> _resolvePath(DatabaseFactory factory) async {
    if (_overridePath != null) {
      if (_overridePath != inMemoryDatabasePath) {
        final parent = Directory(p.dirname(_overridePath));
        if (!parent.existsSync()) {
          parent.createSync(recursive: true);
        }
      }
      return _overridePath;
    }
    if (!kIsWeb && Platform.environment.containsKey('FLUTTER_TEST')) {
      return inMemoryDatabasePath;
    }
    final dir = await factory.getDatabasesPath();
    return p.join(dir, DbSchema.databaseName);
  }

  Future<void> _createLatestSchema(Database db) async {
    for (final sql in DbSchema.v1Statements) {
      await db.execute(sql);
    }
    await _applyV2Additions(db);
    await _applyV3Additions(db);
  }

  Future<void> _migrate(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2 && newVersion >= 2) {
      await _applyV2Additions(db);
    }
    if (oldVersion < 3 && newVersion >= 3) {
      await _applyV3Additions(db);
    }
  }

  /// v3: every account owns its rows. `firebase_uid` links a Firebase user to
  /// its local profile; `mood` and `style_onboarding_completed` live on the
  /// style profile.
  Future<void> _applyV3Additions(Database db) async {
    await _ensureColumn(db, DbSchema.userProfile, 'firebase_uid', 'TEXT');
    await _ensureColumn(
      db,
      DbSchema.styleProfile,
      'mood',
      "TEXT NOT NULL DEFAULT 'Confident'",
    );
    await _ensureColumn(
      db,
      DbSchema.styleProfile,
      'style_onboarding_completed',
      'INTEGER NOT NULL DEFAULT 0',
    );
    for (final sql in DbSchema.v3Indexes) {
      await db.execute(sql);
    }
  }

  Future<void> _applyV2Additions(Database db) async {
    await _ensureColumn(
      db,
      DbSchema.userProfile,
      'membership_tier',
      "TEXT NOT NULL DEFAULT 'ATELIER SALON MEMBER'",
    );
    await _ensureColumn(
      db,
      DbSchema.clothingItems,
      'wear_count',
      'INTEGER NOT NULL DEFAULT 0',
    );
    await _ensureColumn(
      db,
      DbSchema.clothingItems,
      'care_notes',
      "TEXT NOT NULL DEFAULT ''",
    );

    for (final sql in DbSchema.v2Tables) {
      await db.execute(sql);
    }
    for (final sql in DbSchema.v2Indexes) {
      await db.execute(sql);
    }
  }

  Future<void> _ensureColumn(
    Database db,
    String table,
    String column,
    String definition,
  ) async {
    final cols = await db.rawQuery('PRAGMA table_info($table)');
    final exists = cols.any((row) => row['name'] == column);
    if (!exists) {
      await db.execute('ALTER TABLE $table ADD COLUMN $column $definition');
    }
  }

  /// Runs [action] inside an atomic SQLite transaction.
  Future<T> transaction<T>(Future<T> Function(Transaction txn) action) async {
    await init();
    return db.transaction(action);
  }

  /// Seeds the shared category tree and the empty guest profile row.
  ///
  /// A fresh install starts with no account content: no wardrobe items, no
  /// outfits and no notifications. Row 1 is the guest profile, kept so guest
  /// mode never shares a row with a real account.
  Future<void> _seedInitialData(Database db) async {
    await db.transaction((txn) async {
      await _seedGuestProfile(txn);
      await _seedCategories(txn);
    });
  }

  Future<void> _seedGuestProfile(Transaction txn) async {
    final existing = Sqflite.firstIntValue(
          await txn.rawQuery(
            'SELECT COUNT(*) FROM ${DbSchema.userProfile} WHERE id = ?',
            [UserSession.guestUserId],
          ),
        ) ??
        0;
    if (existing > 0) return;

    final now = DateTime.now().toIso8601String();
    await txn.insert(DbSchema.userProfile, {
      'id': UserSession.guestUserId,
      'name': '',
      'handle': '',
      'email': '',
      'phone': '',
      'styling_bias': 'Feminine',
      'city': '',
      'avatar_path': null,
      'is_guest': 1,
      'is_authenticated': 0,
      'created_at': now,
      'updated_at': now,
    });
  }

  /// Categories are shared by every account, so they are still seeded once.
  Future<void> _seedCategories(Transaction txn) async {
    final catCount = Sqflite.firstIntValue(
          await txn.rawQuery(
            'SELECT COUNT(*) FROM ${DbSchema.clothingCategories}',
          ),
        ) ??
        0;
    if (catCount > 0) return;

    final categoryIds = <String, int>{};
    final primaryCategories = [
      ('outerwear', 'Outerwear', 'معاطف', 1),
      ('tops', 'Tops', 'علوي', 2),
      ('bottoms', 'Bottoms', 'سفلي', 3),
      ('dresses', 'Dresses', 'فساتين', 4),
      ('shoes', 'Shoes', 'أحذية', 5),
      ('bags', 'Bags', 'حقائب', 6),
      ('accessories', 'Accs', 'إكسسوار', 7),
    ];
    for (final (slug, en, ar, order) in primaryCategories) {
      final id = await txn.insert(DbSchema.clothingCategories, {
        'slug': slug,
        'name_en': en,
        'name_ar': ar,
        'parent_id': null,
        'sort_order': order,
      });
      categoryIds[slug] = id;
    }

    final subcategories = [
      ('utility_jacket', 'Utility Jacket', 'جاكيت عملي', 'outerwear', 10),
      ('tailored_blazer', 'Tailored Blazer', 'بليزر مفصل', 'outerwear', 11),
      ('cotton_tee', 'Cotton Tee', 'تيشيرت قطني', 'tops', 20),
      ('silk_blouse', 'Silk Blouse', 'بلوزة حرير', 'tops', 21),
      ('pleated_trousers', 'Pleated Trousers', 'بنطال بكسرات', 'bottoms', 30),
      ('leather_handbag', 'Leather Handbag', 'حقيبة جلدية', 'bags', 60),
    ];
    for (final (slug, en, ar, parentSlug, order) in subcategories) {
      final id = await txn.insert(DbSchema.clothingCategories, {
        'slug': slug,
        'name_en': en,
        'name_ar': ar,
        'parent_id': categoryIds[parentSlug],
        'sort_order': order,
      });
      categoryIds[slug] = id;
    }
  }

  /// Closes the database connection (mainly for tests).
  Future<void> close() async {
    final current = _db;
    _db = null;
    _initFuture = null;
    if (current != null && current.isOpen) {
      await current.close();
    }
  }
}
