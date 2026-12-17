import 'package:totalx_test/features/auth/domain/entities/auth_user.dart';

/// Lifecycle states for authentication actions.
enum AuthStatus { initial, loading, authenticated, error }

/// Immutable presentation state for authentication.
class AuthState {
  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
  });

  /// Sentinel used by [copyWith] to tell "not provided" from "set to null".
  static const Object _unset = Object();

  final AuthStatus status;
  final AuthUser? user;
  final String? errorMessage;

  bool get isLoading => status == AuthStatus.loading;

  AuthState copyWith({
    AuthStatus? status,
    Object? user = _unset,
    Object? errorMessage = _unset,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: identical(user, _unset) ? this.user : user as AuthUser?,
      errorMessage: identical(errorMessage, _unset)
          ? this.errorMessage
          : errorMessage as String?,
    );
  }
}
