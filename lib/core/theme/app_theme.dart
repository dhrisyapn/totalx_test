import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class AppTheme {
  AppTheme._();

  static const Color seedColor = Colors.deepPurple;
  static const Color scaffoldBackground = Color(0xFFFAFAFA);
  static const Color primaryBlue = Color(0xFF05609A);
  static const Color linkBlue = Color(0xFF2873F0);
  static const Color textPrimary = Color(0xFF333333);
  static const Color textBlack = Colors.black;
  static const Color buttonBorder = Color(0x1F000000);

  // Home page tokens
  static const Color homeScaffoldBackground = Color(0xFFEBEBEB);
  static const Color homeDarkSurface = Color(0xFF100E09);
  static const Color homeStatusBarColor = Colors.black;
  static const Color homeCardBackground = Colors.white;
  static const Color homeCardShadow = Color(0x40000000);
  static const Color homeSearchFill = Color(0x4DFFFFFF);
  static const Color homeSearchBorder = Color(0x4D000000);
  static const Color homeSearchIconColor = Color(0xB3000000);
  static const Color homeSearchHintColor = Color(0x66000000);
  static const Color homeSectionTitleColor = Color(0xB3000000);
  static const Color homeCardTextColor = Color(0xCC000000);
  static const Color homeAvatarBackground = Color(0xFFE0E0E0);
  static const Color homeAvatarIconColor = Color(0xFF757575);

  // Login screen tokens
  static const Color loginTitleColor = Color(0xFF161C2C);
  static const Color loginSubtitleColor = Color(0xFF4F596C);
  static const Color loginSoftBlue = Color(0xFFEBF0FF);
  static const Color loginInputBorder = Color(0xFF9AA6BA);
  static const Color loginDividerColor = Color(0xFFC8D0DC);
  static const Color loginHintColor = Color(0xFF626D80);

  // OTP screen tokens
  static const Color otpBackButtonBorder = Color(0xFFCDD4E1);
  static const Color otpAccentBlue = Color(0xFF2549CF);
  static const Color otpBoxBorder = Color(0xFFB4BECE);
  static const Color otpDisabledButtonBg = Color(0xFFE7EBF3);
  static const Color otpDisabledButtonText = Color(0xFF525D72);

  // Add user sheet tokens
  static const Color addUserLabelColor = Color(0x99333333);
  static const Color addUserFieldBorder = Color(0x3D000000);
  static const Color addUserHintColor = Color(0xCC333333);
  static const Color addUserSaveButtonBg = Color(0xFF1782FF);
  static const Color addUserCancelButtonBg = Color(0x80CCCCCC);
  static const Color addUserCancelButtonText = Color(0x80000000);
  static const Color addUserAvatarTop = Color(0xFF00B8FF);
  static const Color addUserAvatarBottom = Color(0xFF256EFF);
  static const Color addUserAvatarOverlay = Color(0xBF01285F);

  static const double screenHorizontalPadding = 16;
  static const double buttonHeight = 48;
  static const double buttonRadius = 8;
  static const double mutedOpacity = 0.5;

  static const double homeHorizontalPadding = 10;
  static const double homeHeaderHeight = 69;
  static const double homeSearchHeight = 44;
  static const double homeSearchRadius = 36;
  static const double homeFilterSize = 32;
  static const double homeFilterRadius = 8;
  static const double homeCardHeight = 76;
  static const double homeCardRadius = 12;
  static const double homeAvatarSize = 60;
  static const double homeFabSize = 60;

  static const double loginHorizontalPadding = 24;
  static const double loginHeaderHeight = 44;
  static const double loginBadgeRadius = 99;
  static const double loginIconBoxSize = 56;
  static const double loginIconBoxRadius = 16;
  static const double loginIconSize = 28;
  static const double loginInputHeight = 54;
  static const double loginInputRadius = 12;
  static const double loginButtonHeight = 52;
  static const double loginButtonRadius = 12;

  static const double otpBackButtonSize = 44;
  static const double otpBackIconSize = 20;
  static const double otpBoxHeight = 54;
  static const double otpBoxRadius = 10;
  static const double otpFooterHeight = 44;

  static const double addUserSheetRadius = 16;
  static const double addUserMaxWidth = 380;
  static const double addUserAvatarSize = 80;
  static const double addUserAvatarOverlayHeight = 24;
  static const double addUserFieldRadius = 8;
  static const double addUserButtonWidth = 95;
  static const double addUserButtonHeight = 40;
  static const double addUserButtonRadius = 8;

  static TextStyle get headerTitleStyle => GoogleFonts.montserrat(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: textPrimary,
  );

  static TextStyle get welcomeLabelStyle => GoogleFonts.montserrat(
    fontSize: 26,
    fontWeight: FontWeight.w600,
    color: primaryBlue,
  );

  static TextStyle get brandTitleStyle => GoogleFonts.montserrat(
    fontSize: 29,
    fontWeight: FontWeight.w600,
    color: primaryBlue,
  );

  static TextStyle get googleButtonTextStyle => GoogleFonts.inter(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: textBlack,
  );

  static TextStyle get termsTextStyle => GoogleFonts.montserrat(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: textBlack,
  );

  static TextStyle get termsLinkStyle => GoogleFonts.montserrat(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: linkBlue,
  );

  static TextStyle get homeLocationTextStyle => GoogleFonts.montserrat(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: Colors.white,
  );

  static TextStyle get homeSearchHintStyle => GoogleFonts.montserrat(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: homeSearchHintColor,
  );

  static TextStyle get homeSearchInputStyle => GoogleFonts.montserrat(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: homeCardTextColor,
  );

  static TextStyle get homeSectionTitleStyle => GoogleFonts.montserrat(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: homeSectionTitleColor,
  );

  static TextStyle get homeUserNameStyle => GoogleFonts.montserrat(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: homeCardTextColor,
  );

  static TextStyle get homeUserAgeStyle => GoogleFonts.montserrat(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: homeCardTextColor,
  );

  static TextStyle get loginHeaderStyle => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: loginTitleColor,
    height: 22 / 16,
  );

  static TextStyle get loginStepBadgeStyle => GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: homeDarkSurface,
    height: 16 / 11,
    letterSpacing: 0.6,
  );

  static TextStyle get loginHeadlineStyle => GoogleFonts.inter(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: loginTitleColor,
    height: 34 / 28,
  );

  static TextStyle get loginSubtitleStyle => GoogleFonts.inter(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: loginSubtitleColor,
    height: 22 / 15,
  );

  static TextStyle get loginFieldLabelStyle => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: loginTitleColor,
    height: 20 / 14,
  );

  static TextStyle get loginCountryCodeStyle => GoogleFonts.inter(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: loginTitleColor,
    height: 22 / 15,
  );

  static TextStyle get loginInputTextStyle => GoogleFonts.inter(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: loginTitleColor,
    height: 22 / 15,
  );

  static TextStyle get loginInputHintStyle => GoogleFonts.inter(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: loginHintColor,
    height: 22 / 15,
  );

  static TextStyle get loginPrimaryButtonTextStyle => GoogleFonts.inter(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    height: 20 / 15,
  );

  static TextStyle get otpLinkTextStyle => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: otpAccentBlue,
    height: 20 / 14,
  );

  static TextStyle get otpMutedTextStyle => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: loginSubtitleColor,
    height: 20 / 14,
  );

  static TextStyle get otpDisabledButtonTextStyle => GoogleFonts.inter(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: otpDisabledButtonText,
    height: 20 / 15,
  );

  static TextStyle get otpDigitTextStyle => GoogleFonts.inter(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: loginTitleColor,
  );

  static TextStyle get addUserTitleStyle => GoogleFonts.montserrat(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: textBlack,
    height: 23 / 13,
  );

  static TextStyle get addUserLabelStyle => GoogleFonts.montserrat(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: addUserLabelColor,
    height: 23 / 12,
  );

  static TextStyle get addUserInputStyle => GoogleFonts.montserrat(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: textPrimary,
    height: 23 / 14,
  );

  static TextStyle get addUserHintStyle => GoogleFonts.montserrat(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: addUserHintColor,
    height: 23 / 14,
  );

  static TextStyle get addUserCancelButtonStyle => GoogleFonts.montserrat(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: addUserCancelButtonText,
    height: 23 / 12,
  );

  static TextStyle get addUserSaveButtonStyle => GoogleFonts.montserrat(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: Colors.white,
    height: 23 / 12,
  );

  static ThemeData get lightTheme {
    final baseTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: seedColor),
      scaffoldBackgroundColor: scaffoldBackground,
    );

    final interTextTheme = GoogleFonts.interTextTheme(baseTheme.textTheme);

    return baseTheme.copyWith(
      textTheme: interTextTheme.copyWith(
        titleLarge: headerTitleStyle,
        titleSmall: googleButtonTextStyle,
        headlineMedium: welcomeLabelStyle,
        headlineLarge: brandTitleStyle,
        labelLarge: googleButtonTextStyle,
        bodySmall: termsTextStyle,
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.centerLeft,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
          side: const BorderSide(color: buttonBorder, width: 1),
          foregroundColor: textBlack,
        ),
      ),
    );
  }
}
