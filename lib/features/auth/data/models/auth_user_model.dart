import 'package:firebase_auth/firebase_auth.dart';
import 'package:totalx_test/features/auth/domain/entities/auth_user.dart';

/// Data-layer model representing the Firebase [User] payload.
class AuthUserModel {
  const AuthUserModel({
    required this.uid,
    this.email,
    this.displayName,
    this.photoUrl,
  });

  factory AuthUserModel.fromFirebaseUser(User user) {
    return AuthUserModel(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoURL,
    );
  }

  final String uid;
  final String? email;
  final String? displayName;
  final String? photoUrl;

  /// Converts this wire model into the domain [AuthUser] entity.
  AuthUser toEntity() {
    return AuthUser(
      uid: uid,
      email: email,
      displayName: displayName,
      photoUrl: photoUrl,
    );
  }
}
