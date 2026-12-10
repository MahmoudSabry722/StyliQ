/// Which local user profile the app is currently showing.
///
/// Every wardrobe item, outfit, style profile and notification row is stored
/// with a `user_id`. The app used to hard-code `user_id = 1` everywhere, so two
/// accounts on the same phone shared one wardrobe. Signing in now resolves the
/// Firebase user to its own row in `user_profile` and binds that row here;
/// repositories read [localUserId] instead of assuming 1.
class UserSession {
  UserSession._();

  static final UserSession instance = UserSession._();

  /// Row 1 is the seeded demo profile that guest mode browses.
  static const int guestUserId = 1;

  int _localUserId = guestUserId;
  String? _firebaseUid;

  /// Local `user_profile.id` that owns the data on screen.
  int get localUserId => _localUserId;

  /// Firebase uid of the signed-in account, or null for guest mode.
  String? get firebaseUid => _firebaseUid;

  bool get isSignedIn => _firebaseUid != null;

  void bind({required int localUserId, String? firebaseUid}) {
    _localUserId = localUserId;
    _firebaseUid = firebaseUid;
  }

  void bindGuest() {
    _localUserId = guestUserId;
    _firebaseUid = null;
  }
}
