import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';

/// Bottom sheet displaying selectable countries with their dial codes.
class CountryCodePickerSheet extends StatelessWidget {
  const CountryCodePickerSheet({
    super.key,
    required this.selectedCode,
  });

  final String selectedCode;

  static const List<({String name, String code})> _countries = [
    (name: 'United States', code: '+1'),
    (name: 'India', code: '+91'),
    (name: 'United Kingdom', code: '+44'),
    (name: 'Canada', code: '+1'),
    (name: 'Australia', code: '+61'),
    (name: 'Germany', code: '+49'),
    (name: 'France', code: '+33'),
    (name: 'United Arab Emirates', code: '+971'),
    (name: 'Singapore', code: '+65'),
    (name: 'Japan', code: '+81'),
  ];

  /// Opens the country list sheet and returns the selected dial code.
  static Future<String?> show(
    BuildContext context, {
    required String selectedCode,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppTheme.homeCardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.loginIconBoxRadius),
        ),
      ),
      builder: (_) => CountryCodePickerSheet(selectedCode: selectedCode),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.loginHorizontalPadding,
              20,
              AppTheme.loginHorizontalPadding,
              12,
            ),
            child: Text(
              'Select country',
              style: AppTheme.loginHeaderStyle,
            ),
          ),
          const Divider(height: 1, color: AppTheme.loginDividerColor),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: _countries.length,
              separatorBuilder: (_, _) => const Divider(
                height: 1,
                color: AppTheme.loginDividerColor,
              ),
              itemBuilder: (context, index) {
                final country = _countries[index];
                final isSelected = country.code == selectedCode;

                return InkWell(
                  onTap: () => Navigator.of(context).pop(country.code),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.loginHorizontalPadding,
                      vertical: 14,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          country.name,
                          style: isSelected
                              ? AppTheme.loginCountryCodeStyle
                              : AppTheme.loginInputTextStyle,
                        ),
                        Text(
                          country.code,
                          style: AppTheme.loginCountryCodeStyle,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
