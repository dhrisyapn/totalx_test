import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';
import 'package:totalx_test/features/home/presentation/states/home_state.dart';
import 'package:totalx_test/features/home/presentation/widgets/user_list_card.dart';
import 'package:totalx_test/features/home/presentation/widgets/user_list_shimmer.dart';

/// Renders the home users list across loading, error, empty, and loaded states.
class HomeUserList extends StatelessWidget {
  const HomeUserList({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onLoadMore,
  });

  /// Distance from the end of the list that triggers the next page.
  static const double loadMoreThreshold = 300;

  final HomeState state;
  final VoidCallback onRetry;
  final Future<void> Function() onLoadMore;

  @override
  Widget build(BuildContext context) {
    if (state.isLoading) {
      return const UserListShimmer();
    }

    if (state.status == HomeStatus.error && state.users.isEmpty) {
      return _UserListErrorView(
        message: state.errorMessage ?? 'Unable to load contacts.',
        onRetry: onRetry,
      );
    }

    final filteredUsers = state.filteredUsers;
    if (filteredUsers.isEmpty) {
      final hasActiveFilters =
          state.searchQuery.trim().isNotEmpty || state.ageFilter != AgeFilter.all;
      return _UserListEmptyView(hasActiveFilters: hasActiveFilters);
    }

    final hasFooter = state.hasMore || state.isLoadingMore;

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification is ScrollUpdateNotification &&
            notification.metrics.extentAfter < loadMoreThreshold) {
          unawaited(onLoadMore());
        }
        return false;
      },
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(
          AppTheme.homeHorizontalPadding,
          0,
          AppTheme.homeHorizontalPadding,
          96,
        ),
        itemCount: filteredUsers.length + (hasFooter ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= filteredUsers.length) {
            return const _LoadMoreIndicator();
          }
          final user = filteredUsers[index];
          return Padding(
            padding: EdgeInsets.only(
              bottom: index < filteredUsers.length - 1 ? 8 : 0,
            ),
            child: UserListCard(
              key: ValueKey(user.id),
              name: user.name,
              age: user.age,
              imageUrl: user.imageUrl,
            ),
          );
        },
      ),
    );
  }
}

class _LoadMoreIndicator extends StatelessWidget {
  const _LoadMoreIndicator();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 18),
      child: Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.2,
            color: AppTheme.homeDarkSurface,
          ),
        ),
      ),
    );
  }
}

class _UserListErrorView extends StatelessWidget {
  const _UserListErrorView({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.homeHorizontalPadding * 2,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              style: AppTheme.homeEmptyStateStyle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Material(
              color: AppTheme.homeDarkSurface,
              borderRadius: BorderRadius.circular(AppTheme.addUserButtonRadius),
              child: InkWell(
                onTap: onRetry,
                borderRadius: BorderRadius.circular(AppTheme.addUserButtonRadius),
                child: const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Text(
                    'Retry',
                    style: AppTheme.addUserSaveButtonStyle,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserListEmptyView extends StatelessWidget {
  const _UserListEmptyView({required this.hasActiveFilters});

  final bool hasActiveFilters;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        hasActiveFilters ? 'No matching contacts found.' : 'No contacts added yet.',
        style: AppTheme.homeEmptyStateStyle,
      ),
    );
  }
}
