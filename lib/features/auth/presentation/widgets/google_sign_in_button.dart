import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/assets/app_assets.dart';
import 'package:totalx_test/core/routes/app_routes.dart';
import 'package:totalx_test/core/theme/app_theme.dart';

class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(AppTheme.buttonRadius);

    return Material(
      color: Colors.transparent,
      borderRadius: borderRadius,
      child: InkWell(
        onTap: onTap ?? () => context.go(AppRoutes.home),
        borderRadius: borderRadius,
        child: Container(
          width: double.infinity,
          height: AppTheme.buttonHeight,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            border: Border.all(color: AppTheme.buttonBorder, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(AppAssets.googleIcon, width: 24, height: 24),
              const SizedBox(width: 8),
              Text(
                'Continue With Google',
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
