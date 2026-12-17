import 'package:totalx_test/features/home/domain/entities/user_entity.dart';

/// Lifecycle states for the home users list.
enum HomeStatus { initial, loading, loaded, error }

/// Age filter options for the home users list.
enum AgeFilter { all, below60, above60 }

/// Immutable presentation state for the home screen and user actions.
class HomeState {
  const HomeState({
    this.status = HomeStatus.loading,
    this.users = const [],
    this.searchQuery = '',
    this.ageFilter = AgeFilter.all,
    this.isAddingUser = false,
    this.isLoadingMore = false,
    this.hasMore = false,
    this.errorMessage,
    this.addUserErrorMessage,
    this.loadMoreErrorMessage,
  });

  /// Sentinel used by [copyWith] to tell "not provided" from "set to null".
  static const Object _unset = Object();

  /// Separators stripped from phone numbers before matching a search query.
  static final RegExp _phoneSeparators = RegExp(r'[\s\-()]');

  final HomeStatus status;
  final List<UserEntity> users;
  final String searchQuery;
  final AgeFilter ageFilter;
  final bool isAddingUser;
  final bool isLoadingMore;
  final bool hasMore;
  final String? errorMessage;
  final String? addUserErrorMessage;
  final String? loadMoreErrorMessage;

  bool get isLoading =>
      status == HomeStatus.initial || status == HomeStatus.loading;

  /// Users filtered by [ageFilter] and [searchQuery] against name or phone.
  List<UserEntity> get filteredUsers {
    final trimmed = searchQuery.trim().toLowerCase();
    if (trimmed.isEmpty) {
      if (ageFilter == AgeFilter.all) return users;
      return users.where(_matchesAge).toList();
    }

    final normalizedPhoneQuery = trimmed.replaceAll(_phoneSeparators, '');

    return users.where((user) {
      if (!_matchesAge(user)) return false;

      if (user.name.toLowerCase().contains(trimmed)) return true;

      final phoneLower = user.phone.toLowerCase();
      if (phoneLower.contains(trimmed)) return true;

      if (normalizedPhoneQuery.isNotEmpty) {
        final normalizedPhone = phoneLower.replaceAll(_phoneSeparators, '');
        if (normalizedPhone.contains(normalizedPhoneQuery)) return true;
      }

      return false;
    }).toList();
  }

  bool _matchesAge(UserEntity user) {
    return switch (ageFilter) {
      AgeFilter.all => true,
      AgeFilter.below60 => user.age < 60,
      AgeFilter.above60 => user.age >= 60,
    };
  }

  HomeState copyWith({
    HomeStatus? status,
    List<UserEntity>? users,
    String? searchQuery,
    AgeFilter? ageFilter,
    bool? isAddingUser,
    bool? isLoadingMore,
    bool? hasMore,
    Object? errorMessage = _unset,
    Object? addUserErrorMessage = _unset,
    Object? loadMoreErrorMessage = _unset,
  }) {
    return HomeState(
      status: status ?? this.status,
      users: users ?? this.users,
      searchQuery: searchQuery ?? this.searchQuery,
      ageFilter: ageFilter ?? this.ageFilter,
      isAddingUser: isAddingUser ?? this.isAddingUser,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: identical(errorMessage, _unset)
          ? this.errorMessage
          : errorMessage as String?,
      addUserErrorMessage: identical(addUserErrorMessage, _unset)
          ? this.addUserErrorMessage
          : addUserErrorMessage as String?,
      loadMoreErrorMessage: identical(loadMoreErrorMessage, _unset)
          ? this.loadMoreErrorMessage
          : loadMoreErrorMessage as String?,
    );
  }
}
