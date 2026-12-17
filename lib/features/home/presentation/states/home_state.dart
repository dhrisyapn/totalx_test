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
    this.errorMessage,
    this.addUserErrorMessage,
  });

  final HomeStatus status;
  final List<UserEntity> users;
  final String searchQuery;
  final AgeFilter ageFilter;
  final bool isAddingUser;
  final String? errorMessage;
  final String? addUserErrorMessage;

  bool get isLoading =>
      status == HomeStatus.initial || status == HomeStatus.loading;

  /// Users filtered by [ageFilter] and [searchQuery] against name or phone.
  List<UserEntity> get filteredUsers {
    final trimmed = searchQuery.trim().toLowerCase();
    final normalizedPhoneQuery = trimmed.replaceAll(RegExp(r'[\s\-()]'), '');

    return users.where((user) {
      final matchesAge = switch (ageFilter) {
        AgeFilter.all => true,
        AgeFilter.below60 => user.age < 60,
        AgeFilter.above60 => user.age >= 60,
      };
      if (!matchesAge) return false;
      if (trimmed.isEmpty) return true;

      final matchesName = user.name.toLowerCase().contains(trimmed);
      if (matchesName) return true;

      final phoneLower = user.phone.toLowerCase();
      if (phoneLower.contains(trimmed)) return true;

      if (normalizedPhoneQuery.isNotEmpty) {
        final normalizedPhone = phoneLower.replaceAll(RegExp(r'[\s\-()]'), '');
        if (normalizedPhone.contains(normalizedPhoneQuery)) return true;
      }

      return false;
    }).toList();
  }

  HomeState copyWith({
    HomeStatus? status,
    List<UserEntity>? users,
    String? searchQuery,
    AgeFilter? ageFilter,
    bool? isAddingUser,
    String? errorMessage,
    String? addUserErrorMessage,
    bool clearError = false,
    bool clearAddUserError = false,
  }) {
    return HomeState(
      status: status ?? this.status,
      users: users ?? this.users,
      searchQuery: searchQuery ?? this.searchQuery,
      ageFilter: ageFilter ?? this.ageFilter,
      isAddingUser: isAddingUser ?? this.isAddingUser,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      addUserErrorMessage: clearAddUserError
          ? null
          : (addUserErrorMessage ?? this.addUserErrorMessage),
    );
  }
}
