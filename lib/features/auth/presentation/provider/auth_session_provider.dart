import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:totalx_test/features/auth/data/datasource/auth_datasource_impl.dart';
import 'package:totalx_test/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:totalx_test/features/auth/domain/entities/auth_user.dart';
import 'package:totalx_test/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:totalx_test/features/auth/domain/usecases/watch_auth_state_usecase.dart';

/// Tracks the active Firebase session and notifies listeners on sign-in or sign-out.
class AuthSessionNotifier extends ChangeNotifier {
  AuthSessionNotifier({
    required GetCurrentUserUseCase getCurrentUserUseCase,
    required WatchAuthStateUseCase watchAuthStateUseCase,
  }) : _currentUser = getCurrentUserUseCase() {
    _subscription = watchAuthStateUseCase().listen(_onAuthStateChanged);
  }

  factory AuthSessionNotifier.create() {
    final repository = AuthRepositoryImpl(AuthDataSourceImpl());
    return AuthSessionNotifier(
      getCurrentUserUseCase: GetCurrentUserUseCase(repository),
      watchAuthStateUseCase: WatchAuthStateUseCase(repository),
    );
  }

  StreamSubscription<AuthUser?>? _subscription;
  AuthUser? _currentUser;

  AuthUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  void _onAuthStateChanged(AuthUser? user) {
    if (_currentUser?.uid == user?.uid) return;
    _currentUser = user;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
