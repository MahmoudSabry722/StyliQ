/// Domain contract for authentication. The team wires the real
/// Firebase/FastAPI implementation behind this interface later.
abstract class AuthRepository {
  Future<void> signIn({required String email, required String password});
  Future<void> createAccount({required String name, required String email, required String password});
  Future<void> sendPasswordReset({required String email});
  Future<void> verifyEmailCode({required String code});
  Future<void> resendEmailVerification();
  Future<void> continueAsGuest();
  Future<void> signOut();
}
