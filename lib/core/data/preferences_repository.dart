import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../database/app_database.dart';
import '../database/db_schema.dart';

/// Persists application preferences in SQLite `user_preferences` and keeps
/// `SharedPreferences` synchronized for instant cold-boot theme/locale access.
class PreferencesRepository {
  PreferencesRepository({
    AppDatabase? database,
    SharedPreferences? sharedPreferences,
  })  : _db = database ?? AppDatabase.instance,
        _prefs = sharedPreferences;

  static const String keyThemeId = 'styliq_theme_id';
  static const String keyIsArabic = 'styliq_is_arabic';
  static const String keyWardrobeFilterJson = 'styliq_wardrobe_filter_json';

  final AppDatabase _db;
  final SharedPreferences? _prefs;

  Future<void> setString(String key, String value) async {
    await _db.init();
    final now = DateTime.now().toIso8601String();
    await _db.db.insert(
      DbSchema.userPreferences,
      {
        'pref_key': key,
        'pref_value': value,
        'updated_at': now,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _prefs?.setString(key, value);
  }

  Future<String?> getString(String key) async {
    await _db.init();
    final rows = await _db.db.query(
      DbSchema.userPreferences,
      columns: ['pref_value'],
      where: 'pref_key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isNotEmpty) {
      return rows.first['pref_value'] as String?;
    }
    return _prefs?.getString(key);
  }

  Future<void> setBool(String key, bool value) async {
    await setString(key, value ? 'true' : 'false');
    await _prefs?.setBool(key, value);
  }

  Future<bool?> getBool(String key) async {
    final raw = await getString(key);
    if (raw == 'true') return true;
    if (raw == 'false') return false;
    return _prefs?.getBool(key);
  }

  Future<void> remove(String key) async {
    await _db.init();
    await _db.db.delete(
      DbSchema.userPreferences,
      where: 'pref_key = ?',
      whereArgs: [key],
    );
    await _prefs?.remove(key);
  }

  Future<Map<String, String>> getAll() async {
    await _db.init();
    final rows = await _db.db.query(DbSchema.userPreferences);
    return {
      for (final r in rows)
        r['pref_key'] as String: r['pref_value'] as String,
    };
  }
}
