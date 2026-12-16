import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/assets/app_assets.dart';
import 'package:totalx_test/core/routes/app_routes.dart';
import 'package:totalx_test/core/theme/app_theme.dart';
import 'package:totalx_test/features/auth/presentation/widgets/button_widget.dart';
import 'package:totalx_test/features/auth/presentation/widgets/otp_code_input.dart';

/// Verification code screen (Step 2 of 2).
class OtpScreen extends StatefulWidget {
  const OtpScreen({
    super.key,
    required this.phoneNumber,
  });

  final String phoneNumber;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  String _otpCode = '';

  bool get _isOtpComplete => _otpCode.length == 6;

  void _onBackTap() {
    if (context.canPop()) {
      context.pop();
    }
  }

  void _onVerifyCodeTap() {
    if (!_isOtpComplete) return;
    context.go(AppRoutes.home);
  }

  String _formatMaskedPhone(String rawPhone) {
    final trimmed = rawPhone.trim();
    if (trimmed.isEmpty) return '';

    final spaceIndex = trimmed.indexOf(' ');
    final hasCountryCode = trimmed.startsWith('+') && spaceIndex > 0;
    final countryCode = hasCountryCode ? trimmed.substring(0, spaceIndex) : '';
    final numberPart =
        hasCountryCode ? trimmed.substring(spaceIndex + 1) : trimmed;

    final digits = numberPart.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return trimmed;

    final masked = digits.length <= 4
        ? digits
        : '${'•' * (digits.length - 4)}${digits.substring(digits.length - 4)}';

    return countryCode.isNotEmpty ? '$countryCode $masked' : masked;
  }

  @override
  Widget build(BuildContext context) {
    final backRadius = BorderRadius.circular(AppTheme.loginButtonRadius);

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
                    Material(
                      color: AppTheme.homeCardBackground,
                      borderRadius: backRadius,
                      child: InkWell(
                        onTap: _onBackTap,
                        borderRadius: backRadius,
                        child: Container(
                          width: AppTheme.otpBackButtonSize,
                          height: AppTheme.otpBackButtonSize,
                          decoration: BoxDecoration(
                            borderRadius: backRadius,
                            border: Border.all(
                              color: AppTheme.otpBackButtonBorder,
                              width: 1,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.arrow_back,
                            size: AppTheme.otpBackIconSize,
                            color: AppTheme.loginTitleColor,
                          ),
                        ),
                      ),
                    ),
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
                        'STEP 2 OF 2',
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
                    AppAssets.smsMessage,
                    width: AppTheme.loginIconSize,
                    height: AppTheme.loginIconSize,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Enter verification code',
                style: AppTheme.loginHeadlineStyle,
              ),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'We sent a 6-digit code to\n',
                      style: AppTheme.loginSubtitleStyle,
                    ),
                    TextSpan(
                      text: '${_formatMaskedPhone(widget.phoneNumber)}.',
                      style: AppTheme.loginCountryCodeStyle,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: InkWell(
                  onTap: _onBackTap,
                  borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      'Edit number',
                      style: AppTheme.otpLinkTextStyle,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              OtpCodeInput(
                onChanged: (code) {
                  setState(() {
                    _otpCode = code;
                  });
                },
              ),
              const SizedBox(height: 16),
              ButtonWidget(
                label: 'Verify code',
                isEnabled: _isOtpComplete,
                onTap: _isOtpComplete ? _onVerifyCodeTap : null,
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: AppTheme.otpFooterHeight,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Didn’t get a code?',
                      style: AppTheme.otpMutedTextStyle,
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: () {},
                      borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          'Resend code',
                          style: AppTheme.otpLinkTextStyle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
