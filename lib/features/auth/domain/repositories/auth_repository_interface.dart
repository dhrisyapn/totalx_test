import 'package:totalx_test/features/auth/domain/entities/auth_user.dart';

/// Contract for authentication operations in the domain layer.
abstract interface class AuthRepositoryInterface {
  /// Initiates Google sign-in and returns the authenticated [AuthUser].
  Future<AuthUser> signInWithGoogle();

  /// Returns the currently persisted [AuthUser], or `null` when signed out.
  AuthUser? getCurrentUser();

  /// Emits authentication state changes whenever the user signs in or out.
  Stream<AuthUser?> authStateChanges();

  /// Terminates the active session on the remote provider.
  Future<void> signOut();
}
