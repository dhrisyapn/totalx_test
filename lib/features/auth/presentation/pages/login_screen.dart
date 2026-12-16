import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/assets/app_assets.dart';
import 'package:totalx_test/core/routes/app_routes.dart';
import 'package:totalx_test/core/snackbar_service.dart';
import 'package:totalx_test/core/theme/app_theme.dart';
import 'package:totalx_test/features/auth/presentation/widgets/country_code_picker_sheet.dart';
import 'package:totalx_test/features/auth/presentation/widgets/login_phone_field.dart';

/// Mobile number login screen (Step 1 of 2).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  String _selectedCountryCode = '+1';

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _onCountryTap() async {
    final pickedCode = await CountryCodePickerSheet.show(
      context,
      selectedCode: _selectedCountryCode,
    );
    if (pickedCode != null && mounted) {
      setState(() {
        _selectedCountryCode = pickedCode;
      });
    }
  }

  void _onSendCodeTap() {
    if (_phoneController.text.trim().isEmpty) {
      SnackbarService.showError('Phone number is needed');
      return;
    }

    context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final buttonRadius = BorderRadius.circular(AppTheme.loginButtonRadius);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.loginHorizontalPadding,
            24,
            AppTheme.loginHorizontalPadding,
            24,
          ),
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
                controller: _phoneController,
                selectedCountryCode: _selectedCountryCode,
                onCountryTap: _onCountryTap,
              ),
              const SizedBox(height: 16),
              Material(
                color: AppTheme.homeDarkSurface,
                borderRadius: buttonRadius,
                child: InkWell(
                  onTap: _onSendCodeTap,
                  borderRadius: buttonRadius,
                  child: Container(
                    height: AppTheme.loginButtonHeight,
                    alignment: Alignment.center,
                    child: Text(
                      'Send code',
                      style: AppTheme.loginPrimaryButtonTextStyle,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
