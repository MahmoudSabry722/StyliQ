import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:styliq/core/database/app_database.dart';
import 'package:styliq/core/database/db_schema.dart';
import 'package:styliq/core/session/user_session.dart';
import 'package:styliq/features/notifications/data/notifications_repository.dart';
import 'package:styliq/features/profile/data/profile_repository.dart';
import 'package:styliq/features/wardrobe/cubit/wardrobe_cubit.dart';
import 'package:styliq/features/wardrobe/data/wardrobe_repository.dart';
import 'package:styliq/features/wardrobe/models/clothing_item.dart';
import 'package:styliq/features/wardrobe/models/outfit_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  test('two accounts keep separate wardrobes, styles and notifications',
      () async {
    final dir = Directory.systemTemp.createTempSync('styliq_iso_');
    final db = AppDatabase(
      databaseFactory: databaseFactoryFfiNoIsolate,
      overridePath: p.join(dir.path, 'iso.db'),
    );
    await db.init();

    final profiles = ProfileRepository(database: db);
    final wardrobe = WardrobeRepository(database: db);
    final notifications = NotificationsRepository(database: db);

    // No account content is seeded: guest mode owns row 1 and starts empty.
    expect(UserSession.instance.localUserId, 1);
    expect(await wardrobe.getClothingItems(), isEmpty);
    expect(await wardrobe.getOutfits(), isEmpty);
    expect(await notifications.getNotifications(), isEmpty);
    expect((await profiles.getProfile()).name, isEmpty);

    final a = await profiles.ensureProfileForFirebaseUser(
      uid: 'uid-a',
      name: 'Nada Hossam',
      email: 'nada@example.com',
    );
    expect(a.id, isNot(1));
    expect(UserSession.instance.localUserId, a.id);
    expect(await wardrobe.getClothingItems(), isEmpty);

    final blouse = await wardrobe.addClothingItem(
      const ClothingItem(
        uuid: '',
        categoryId: 0,
        categorySlug: 'tops',
        name: 'Nada Silk Blouse',
        itemType: 'Blouse',
        colorName: 'Ivory',
        imagePath: '',
      ),
    );
    expect((await wardrobe.getClothingItems()).length, 1);
    expect(await notifications.getNotifications(), isEmpty);

    // A saved look keeps its pieces, not only the outfit row.
    await wardrobe.saveOutfit(Outfit(
      uuid: '',
      title: 'Nada Look',
      isSaved: true,
      items: [
        OutfitItemSlot(
          clothingItemId: blouse.id!,
          slotLabel: 'TOP',
          sortOrder: 1,
        ),
      ],
    ));
    final aOutfits = await wardrobe.getOutfits();
    expect(aOutfits.length, 1);
    expect(aOutfits.first.items.length, 1);
    expect(aOutfits.first.items.first.clothingItemId, blouse.id);

    final b = await profiles.ensureProfileForFirebaseUser(
      uid: 'uid-b',
      name: 'Sara Test',
      email: 'sara@example.com',
    );
    expect(b.id, isNot(a.id));
    expect(UserSession.instance.localUserId, b.id);

    expect(await wardrobe.getClothingItems(), isEmpty);
    expect(await wardrobe.getOutfits(), isEmpty);

    // Style onboarding + mood are per account.
    final styleA = await profiles.getStyleProfile(userId: a.id);
    expect(styleA.styleOnboardingCompleted, isFalse);
    await profiles.updateStyleProfile(styleA.copyWith(
      styleOnboardingCompleted: true,
      preferredStyles: const ['Streetwear', 'Formal'],
      mood: 'Bold',
    ));

    UserSession.instance.bind(localUserId: b.id, firebaseUid: 'uid-b');
    final styleB = await profiles.getStyleProfile();
    expect(styleB.styleOnboardingCompleted, isFalse);
    expect(styleB.preferredStyles.contains('Streetwear'), isFalse);
    expect(styleB.mood, 'Confident');

    UserSession.instance.bind(localUserId: a.id, firebaseUid: 'uid-a');
    final styleA2 = await profiles.getStyleProfile();
    expect(styleA2.styleOnboardingCompleted, isTrue);
    expect(styleA2.mood, 'Bold');
    expect(styleA2.preferredStyles, contains('Streetwear'));

    // Outfits and stats are per account as well.
    expect((await wardrobe.getOutfits()).length, 1);
    expect((await wardrobe.getStats()).totalItems, 1);
    UserSession.instance.bind(localUserId: b.id, firebaseUid: 'uid-b');
    expect((await wardrobe.getStats()).totalItems, 0);
    expect((await wardrobe.getOutfits()).length, 0);

    UserSession.instance.bind(localUserId: a.id, firebaseUid: 'uid-a');
    // Profile lookups follow the session too.
    expect((await profiles.getProfile()).name, 'Nada Hossam');
    UserSession.instance.bindGuest();
    expect((await profiles.getProfile()).name, isEmpty);

    // Deleting an account removes its own rows, and only its own.
    UserSession.instance.bind(localUserId: a.id, firebaseUid: 'uid-a');
    await profiles.deleteAccountData();
    final remaining = (await db.db.rawQuery(
      'SELECT '
      '(SELECT COUNT(*) FROM ${DbSchema.clothingItems} WHERE user_id = ?) AS items, '
      '(SELECT COUNT(*) FROM ${DbSchema.outfits} WHERE user_id = ?) AS outfits, '
      '(SELECT COUNT(*) FROM ${DbSchema.outfitItems}) AS slots, '
      '(SELECT COUNT(*) FROM ${DbSchema.notifications} WHERE user_id = ?) AS notifs, '
      '(SELECT COUNT(*) FROM ${DbSchema.styleProfile} WHERE user_id = ?) AS styles, '
      '(SELECT COUNT(*) FROM ${DbSchema.userProfile} WHERE id = ?) AS profiles',
      [a.id, a.id, a.id, a.id, a.id],
    ))
        .first;
    expect(remaining['items'], 0);
    expect(remaining['outfits'], 0);
    expect(remaining['slots'], 0);
    expect(remaining['notifs'], 0);
    expect(remaining['styles'], 0);
    expect(remaining['profiles'], 0);
    // The other account is untouched.
    UserSession.instance.bind(localUserId: b.id, firebaseUid: 'uid-b');
    expect((await profiles.getProfile()).name, 'Sara Test');

    await db.close();
  });

  test('favouriting a piece that is not in the account fails loudly', () async {
    final dir = Directory.systemTemp.createTempSync('styliq_fav_');
    final db = AppDatabase(
      databaseFactory: databaseFactoryFfiNoIsolate,
      overridePath: p.join(dir.path, 'fav.db'),
    );
    await db.init();
    UserSession.instance.bindGuest();

    final wardrobe = WardrobeRepository(database: db);
    await expectLater(
      wardrobe.toggleClothingFavorite(424242),
      throwsA(isA<StateError>()),
    );

    // The cubit reports null instead of a success state.
    final cubit = WardrobeCubit(wardrobe);
    expect(await cubit.toggleFavorite(424242), isNull);
    expect(cubit.state.status, WardrobeStatus.error);

    await db.close();
  });
}
