import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';
import 'package:totalx_test/features/home/presentation/widgets/add_user_bottom_sheet.dart';
import 'package:totalx_test/features/home/presentation/widgets/home_app_bar.dart';
import 'package:totalx_test/features/home/presentation/widgets/home_search_bar.dart';
import 'package:totalx_test/features/home/presentation/widgets/user_list_card.dart';

/// Home screen displaying location header, search bar, user list, and FAB.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const List<({String name, int age})> _sampleUsers = [
    (name: 'Martin Dokidis', age: 34),
    (name: 'Marilyn Rosser', age: 34),
    (name: 'Cristofer Lipshutz', age: 34),
    (name: 'Wilson Botosh', age: 34),
    (name: 'Anika Saris', age: 34),
    (name: 'Phillip Gouse', age: 34),
    (name: 'Wilson Bergson', age: 34),
  ];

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
      floatingActionButton: Material(
        color: AppTheme.homeDarkSurface,
        shape: const CircleBorder(),
        elevation: 4,
        child: InkWell(
          onTap: () => AddUserBottomSheet.show(context),
          customBorder: const CircleBorder(),
          child: const SizedBox(
            width: AppTheme.homeFabSize,
            height: AppTheme.homeFabSize,
            child: Icon(Icons.add, color: Colors.white, size: 30),
          ),
        ),
      ),
    );
  }
}
