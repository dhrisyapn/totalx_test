import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:totalx_test/features/home/data/datasource/home_datasource_impl.dart';
import 'package:totalx_test/features/home/data/repositories/home_repository_impl.dart';
import 'package:totalx_test/features/home/domain/entities/user_entity.dart';
import 'package:totalx_test/features/home/domain/entities/user_exception.dart';
import 'package:totalx_test/features/home/domain/usecases/add_user_usecase.dart';
import 'package:totalx_test/features/home/domain/usecases/watch_users_usecase.dart';
import 'package:totalx_test/features/home/presentation/states/home_state.dart';

/// Manages Firestore user streaming, search filtering, and user creation.
class HomeNotifier extends ChangeNotifier {
  HomeNotifier({
    required this._watchUsersUseCase,
    required this._addUserUseCase,
  }) {
    startWatching();
  }

  factory HomeNotifier.create() {
    final repository = HomeRepositoryImpl(HomeDataSourceImpl());
    return HomeNotifier(
      watchUsersUseCase: WatchUsersUseCase(repository),
      addUserUseCase: AddUserUseCase(repository),
    );
  }

  final WatchUsersUseCase _watchUsersUseCase;
  final AddUserUseCase _addUserUseCase;

  StreamSubscription<List<UserEntity>>? _subscription;
  HomeState _state = const HomeState();
  HomeState get state => _state;

  /// Begins or restarts listening to user updates.
  void startWatching() {
    _subscription?.cancel();
    _state = _state.copyWith(status: HomeStatus.loading, clearError: true);
    notifyListeners();

    _subscription = _watchUsersUseCase().listen(
      (users) {
        _state = _state.copyWith(
          status: HomeStatus.loaded,
          users: users,
          clearError: true,
        );
        notifyListeners();
      },
      onError: (Object error) {
        final message = error is UserException
            ? error.message
            : 'Failed to load users: $error';
        _state = _state.copyWith(
          status: HomeStatus.error,
          errorMessage: message,
        );
        notifyListeners();
      },
    );
  }

  /// Updates the active search query used to filter users by name or phone.
  void updateSearchQuery(String query) {
    if (_state.searchQuery == query) return;
    _state = _state.copyWith(searchQuery: query);
    notifyListeners();
  }

  /// Updates the active age filter applied to the users list.
  void updateAgeFilter(AgeFilter filter) {
    if (_state.ageFilter == filter) return;
    _state = _state.copyWith(ageFilter: filter);
    notifyListeners();
  }

  /// Clears any pending add-user error message.
  void clearAddUserError() {
    if (_state.addUserErrorMessage == null) return;
    _state = _state.copyWith(clearAddUserError: true);
    notifyListeners();
  }

  /// Saves a new user and returns `true` if persistence succeeds.
  Future<bool> addUser({
    required String name,
    required int age,
    required String phone,
    String? imagePath,
  }) async {
    if (_state.isAddingUser) return false;

    _state = _state.copyWith(isAddingUser: true, clearAddUserError: true);
    notifyListeners();

    try {
      final created = await _addUserUseCase(
        name: name,
        age: age,
        phone: phone,
        imagePath: imagePath,
      );

      final alreadyPresent = _state.users.any((u) => u.id == created.id);
      final updatedUsers = alreadyPresent
          ? _state.users
          : [created, ..._state.users];

      _state = _state.copyWith(
        status: HomeStatus.loaded,
        users: updatedUsers,
        isAddingUser: false,
        clearAddUserError: true,
      );
      notifyListeners();
      return true;
    } on UserException catch (e) {
      _state = _state.copyWith(
        isAddingUser: false,
        addUserErrorMessage: e.message,
      );
      notifyListeners();
      return false;
    } catch (e) {
      _state = _state.copyWith(
        isAddingUser: false,
        addUserErrorMessage: 'Failed to save user: $e',
      );
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
