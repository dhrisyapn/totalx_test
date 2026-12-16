import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';

/// Primary action button supporting active and inactive states.
class ButtonWidget extends StatelessWidget {
  const ButtonWidget({
    super.key,
    required this.onTap,
    this.label = 'Send code',
    this.isEnabled = true,
  });

  final VoidCallback? onTap;
  final String label;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    final buttonRadius = BorderRadius.circular(AppTheme.loginButtonRadius);

    return Material(
      color: isEnabled
          ? AppTheme.homeDarkSurface
          : AppTheme.otpDisabledButtonBg,
      borderRadius: buttonRadius,
      child: InkWell(
        onTap: isEnabled ? onTap : null,
        borderRadius: buttonRadius,
        child: Container(
          height: AppTheme.loginButtonHeight,
          alignment: Alignment.center,
          child: Text(
            label,
            style: isEnabled
                ? AppTheme.loginPrimaryButtonTextStyle
                : AppTheme.otpDisabledButtonTextStyle,
          ),
        ),
      ),
    );
  }
}
