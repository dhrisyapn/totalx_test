import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:totalx_test/features/home/data/datasource/home_datasource_impl.dart';
import 'package:totalx_test/features/home/data/repositories/home_repository_impl.dart';
import 'package:totalx_test/features/home/domain/entities/user_exception.dart';
import 'package:totalx_test/features/home/domain/entities/user_page.dart';
import 'package:totalx_test/features/home/domain/usecases/add_user_usecase.dart';
import 'package:totalx_test/features/home/domain/usecases/load_more_users_usecase.dart';
import 'package:totalx_test/features/home/domain/usecases/watch_users_usecase.dart';
import 'package:totalx_test/features/home/presentation/states/home_state.dart';

/// Manages contact streaming, search filtering, paging and user creation.
class HomeNotifier extends ChangeNotifier {
  HomeNotifier({
    required this._watchUsersUseCase,
    required this._addUserUseCase,
    required this._loadMoreUsersUseCase,
  }) {
    startWatching();
  }

  factory HomeNotifier.create() {
    final repository = HomeRepositoryImpl(HomeDataSourceImpl());
    return HomeNotifier(
      watchUsersUseCase: WatchUsersUseCase(repository),
      addUserUseCase: AddUserUseCase(repository),
      loadMoreUsersUseCase: LoadMoreUsersUseCase(repository),
    );
  }

  /// How long the search query waits before the list is filtered again.
  static const Duration searchDebounce = Duration(milliseconds: 200);

  final WatchUsersUseCase _watchUsersUseCase;
  final AddUserUseCase _addUserUseCase;
  final LoadMoreUsersUseCase _loadMoreUsersUseCase;

  StreamSubscription<UserPage>? _subscription;  Timer? _searchDebounce;
  int _generation = 0;
  HomeState _state = const HomeState();
  HomeState get state => _state;

  /// Begins or restarts listening to contact updates.
  void startWatching() {
    final generation = ++_generation;
    unawaited(_subscription?.cancel());
    _state = _state.copyWith(
      status: HomeStatus.loading,
      errorMessage: null,
      isLoadingMore: false,
    );
    notifyListeners();

    _subscription = _watchUsersUseCase().listen(
      (page) {
        if (generation != _generation) return;
        _state = _state.copyWith(
          status: HomeStatus.loaded,
          users: page.users,
          hasMore: page.hasMore,
          errorMessage: null,
        );
        notifyListeners();
      },
      onError: (Object error) {
        if (generation != _generation) return;
        final message = error is UserException
            ? error.message
            : 'Failed to load contacts. Please try again.';
        _state = _state.copyWith(
          status: HomeStatus.error,
          errorMessage: message,
        );
        notifyListeners();
      },
    );
  }

  /// Updates the active search query used to filter contacts by name or phone.
  ///
  /// The query is debounced so that a fast typist does not rebuild the list
  /// once per keystroke.
  void updateSearchQuery(String query) {
    if (_state.searchQuery == query) return;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(searchDebounce, () {
      if (_state.searchQuery == query) return;
      _state = _state.copyWith(searchQuery: query);
      notifyListeners();
    });
  }

  /// Updates the active age filter applied to the contacts list.
  void updateAgeFilter(AgeFilter filter) {
    if (_state.ageFilter == filter) return;
    _state = _state.copyWith(ageFilter: filter);
    notifyListeners();
  }

  /// Clears any pending add-user error message.
  void clearAddUserError() {
    if (_state.addUserErrorMessage == null) return;
    _state = _state.copyWith(addUserErrorMessage: null);
    notifyListeners();
  }

  /// Clears any pending load-more error message.
  void clearLoadMoreError() {
    if (_state.loadMoreErrorMessage == null) return;
    _state = _state.copyWith(loadMoreErrorMessage: null);
    notifyListeners();
  }

  /// Loads the next page of contacts and appends it to the current list.
  Future<void> loadMore() async {
    if (_state.isLoadingMore) return;
    if (!_state.hasMore) return;
    if (_state.status != HomeStatus.loaded) return;

    _state = _state.copyWith(isLoadingMore: true, loadMoreErrorMessage: null);
    notifyListeners();

    try {
      final page = await _loadMoreUsersUseCase();
      final knownIds = _state.users.map((user) => user.id).toSet();
      final merged = [
        ..._state.users,
        ...page.users.where((user) => !knownIds.contains(user.id)),
      ];
      _state = _state.copyWith(
        users: merged,
        hasMore: page.hasMore,
        isLoadingMore: false,
      );
    } on UserException catch (e) {
      _state = _state.copyWith(
        isLoadingMore: false,
        loadMoreErrorMessage: e.message,
      );
    } catch (_) {
      _state = _state.copyWith(
        isLoadingMore: false,
        loadMoreErrorMessage: 'Failed to load more contacts. Please try again.',
      );
    }
    notifyListeners();
  }

  /// Saves a new contact and returns `true` when persistence succeeds.
  Future<bool> addUser({
    required String name,
    required int age,
    required String phone,
    String? imagePath,
  }) async {
    if (_state.isAddingUser) return false;

    _state = _state.copyWith(isAddingUser: true, addUserErrorMessage: null);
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
        addUserErrorMessage: null,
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
    } catch (_) {
      _state = _state.copyWith(
        isAddingUser: false,
        addUserErrorMessage: 'Failed to save contact. Please try again.',
      );
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
