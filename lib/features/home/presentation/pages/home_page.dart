import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';
import 'package:totalx_test/features/home/presentation/provider/home_provider.dart';
import 'package:totalx_test/features/home/presentation/widgets/add_user_bottom_sheet.dart';
import 'package:totalx_test/features/home/presentation/widgets/home_add_user_fab.dart';
import 'package:totalx_test/features/home/presentation/widgets/home_app_bar.dart';
import 'package:totalx_test/features/home/presentation/widgets/home_body.dart';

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
  late final HomeNotifier _homeNotifier;
  late final bool _ownsNotifier;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ownsNotifier = widget.homeNotifier == null;
    _homeNotifier = widget.homeNotifier ?? HomeNotifier.create();
  }

  @override
  void dispose() {
    _searchController.dispose();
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
      body: HomeBody(
        searchController: _searchController,
        homeNotifier: _homeNotifier,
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
