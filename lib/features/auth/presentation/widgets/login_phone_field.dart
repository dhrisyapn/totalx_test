import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';

/// Labeled mobile number input with a tappable country code selector.
class LoginPhoneField extends StatelessWidget {
  const LoginPhoneField({
    super.key,
    required this.controller,
    required this.selectedCountryCode,
    required this.onCountryTap,
  });

  final TextEditingController controller;
  final String selectedCountryCode;
  final VoidCallback onCountryTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mobile number',
          style: AppTheme.loginFieldLabelStyle,
        ),
        const SizedBox(height: 8),
        Container(
          height: AppTheme.loginInputHeight,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppTheme.homeCardBackground,
            borderRadius: BorderRadius.circular(AppTheme.loginInputRadius),
            border: Border.all(
              color: AppTheme.loginInputBorder,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              InkWell(
                onTap: onCountryTap,
                borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        selectedCountryCode,
                        style: AppTheme.loginCountryCodeStyle,
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.keyboard_arrow_down,
                        size: 16,
                        color: AppTheme.loginSubtitleColor,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 1,
                height: 22,
                color: AppTheme.loginDividerColor,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.phone,
                  style: AppTheme.loginInputTextStyle,
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    hintText: '(555) 000-0000',
                    hintStyle: AppTheme.loginInputHintStyle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
