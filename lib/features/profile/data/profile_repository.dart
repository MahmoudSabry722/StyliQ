import 'dart:typed_data';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../core/data/mock_profile.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/db_schema.dart';
import '../../../core/session/user_session.dart';
import '../../../core/storage/local_image_storage.dart';
import '../models/style_profile.dart';
import '../models/user_profile.dart';

/// SQLite-backed repository for [UserProfile] and [StyleProfile].
class ProfileRepository {
  ProfileRepository({
    AppDatabase? database,
    LocalImageStorage? imageStorage,
  })  : _db = database ?? AppDatabase.instance,
        _images = imageStorage ?? LocalImageStorage.instance;

  final AppDatabase _db;
  final LocalImageStorage _images;

  /// Profile of the account that owns the current session.
  ///
  /// A session without a row gets an empty one. The app never invents a demo
  /// identity, and one account's profile is never shown for another.
  Future<UserProfile> getProfile() async {
    await _db.init();
    final session = UserSession.instance;

    var rows = await _db.db.query(
      DbSchema.userProfile,
      where: 'id = ?',
      whereArgs: [session.localUserId],
      limit: 1,
    );

    if (rows.isEmpty && session.firebaseUid != null) {
      rows = await _db.db.query(
        DbSchema.userProfile,
        where: 'firebase_uid = ?',
        whereArgs: [session.firebaseUid],
        limit: 1,
      );
      if (rows.isNotEmpty) {
        session.bind(
          localUserId: rows.first['id'] as int,
          firebaseUid: session.firebaseUid,
        );
      }
    }

    if (rows.isEmpty) {
      final created = await _insertEmptyProfile(
        rowId: session.isSignedIn ? null : session.localUserId,
        firebaseUid: session.firebaseUid,
      );
      if (!session.isSignedIn) session.bind(localUserId: created.id);
      _syncLegacyMock(created);
      return created;
    }

    final profile = UserProfile.fromMap(rows.first);
    _syncLegacyMock(profile);
    return profile;
  }

  /// Inserts an empty profile row: no invented name, handle, email or city.
  Future<UserProfile> _insertEmptyProfile({
    int? rowId,
    String? firebaseUid,
  }) async {
    final now = DateTime.now().toIso8601String();
    final draft = UserProfile(
      name: '',
      handle: '',
      email: firebaseUid == null ? '' : '$firebaseUid@firebase.local',
      firebaseUid: firebaseUid,
      isGuest: firebaseUid == null,
      createdAt: now,
      updatedAt: now,
    );
    final values = draft.toMap()..remove('id');
    if (rowId != null) values['id'] = rowId;
    final id = await _db.db.insert(DbSchema.userProfile, values);
    return draft.copyWith(id: id);
  }

  /// Returns the local profile row for a signed-in Firebase user, creating it
  /// (with its own starter content) the first time that uid appears, and binds
  /// the session to it so every repository reads that account's data.
  Future<UserProfile> ensureProfileForFirebaseUser({
    required String uid,
    String? name,
    String? email,
  }) async {
    await _db.init();
    final now = DateTime.now().toIso8601String();
    final cleanName = (name ?? '').trim();
    final cleanEmail = (email ?? '').trim();

    final byUid = await _db.db.query(
      DbSchema.userProfile,
      where: 'firebase_uid = ?',
      whereArgs: [uid],
      limit: 1,
    );

    UserProfile profile;
    if (byUid.isNotEmpty) {
      profile = UserProfile.fromMap(byUid.first);
    } else {
      // A local row may already exist for this email (created before accounts
      // existed). Adopt it instead of inserting a duplicate address.
      final byEmail = cleanEmail.isEmpty
          ? const <Map<String, Object?>>[]
          : await _db.db.query(
              DbSchema.userProfile,
              where: 'email = ?',
              whereArgs: [cleanEmail],
              limit: 1,
            );

      if (byEmail.isNotEmpty) {
        final adopted = UserProfile.fromMap(byEmail.first).copyWith(
          firebaseUid: uid,
          name: cleanName.isEmpty ? null : cleanName,
          isAuthenticated: true,
          isGuest: false,
          updatedAt: now,
        );
        await _db.db.update(
          DbSchema.userProfile,
          adopted.toMap()..remove('id'),
          where: 'id = ?',
          whereArgs: [adopted.id],
        );
        profile = adopted;
      } else {
        final fallbackName = cleanName.isNotEmpty
            ? cleanName
            : (cleanEmail.isNotEmpty
                ? cleanEmail.split('@').first
                : 'StyliQ Member');
        final created = UserProfile(
          firebaseUid: uid,
          name: fallbackName,
          handle:
              '@${fallbackName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '')}',
          email: cleanEmail.isEmpty ? '$uid@firebase.local' : cleanEmail,
          isAuthenticated: true,
          createdAt: now,
          updatedAt: now,
        );
        final id = await _db.db.insert(
          DbSchema.userProfile,
          created.toMap()..remove('id'),
        );
        profile = created.copyWith(id: id);
      }
    }

    UserSession.instance.bind(
      localUserId: profile.id,
      firebaseUid: uid,
    );
    _syncLegacyMock(profile);
    return profile;
  }

  Future<UserProfile> updateProfile(UserProfile profile) async {
    await _db.init();
    final now = DateTime.now().toIso8601String();
    final updated = profile.copyWith(updatedAt: now);
    await _db.db.update(
      DbSchema.userProfile,
      updated.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [updated.id],
    );
    _syncLegacyMock(updated);
    return updated;
  }

  Future<UserProfile> updateAvatarBytes(
    UserProfile current,
    Uint8List bytes,
  ) async {
    final newPath = await _images.replaceWithBytes(
      oldPath: current.avatarPath,
      newBytes: bytes,
      bucket: ImageBucket.profile,
    );
    return updateProfile(current.copyWith(avatarPath: newPath));
  }

  Future<UserProfile> updateAvatarFile(
    UserProfile current,
    String sourceFilePath,
  ) async {
    final newPath = await _images.replaceWithFile(
      oldPath: current.avatarPath,
      newSourceFilePath: sourceFilePath,
      bucket: ImageBucket.profile,
    );
    return updateProfile(current.copyWith(avatarPath: newPath));
  }

  Future<UserProfile> removeAvatar(UserProfile current) async {
    await _images.deleteManagedImage(current.avatarPath);
    return updateProfile(current.copyWith(clearAvatarPath: true));
  }

  /// Style profile of [userId], defaulting to the account that owns the
  /// current session.
  Future<StyleProfile> getStyleProfile({int? userId}) async {
    await _db.init();
    final resolvedUserId = userId ?? UserSession.instance.localUserId;
    final rows = await _db.db.query(
      DbSchema.styleProfile,
      where: 'user_id = ?',
      whereArgs: [resolvedUserId],
      limit: 1,
    );
    if (rows.isEmpty) {
      final now = DateTime.now().toIso8601String();
      final created = StyleProfile(userId: resolvedUserId, updatedAt: now);
      final id = await _db.db.insert(
        DbSchema.styleProfile,
        created.toMap()..remove('id'),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return created.copyWith(id: id);
    }
    return StyleProfile.fromMap(rows.first);
  }

  Future<StyleProfile> updateStyleProfile(StyleProfile styleProfile) async {
    await _db.init();
    final now = DateTime.now().toIso8601String();
    final updated = styleProfile.copyWith(updatedAt: now);
    final count = await _db.db.update(
      DbSchema.styleProfile,
      updated.toMap()..remove('id'),
      where: 'user_id = ?',
      whereArgs: [updated.userId],
    );
    if (count == 0) {
      final id = await _db.db.insert(
        DbSchema.styleProfile,
        updated.toMap()..remove('id'),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return updated.copyWith(id: id);
    }
    return updated;
  }

  Future<StyleProfile> addMoodboardImageBytes(
    StyleProfile current,
    Uint8List bytes,
  ) async {
    final path = await _images.importBytes(bytes, bucket: ImageBucket.moodboard);
    final paths = [...current.moodboardImagePaths, path];
    return updateStyleProfile(current.copyWith(moodboardImagePaths: paths));
  }

  Future<StyleProfile> removeMoodboardImage(
    StyleProfile current,
    String path,
  ) async {
    await _images.deleteManagedImage(path);
    final paths = current.moodboardImagePaths
        .where((p) => p != path)
        .toList(growable: false);
    return updateStyleProfile(current.copyWith(moodboardImagePaths: paths));
  }

  /// Deletes everything the current account owns locally: wardrobe items,
  /// outfits and their piece links, favourites, notifications, the style
  /// profile, managed image files and the profile row itself.
  ///
  /// The Firebase account is not deleted here. The caller signs the account
  /// out afterwards so a restart cannot rebind the deleted local row.
  Future<void> deleteAccountData() async {
    await _db.init();
    final session = UserSession.instance;
    final profile = await getProfile();
    final userId = profile.id;

    final managedImages = <String>[];
    final itemRows = await _db.db.query(
      DbSchema.clothingItems,
      columns: ['image_path', 'is_asset_image'],
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    for (final row in itemRows) {
      final path = row['image_path'] as String?;
      final isAsset = ((row['is_asset_image'] as int?) ?? 0) == 1;
      if (!isAsset && path != null && path.isNotEmpty) managedImages.add(path);
    }

    final style = await getStyleProfile(userId: userId);
    managedImages.addAll(style.moodboardImagePaths);
    final avatarPath = profile.avatarPath;
    if (avatarPath != null && avatarPath.isNotEmpty) {
      managedImages.add(avatarPath);
    }

    await _db.transaction((txn) async {
      await txn.rawDelete(
        'DELETE FROM ${DbSchema.outfitItems} WHERE outfit_id IN '
        '(SELECT id FROM ${DbSchema.outfits} WHERE user_id = ?)',
        [userId],
      );
      await txn.delete(DbSchema.outfits,
          where: 'user_id = ?', whereArgs: [userId]);
      await txn.delete(DbSchema.favorites,
          where: 'user_id = ?', whereArgs: [userId]);
      await txn.delete(DbSchema.clothingItems,
          where: 'user_id = ?', whereArgs: [userId]);
      await txn.delete(DbSchema.notifications,
          where: 'user_id = ?', whereArgs: [userId]);
      await txn.delete(DbSchema.styleProfile,
          where: 'user_id = ?', whereArgs: [userId]);
      await txn.delete(DbSchema.userProfile,
          where: 'id = ?', whereArgs: [userId]);
    });

    for (final path in managedImages) {
      await _images.deleteManagedImage(path);
    }

    session.bindGuest();
  }

  void _syncLegacyMock(UserProfile profile) {
    MockProfile.name = profile.name;
    MockProfile.handle = profile.handle;
    MockProfile.email = profile.email;
    MockProfile.phone = profile.phone;
    MockProfile.bias = profile.stylingBias;
    MockProfile.city = profile.city;
  }
}
