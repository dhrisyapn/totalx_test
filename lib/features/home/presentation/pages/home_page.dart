import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';
import 'package:totalx_test/features/auth/presentation/provider/auth_session_provider.dart';
import 'package:totalx_test/features/home/presentation/provider/home_provider.dart';
import 'package:totalx_test/features/home/presentation/widgets/add_user_bottom_sheet.dart';
import 'package:totalx_test/features/home/presentation/widgets/home_add_user_fab.dart';
import 'package:totalx_test/features/home/presentation/widgets/home_app_bar.dart';
import 'package:totalx_test/features/home/presentation/widgets/home_body.dart';
import 'package:totalx_test/features/home/presentation/widgets/user_list_shimmer.dart';

/// Home screen displaying location header, search bar, user list, and FAB.
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.homeNotifier,
    this.onPickImage,
    this.sessionNotifier,
  });

  final HomeNotifier? homeNotifier;
  final Future<String?> Function()? onPickImage;

  /// Session notifier used to end the session from the overflow menu.
  final AuthSessionNotifier? sessionNotifier;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  HomeNotifier? _homeNotifier;
  bool _ownsNotifier = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.homeNotifier != null) {
      _homeNotifier = widget.homeNotifier;
      return;
    }

    // The data layer is created after the first frame so the route transition
    // is not blocked by the Firebase setup.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _homeNotifier = HomeNotifier.create();
        _ownsNotifier = true;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (_ownsNotifier) {
      _homeNotifier?.dispose();
    }
    super.dispose();
  }

  Future<void> _handleSignOut() async {
    // Only the remote session ends here. Locally stored avatars are kept so
    // they are still there the next time the app is opened.
    await widget.sessionNotifier?.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = _homeNotifier;

    if (notifier == null) {
      return const Scaffold(
        backgroundColor: AppTheme.homeScaffoldBackground,
        appBar: HomeAppBar(),
        body: UserListShimmer(),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.homeScaffoldBackground,
      appBar: HomeAppBar(
        onSignOut: widget.sessionNotifier == null ? null : _handleSignOut,
      ),
      body: HomeBody(
        searchController: _searchController,
        homeNotifier: notifier,
      ),
      floatingActionButton: HomeAddUserFab(
        onTap: () => AddUserBottomSheet.show(
          context,
          homeNotifier: notifier,
          onPickImage: widget.onPickImage,
        ),
      ),
    );
  }
}
