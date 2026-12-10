/// Failure reasons the auth screens can show, independent of Firebase codes.
enum AuthErrorCode {
  emptyName,
  emptyEmail,
  emptyPassword,
  passwordMismatch,
  invalidEmail,
  wrongPassword,
  userNotFound,
  emailAlreadyInUse,
  weakPassword,
  tooManyRequests,
  network,
  userDisabled,
  unknown,
}

/// Thrown by an [AuthRepository] implementation when a request fails for a
/// reason the UI can explain to the user.
class AuthFailure implements Exception {
  const AuthFailure(this.code, {this.detail});

  final AuthErrorCode code;

  /// Raw message from the provider, kept for logs and for the unknown case.
  final String? detail;

  @override
  String toString() => 'AuthFailure(${code.name}${detail == null ? '' : ': $detail'})';
}
