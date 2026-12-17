import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';
import 'package:totalx_test/features/home/presentation/provider/home_provider.dart';
import 'package:totalx_test/features/home/presentation/widgets/home_search_bar.dart';
import 'package:totalx_test/features/home/presentation/widgets/home_user_list.dart';
import 'package:totalx_test/features/home/presentation/widgets/user_filter_bottom_sheet.dart';

/// Main body of the home screen containing search, filter, section title, and user list.
class HomeBody extends StatelessWidget {
  const HomeBody({
    super.key,
    required this.searchController,
    required this.homeNotifier,
  });

  final TextEditingController searchController;
  final HomeNotifier homeNotifier;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 11),
        HomeSearchBar(
          controller: searchController,
          onChanged: homeNotifier.updateSearchQuery,
          onClear: () => homeNotifier.updateSearchQuery(''),
          onFilterTap: () => UserFilterBottomSheet.show(
            context,
            homeNotifier: homeNotifier,
          ),
        ),
        const SizedBox(height: 15),
        const Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppTheme.homeHorizontalPadding,
          ),
          child: Text(
            'Users Lists',
            style: AppTheme.homeSectionTitleStyle,
          ),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: ListenableBuilder(
            listenable: homeNotifier,
            builder: (context, _) {
              return HomeUserList(
                state: homeNotifier.state,
                onRetry: homeNotifier.startWatching,
                onLoadMore: homeNotifier.loadMore,
              );
            },
          ),
        ),
      ],
    );
  }
}
