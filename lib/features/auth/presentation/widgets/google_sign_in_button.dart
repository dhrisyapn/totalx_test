import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/assets/app_assets.dart';
import 'package:totalx_test/core/theme/app_theme.dart';

/// Outlined button that triggers Google sign-in and shows a loading spinner.
class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({
    super.key,
    this.onTap,
    this.isLoading = false,
  });

  final VoidCallback? onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(AppTheme.buttonRadius);

    return Material(
      color: Colors.transparent,
      borderRadius: borderRadius,
      child: InkWell(
        onTap: isLoading ? null : onTap,
        borderRadius: borderRadius,
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(
            minHeight: AppTheme.buttonHeight,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            border: Border.all(color: AppTheme.buttonBorder, width: 1),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: AppTheme.primaryBlue,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(AppAssets.googleIcon, width: 24, height: 24),
                    const SizedBox(width: 10),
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
