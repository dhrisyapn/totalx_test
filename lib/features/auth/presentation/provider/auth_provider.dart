import 'package:flutter/foundation.dart';
import 'package:totalx_test/features/auth/data/datasource/auth_datasource_impl.dart';
import 'package:totalx_test/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:totalx_test/features/auth/domain/entities/auth_exception.dart';
import 'package:totalx_test/features/auth/domain/usecases/sign_in_with_google_usecase.dart';
import 'package:totalx_test/features/auth/presentation/states/auth_state.dart';

/// Manages Google sign-in state and exposes loading and error status.
class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this._signInWithGoogleUseCase);

  factory AuthNotifier.create() {
    return AuthNotifier(
      SignInWithGoogleUseCase(AuthRepositoryImpl(AuthDataSourceImpl())),
    );
  }

  final SignInWithGoogleUseCase _signInWithGoogleUseCase;

  AuthState _state = const AuthState();
  AuthState get state => _state;

  /// Triggers Google sign-in and returns `true` when authentication succeeds.
  Future<bool> signInWithGoogle() async {
    if (_state.isLoading) return false;

    _state = _state.copyWith(status: AuthStatus.loading, errorMessage: null);
    notifyListeners();

    try {
      final user = await _signInWithGoogleUseCase();
      _state = AuthState(status: AuthStatus.authenticated, user: user);
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _state = AuthState(status: AuthStatus.error, errorMessage: e.message);
      notifyListeners();
      return false;
    } catch (_) {
      _state = const AuthState(
        status: AuthStatus.error,
        errorMessage: 'Google sign-in failed. Please try again.',
      );
      notifyListeners();
      return false;
    }
  }
}
