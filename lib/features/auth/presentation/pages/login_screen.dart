import 'package:country_picker/country_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/assets/app_assets.dart';
import 'package:totalx_test/core/routes/app_routes.dart';
import 'package:totalx_test/core/theme/app_theme.dart';
import 'package:totalx_test/features/auth/presentation/utils/phone_number_validator.dart';
import 'package:totalx_test/features/auth/presentation/widgets/button_widget.dart';
import 'package:totalx_test/features/auth/presentation/widgets/country_code_picker_sheet.dart';
import 'package:totalx_test/features/auth/presentation/widgets/login_phone_field.dart';

/// Mobile number login screen (Step 1 of 2).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey<FormFieldState<String>> _phoneFieldKey =
      GlobalKey<FormFieldState<String>>();
  final TextEditingController _phoneController = TextEditingController();
  Country _selectedCountry = Country.parse('IN');

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _onCountryTap() async {
    final pickedCountry = await CountryBottomSheet.show(
      context,
      selectedCountry: _selectedCountry,
    );
    if (pickedCountry != null && mounted) {
      setState(() {
        _selectedCountry = pickedCountry;
      });
      if (_phoneController.text.isNotEmpty) {
        // Re-validate after the frame so the field uses the updated country.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _phoneFieldKey.currentState?.validate();
          }
        });
      }
    }
  }

  void _onSendCodeTap() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final e164Phone = PhoneNumberValidator.toE164(
      digits: _phoneController.text,
      country: _selectedCountry,
    );
    context.push(AppRoutes.otp, extra: e164Phone);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.loginHorizontalPadding,
            24,
            AppTheme.loginHorizontalPadding,
            24,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: AppTheme.loginHeaderHeight,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Log in', style: AppTheme.loginHeaderStyle),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.loginSoftBlue,
                          borderRadius: BorderRadius.circular(
                            AppTheme.loginBadgeRadius,
                          ),
                        ),
                        child: Text(
                          'STEP 1 OF 2',
                          style: AppTheme.loginStepBadgeStyle,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: AppTheme.loginIconBoxSize,
                    height: AppTheme.loginIconBoxSize,
                    decoration: BoxDecoration(
                      color: AppTheme.loginSoftBlue,
                      borderRadius: BorderRadius.circular(
                        AppTheme.loginIconBoxRadius,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Image.asset(
                      AppAssets.mobilePhone,
                      width: AppTheme.loginIconSize,
                      height: AppTheme.loginIconSize,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Enter your mobile number',
                  style: AppTheme.loginHeadlineStyle,
                ),
                const SizedBox(height: 8),
                Text(
                  'We’ll text you a 6-digit code to log in.',
                  style: AppTheme.loginSubtitleStyle,
                ),
                const SizedBox(height: 32),
                LoginPhoneField(
                  fieldKey: _phoneFieldKey,
                  controller: _phoneController,
                  selectedCountry: _selectedCountry,
                  onCountryTap: _onCountryTap,
                  validator: (value) => PhoneNumberValidator.validate(
                    value: value,
                    country: _selectedCountry,
                  ),
                ),
                const SizedBox(height: 16),
                ButtonWidget(onTap: _onSendCodeTap),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
