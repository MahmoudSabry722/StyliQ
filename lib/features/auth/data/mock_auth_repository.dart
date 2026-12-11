import '../domain/auth_repository.dart';

/// Mock implementation: no network, no Firebase. Simulates latency and
/// accepts any well-formed input so the UI flow can be exercised end to end.
class MockAuthRepository implements AuthRepository {
  @override
  Future<void> signIn({required String email, required String password}) =>
      Future.delayed(const Duration(milliseconds: 900));

  @override
  Future<void> createAccount({required String name, required String email, required String password}) =>
      Future.delayed(const Duration(milliseconds: 900));

  @override
  Future<void> sendPasswordReset({required String email}) =>
      Future.delayed(const Duration(milliseconds: 800));

  @override
  Future<void> verifyEmailCode({required String code}) =>
      Future.delayed(const Duration(milliseconds: 800));

  @override
  Future<void> resendEmailVerification() =>
      Future.delayed(const Duration(milliseconds: 400));

  @override
  Future<void> continueAsGuest() => Future.delayed(const Duration(milliseconds: 400));

  @override
  Future<void> signOut() => Future.delayed(const Duration(milliseconds: 300));
}
