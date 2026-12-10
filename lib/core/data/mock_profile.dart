/// Mutable in-memory mirror of the signed-in user's profile.
///
/// It starts empty on purpose: the app has no built-in demo identity, and every
/// value here is filled from the SQLite profile row the current account owns.
class MockProfile {
  MockProfile._();

  static String name = '';
  static String handle = '';
  static String email = '';
  static String phone = '';
  static String bias = 'Feminine';
  static String city = '';
}
