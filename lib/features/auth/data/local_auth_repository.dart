import '../../profile/data/profile_repository.dart';
import '../domain/auth_repository.dart';

/// Offline SQLite-backed authentication state repository.
///
/// Updates the persisted local [UserProfile] when signing in, creating an
/// account, switching to guest mode, or signing out.
class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository({ProfileRepository? profileRepository})
      : _profileRepo = profileRepository ?? ProfileRepository();

  final ProfileRepository _profileRepo;

  @override
  Future<void> signIn({required String email, required String password}) async {
    final profile = await _profileRepo.getProfile();
    final cleanEmail = email.trim();
    await _profileRepo.updateProfile(
      profile.copyWith(
        email: cleanEmail.isEmpty ? profile.email : cleanEmail,
        isAuthenticated: true,
        isGuest: false,
      ),
    );
  }

  @override
  Future<void> createAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    final profile = await _profileRepo.getProfile();
    final cleanName = name.trim();
    final cleanEmail = email.trim();
    final generatedHandle = cleanName.isEmpty
        ? profile.handle
        : '@${cleanName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '')}';

    await _profileRepo.updateProfile(
      profile.copyWith(
        name: cleanName.isEmpty ? profile.name : cleanName,
        handle: generatedHandle,
        email: cleanEmail.isEmpty ? profile.email : cleanEmail,
        isAuthenticated: true,
        isGuest: false,
      ),
    );
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    // Offline local flow: no network dependency.
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }

  @override
  Future<void> verifyEmailCode({required String code}) async {
    final profile = await _profileRepo.getProfile();
    await _profileRepo.updateProfile(
      profile.copyWith(isAuthenticated: true, isGuest: false),
    );
  }

  @override
  Future<void> resendEmailVerification() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }

  @override
  Future<void> continueAsGuest() async {
    final profile = await _profileRepo.getProfile();
    await _profileRepo.updateProfile(
      profile.copyWith(isAuthenticated: false, isGuest: true),
    );
  }

  @override
  Future<void> signOut() async {
    final profile = await _profileRepo.getProfile();
    await _profileRepo.updateProfile(
      profile.copyWith(isAuthenticated: false, isGuest: false),
    );
  }
}
