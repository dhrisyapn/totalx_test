import 'package:totalx_test/features/auth/data/models/auth_user_model.dart';

/// Remote data source contract for authentication operations.
abstract interface class AuthDataSourceInterface {
  /// Signs in with Google via Firebase Auth and returns [AuthUserModel].
  Future<AuthUserModel> signInWithGoogle();

  /// Returns the currently signed-in [AuthUserModel], or `null` if signed out.
  AuthUserModel? getCurrentUser();

  /// Emits [AuthUserModel] updates whenever Firebase auth state changes.
  Stream<AuthUserModel?> authStateChanges();

  /// Terminates the active Firebase session.
  Future<void> signOut();
}
