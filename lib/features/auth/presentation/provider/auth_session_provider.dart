import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:totalx_test/features/auth/data/datasource/auth_datasource_impl.dart';
import 'package:totalx_test/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:totalx_test/features/auth/domain/entities/auth_user.dart';
import 'package:totalx_test/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:totalx_test/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:totalx_test/features/auth/domain/usecases/watch_auth_state_usecase.dart';

/// Tracks the active Firebase session and notifies listeners on sign-in or sign-out.
class AuthSessionNotifier extends ChangeNotifier {
  AuthSessionNotifier({
    required GetCurrentUserUseCase getCurrentUserUseCase,
    required WatchAuthStateUseCase watchAuthStateUseCase,
    required this._signOutUseCase,
  }) : _currentUser = getCurrentUserUseCase() {
    _subscription = watchAuthStateUseCase().listen(_onAuthStateChanged);
  }

  factory AuthSessionNotifier.create() {
    final repository = AuthRepositoryImpl(AuthDataSourceImpl());
    return AuthSessionNotifier(
      getCurrentUserUseCase: GetCurrentUserUseCase(repository),
      watchAuthStateUseCase: WatchAuthStateUseCase(repository),
      signOutUseCase: SignOutUseCase(repository),
    );
  }

  final SignOutUseCase _signOutUseCase;

  StreamSubscription<AuthUser?>? _subscription;
  AuthUser? _currentUser;

  AuthUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  void _onAuthStateChanged(AuthUser? user) {
    if (_currentUser?.uid == user?.uid) return;
    _currentUser = user;
    notifyListeners();
  }

  /// Ends the remote session and clears the locally tracked user.
  ///
  /// The router listens to this notifier, so clearing the user sends the
  /// user back to the onboarding route on its own.
  Future<void> signOut() async {
    await _signOutUseCase();
    _currentUser = null;
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
