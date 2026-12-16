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
  });

  final String label;
  final Color backgroundColor;
  final TextStyle textStyle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppTheme.addUserButtonRadius);

    return Material(
      color: backgroundColor,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: SizedBox(
          width: AppTheme.addUserButtonWidth,
          height: AppTheme.addUserButtonHeight,
          child: Center(
            child: Text(label, style: textStyle),
          ),
        ),
      ),
    );
  }
}
