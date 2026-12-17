import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:totalx_test/features/auth/data/datasource/auth_datasource_interface.dart';
import 'package:totalx_test/features/auth/data/models/auth_user_model.dart';
import 'package:totalx_test/features/auth/domain/entities/auth_exception.dart';

/// Firebase implementation of [AuthDataSourceInterface].
class AuthDataSourceImpl implements AuthDataSourceInterface {
  AuthDataSourceImpl({FirebaseAuth? firebaseAuth})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _firebaseAuth;

  @override
  AuthUserModel? getCurrentUser() {
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;
    return AuthUserModel.fromFirebaseUser(user);
  }

  @override
  Stream<AuthUserModel?> authStateChanges() {
    return _firebaseAuth.authStateChanges().map(
      (user) => user == null ? null : AuthUserModel.fromFirebaseUser(user),
    );
  }

  @override
  Future<AuthUserModel> signInWithGoogle() async {
    try {
      final provider = GoogleAuthProvider();
      final credential = kIsWeb
          ? await _firebaseAuth.signInWithPopup(provider)
          : await _firebaseAuth.signInWithProvider(provider);

      final user = credential.user;
      if (user == null) {
        throw const AuthException('Google sign-in failed. No user returned.');
      }

      return AuthUserModel.fromFirebaseUser(user);
    } on AuthException {
      rethrow;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseError(e.code), code: e.code);
    } catch (_) {
      throw const AuthException(
        'Google sign-in failed. Please check your connection and try again.',
      );
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseError(e.code), code: e.code);
    } catch (_) {
      throw const AuthException('Sign out failed. Please try again.');
    }
  }

  String _mapFirebaseError(String code) {
    switch (code) {
      case 'canceled':
      case 'user-cancelled':
      case 'web-context-canceled':
        return 'Google sign-in was cancelled.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with a different sign-in method.';
      case 'operation-not-allowed':
        return 'Google sign-in is not enabled for this app.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'invalid-credential':
        return 'Invalid Google credentials. Please try again.';
      case 'web-context-already-presented':
        return 'A sign-in request is already in progress.';
      default:
        return 'Google sign-in failed. Please try again.';
    }
  }
}
