import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/auth_error.dart';
import '../domain/auth_repository.dart';

enum AuthStatus { idle, submitting, authenticated, guest, failure }

class AuthState extends Equatable {
  const AuthState({this.status = AuthStatus.idle, this.message, this.error});

  final AuthStatus status;

  /// Raw provider message, kept for logs and diagnostics.
  final String? message;

  /// Reason the last request failed, localized by the screens.
  final AuthErrorCode? error;

  bool get hasError => error != null;

  @override
  List<Object?> get props => [status, message, error];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repo) : super(const AuthState());
  final AuthRepository _repo;

  Future<void> signIn(String email, String password) => _run(
        () => _repo.signIn(email: email, password: password),
        AuthStatus.authenticated,
      );

  Future<void> createAccount(String name, String email, String password) => _run(
        () => _repo.createAccount(name: name, email: email, password: password),
        AuthStatus.authenticated,
      );

  Future<void> sendPasswordReset(String email) => _run(
        () => _repo.sendPasswordReset(email: email),
        AuthStatus.idle,
      );

  Future<void> verifyEmailCode(String code) => _run(
        () => _repo.verifyEmailCode(code: code),
        AuthStatus.authenticated,
      );

  Future<void> resendEmailVerification() => _run(
        _repo.resendEmailVerification,
        AuthStatus.idle,
      );

  Future<void> continueAsGuest() => _run(_repo.continueAsGuest, AuthStatus.guest);

  Future<void> signOut() => _run(_repo.signOut, AuthStatus.idle);

  /// Shows an error the screen detected itself (empty field, mismatch).
  void reportLocalError(AuthErrorCode code) {
    emit(AuthState(status: AuthStatus.failure, error: code));
  }

  /// Drops the last error, for example when the user edits a field.
  void clearError() {    if (state.error == null && state.message == null) return;
    emit(AuthState(
      status: state.status == AuthStatus.failure ? AuthStatus.idle : state.status,
    ));
  }

  Future<void> _run(Future<void> Function() action, AuthStatus done) async {
    emit(const AuthState(status: AuthStatus.submitting));
    try {
      await action();
      emit(AuthState(status: done));
    } on AuthFailure catch (failure) {
      emit(AuthState(
        status: AuthStatus.failure,
        message: failure.detail,
        error: failure.code,
      ));
    } catch (e) {
      emit(AuthState(
        status: AuthStatus.failure,
        message: e.toString(),
        error: AuthErrorCode.unknown,
      ));
    }
  }
}
