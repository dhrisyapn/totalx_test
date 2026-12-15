import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';

/// Dark top header displaying the current location name.
class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({super.key, this.location = 'Nilambur'});

  final String location;

  @override
  Size get preferredSize => const Size.fromHeight(AppTheme.homeHeaderHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppTheme.homeDarkSurface,
      toolbarHeight: AppTheme.homeHeaderHeight,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: AppTheme.homeHorizontalPadding,
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: AppTheme.homeStatusBarColor,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.location_on, color: Colors.white, size: 17),
          const SizedBox(width: 4),
          Text(location, style: AppTheme.homeLocationTextStyle),
        ],
      ),
    );
  }
}
