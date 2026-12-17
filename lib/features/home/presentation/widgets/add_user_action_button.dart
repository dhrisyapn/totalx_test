import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';

/// Compact action button used for Cancel and Save in the add-user modal.
class AddUserActionButton extends StatelessWidget {
  const AddUserActionButton({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textStyle,
    required this.onTap,
    this.isLoading = false,
    this.enabled = true,
  });

  final String label;
  final Color backgroundColor;
  final TextStyle textStyle;
  final VoidCallback onTap;
  final bool isLoading;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppTheme.addUserButtonRadius);
    final isInteractive = enabled && !isLoading;

    return Material(
      color: backgroundColor,
      borderRadius: radius,
      child: InkWell(
        onTap: isInteractive ? onTap : null,
        borderRadius: radius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppTheme.addUserButtonWidth,
            minHeight: AppTheme.addUserButtonHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Center(
              child: isLoading
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: textStyle.color ?? Colors.white,
                      ),
                    )
                  : Text(label, style: textStyle),
            ),
          ),
        ),
      ),
    );
  }
}
