import 'package:firebase_auth/firebase_auth.dart' as fb;

import '../../../core/session/user_session.dart';
import '../../profile/data/profile_repository.dart';
import '../domain/auth_error.dart';
import '../domain/auth_repository.dart';

/// Firebase-backed authentication.
///
/// Signs users in with Firebase Auth, binds the session to that account's own
/// local profile row (so wardrobes never mix), and mirrors the result into the
/// local [UserProfile] so the rest of the app keeps working offline.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    fb.FirebaseAuth? auth,
    ProfileRepository? profileRepository,
  })  : _authOverride = auth,
        _profileRepo = profileRepository ?? ProfileRepository();

  final fb.FirebaseAuth? _authOverride;

  /// Resolved lazily so constructing the repository never needs a Firebase app
  /// (the offline first frame and widget tests both build it early).
  fb.FirebaseAuth get _auth => _authOverride ?? fb.FirebaseAuth.instance;
  final ProfileRepository _profileRepo;

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  Future<void> signIn({required String email, required String password}) async {
    final cleanEmail = email.trim();
    _requireEmail(cleanEmail);
    _requirePassword(password);
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );
      await _syncProfile(cred.user);
    } on fb.FirebaseAuthException catch (e) {
      throw _mapException(e);
    }
  }

  @override
  Future<void> createAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim();
    if (cleanName.isEmpty) {
      throw const AuthFailure(AuthErrorCode.emptyName);
    }
    _requireEmail(cleanEmail);
    _requirePassword(password);
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );
      if (cleanName.isNotEmpty) {
        await cred.user?.updateDisplayName(cleanName);
      }
      await _syncProfile(cred.user, fallbackName: cleanName);
    } on fb.FirebaseAuthException catch (e) {
      throw _mapException(e);
    }
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    final cleanEmail = email.trim();
    _requireEmail(cleanEmail);
    try {
      await _auth.sendPasswordResetEmail(email: cleanEmail);
    } on fb.FirebaseAuthException catch (e) {
      throw _mapException(e);
    }
  }

  /// Firebase signs the user in as soon as the account is created, so this is
  /// a no-op that just refreshes the local profile. It stays here so the
  /// existing verification screen keeps working.
  @override
  Future<void> verifyEmailCode({required String code}) async {
    final user = _auth.currentUser;
    if (user != null) {
      await user.reload();
      await _syncProfile(_auth.currentUser);
      return;
    }
    final profile = await _profileRepo.getProfile();
    await _profileRepo.updateProfile(
      profile.copyWith(isAuthenticated: true, isGuest: false),
    );
  }

  @override
  Future<void> resendEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure(AuthErrorCode.userNotFound);
    }
    try {
      await user.sendEmailVerification();
    } on fb.FirebaseAuthException catch (e) {
      throw _mapException(e);
    }
  }

  @override
  Future<void> continueAsGuest() async {
    // Guest mode is local-only: it must work with no Firebase app at all.
    try {
      if (_auth.currentUser != null) {
        await _auth.signOut();
      }
    } catch (_) {}
    // Guest rows belong to the guest profile, so signing out only rebinds the
    // session: the account that was signed in keeps its own row untouched.
    UserSession.instance.bindGuest();
    await _profileRepo.getProfile();
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (_) {}
    UserSession.instance.bindGuest();
    await _profileRepo.getProfile();
  }

  /// Binds the session to an account that is already signed in (app restart),
  /// so the very first profile load reads the right user's data.
  Future<void> restoreSession() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;
      await _syncProfile(user);
    } catch (_) {
      // Offline or Firebase not ready: keep guest data on screen.
    }
  }

  void _requireEmail(String email) {
    if (email.isEmpty) {
      throw const AuthFailure(AuthErrorCode.emptyEmail);
    }
    if (!_emailPattern.hasMatch(email)) {
      throw const AuthFailure(AuthErrorCode.invalidEmail);
    }
  }

  void _requirePassword(String password) {
    if (password.isEmpty) {
      throw const AuthFailure(AuthErrorCode.emptyPassword);
    }
  }

  AuthFailure _mapException(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return AuthFailure(AuthErrorCode.wrongPassword, detail: e.code);
      case 'user-not-found':
        return AuthFailure(AuthErrorCode.userNotFound, detail: e.code);
      case 'email-already-in-use':
        return AuthFailure(AuthErrorCode.emailAlreadyInUse, detail: e.code);
      case 'weak-password':
        return AuthFailure(AuthErrorCode.weakPassword, detail: e.code);
      case 'invalid-email':
        return AuthFailure(AuthErrorCode.invalidEmail, detail: e.code);
      case 'too-many-requests':
        return AuthFailure(AuthErrorCode.tooManyRequests, detail: e.code);
      case 'network-request-failed':
        return AuthFailure(AuthErrorCode.network, detail: e.code);
      case 'user-disabled':
        return AuthFailure(AuthErrorCode.userDisabled, detail: e.code);
      default:
        return AuthFailure(
          AuthErrorCode.unknown,
          detail: e.message ?? e.code,
        );
    }
  }

  Future<void> _syncProfile(fb.User? user, {String? fallbackName}) async {
    final uid = user?.uid;
    if (uid == null) return;

    final email = (user?.email ?? '').trim();
    final name = (user?.displayName ?? fallbackName ?? '').trim();

    final profile = await _profileRepo.ensureProfileForFirebaseUser(
      uid: uid,
      name: name,
      email: email,
    );
    final handle = name.isEmpty
        ? profile.handle
        : '@${name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '')}';

    await _profileRepo.updateProfile(
      profile.copyWith(
        name: name.isEmpty ? profile.name : name,
        handle: handle,
        email: email.isEmpty ? profile.email : email,
        isAuthenticated: true,
        isGuest: false,
      ),
    );
  }
}
