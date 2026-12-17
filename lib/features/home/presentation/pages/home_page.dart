import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';
import 'package:totalx_test/features/home/presentation/provider/home_provider.dart';
import 'package:totalx_test/features/home/presentation/widgets/add_user_bottom_sheet.dart';
import 'package:totalx_test/features/home/presentation/widgets/home_add_user_fab.dart';
import 'package:totalx_test/features/home/presentation/widgets/home_app_bar.dart';
import 'package:totalx_test/features/home/presentation/widgets/home_search_bar.dart';
import 'package:totalx_test/features/home/presentation/widgets/user_list_card.dart';

/// Home screen displaying location header, search bar, user list, and FAB.
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.homeNotifier,
    this.onPickImage,
  });

  final HomeNotifier? homeNotifier;
  final Future<String?> Function()? onPickImage;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const List<({String name, int age})> _sampleUsers = [
    (name: 'Martin Dokidis', age: 34),
    (name: 'Marilyn Rosser', age: 34),
    (name: 'Cristofer Lipshutz', age: 34),
    (name: 'Wilson Botosh', age: 34),
    (name: 'Anika Saris', age: 34),
    (name: 'Phillip Gouse', age: 34),
    (name: 'Wilson Bergson', age: 34),
  ];

  late final HomeNotifier _homeNotifier;
  late final bool _ownsNotifier;

  @override
  void initState() {
    super.initState();
    _ownsNotifier = widget.homeNotifier == null;
    _homeNotifier = widget.homeNotifier ?? HomeNotifier.create();
  }

  @override
  void dispose() {
    if (_ownsNotifier) {
      _homeNotifier.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.homeScaffoldBackground,
      appBar: const HomeAppBar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 11),
          const HomeSearchBar(),
          const SizedBox(height: 15),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.homeHorizontalPadding,
            ),
            child: Text(
              'Users Lists',
              style: AppTheme.homeSectionTitleStyle,
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.homeHorizontalPadding,
                0,
                AppTheme.homeHorizontalPadding,
                96,
              ),
              itemCount: _sampleUsers.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final user = _sampleUsers[index];
                return UserListCard(
                  name: user.name,
                  age: user.age,
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: HomeAddUserFab(
        onTap: () => AddUserBottomSheet.show(
          context,
          homeNotifier: _homeNotifier,
          onPickImage: widget.onPickImage,
        ),
      ),
    );
  }
}
