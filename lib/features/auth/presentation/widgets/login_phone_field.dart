import 'package:country_picker/country_picker.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';
import 'package:totalx_test/features/auth/presentation/utils/phone_number_validator.dart';

/// Labeled mobile number input with a tappable country code selector.
class LoginPhoneField extends StatelessWidget {
  const LoginPhoneField({
    super.key,
    this.fieldKey,
    required this.controller,
    required this.selectedCountry,
    required this.onCountryTap,
    required this.validator,
  });

  final GlobalKey<FormFieldState<String>>? fieldKey;
  final TextEditingController controller;
  final Country selectedCountry;
  final VoidCallback onCountryTap;
  final FormFieldValidator<String> validator;

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    final borderRadius = BorderRadius.circular(AppTheme.loginInputRadius);
    final hintText = selectedCountry.example.isNotEmpty
        ? selectedCountry.example
        : 'Enter mobile number';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mobile number',
          style: AppTheme.loginFieldLabelStyle,
        ),
        const SizedBox(height: 8),
        TextFormField(
          key: fieldKey,
          controller: controller,
          keyboardType: TextInputType.phone,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(
              PhoneNumberValidator.maxE164Digits,
            ),
          ],
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: validator,
          style: AppTheme.loginInputTextStyle,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: AppTheme.homeCardBackground,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 16,
              horizontal: 14,
            ),
            hintText: hintText,
            hintStyle: AppTheme.loginInputHintStyle,
            errorMaxLines: 2,
            prefixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
            prefixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(width: 14),
                InkWell(
                  onTap: onCountryTap,
                  borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          selectedCountry.flagEmoji,
                          style: AppTheme.loginCountryCodeStyle,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '+${selectedCountry.phoneCode}',
                          style: AppTheme.loginCountryCodeStyle,
                        ),
                        const SizedBox(width: 4),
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
              ],
            ),
            border: OutlineInputBorder(
              borderRadius: borderRadius,
              borderSide: const BorderSide(
                color: AppTheme.loginInputBorder,
                width: 1,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: borderRadius,
              borderSide: const BorderSide(
                color: AppTheme.loginInputBorder,
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: borderRadius,
              borderSide: const BorderSide(
                color: AppTheme.loginTitleColor,
                width: 1,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: borderRadius,
              borderSide: BorderSide(
                color: errorColor,
                width: 1,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: borderRadius,
              borderSide: BorderSide(
                color: errorColor,
                width: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
