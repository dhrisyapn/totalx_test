import 'package:firebase_auth/firebase_auth.dart';
import 'package:totalx_test/features/auth/domain/entities/auth_user.dart';

/// Data-layer model mapping a Firebase [User] to [AuthUser].
class AuthUserModel extends AuthUser {
  const AuthUserModel({
    required super.uid,
    super.email,
    super.displayName,
    super.photoUrl,
  });

  factory AuthUserModel.fromFirebaseUser(User user) {
    return AuthUserModel(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoURL,
    );
  }
}
