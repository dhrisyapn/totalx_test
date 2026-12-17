import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';

/// Circular dark floating action button that opens the add-user modal.
class HomeAddUserFab extends StatelessWidget {
  const HomeAddUserFab({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.homeDarkSurface,
      shape: const CircleBorder(),
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: const SizedBox(
          width: AppTheme.homeFabSize,
          height: AppTheme.homeFabSize,
          child: Icon(Icons.add, color: Colors.white, size: 30),
        ),
      ),
    );
  }
}
