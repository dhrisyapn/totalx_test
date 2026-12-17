import 'package:material_ui/material_ui.dart';

class AppTheme {
  AppTheme._();

  /// Bundled font families. The font files live in `assets/fonts` and are
  /// declared in `pubspec.yaml`, so no font is ever downloaded at runtime.
  static const String montserratFamily = 'Montserrat';
  static const String interFamily = 'Inter';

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
  static const Color homeShimmerBase = Color(0xFFE0E0E0);
  static const Color homeShimmerHighlight = Color(0xFFF5F5F5);

  // Add user sheet tokens
  static const Color addUserLabelColor = Color(0x99333333);
  static const Color addUserFieldBorder = Color(0x3D000000);
  static const Color addUserHintColor = Color(0x66333333);
  static const Color addUserSaveButtonBg = Color(0xFF1782FF);
  static const Color addUserCancelButtonBg = Color(0x80CCCCCC);
  static const Color addUserCancelButtonText = Color(0x80000000);
  static const Color addUserAvatarTop = Color(0xFF00B8FF);
  static const Color addUserAvatarBottom = Color(0xFF256EFF);
  static const Color addUserAvatarOverlay = Color(0xBF01285F);
  static const Color addUserErrorColor = Color(0xFFD32F2F);

  // Filter sheet tokens
  static const Color filterRadioUnselectedBorder = Color(0xFFCCCCCC);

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

  static const double addUserSheetRadius = 16;
  static const double addUserMaxWidth = 380;
  static const double addUserAvatarSize = 80;
  static const double addUserAvatarOverlayHeight = 24;
  static const double addUserFieldRadius = 8;
  static const double addUserButtonWidth = 95;
  static const double addUserButtonHeight = 40;
  static const double addUserButtonRadius = 8;

  static const double filterRadioSize = 20;
  static const double filterRadioSelectedBorderWidth = 5;
  static const double filterRadioUnselectedBorderWidth = 1;

  static const TextStyle headerTitleStyle = TextStyle(
    fontFamily: montserratFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: textPrimary,
  );

  static const TextStyle welcomeLabelStyle = TextStyle(
    fontFamily: montserratFamily,
    fontSize: 26,
    fontWeight: FontWeight.w600,
    color: primaryBlue,
  );

  static const TextStyle brandTitleStyle = TextStyle(
    fontFamily: montserratFamily,
    fontSize: 29,
    fontWeight: FontWeight.w600,
    color: primaryBlue,
  );

  static const TextStyle googleButtonTextStyle = TextStyle(
    fontFamily: montserratFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: textBlack,
  );

  static const TextStyle termsTextStyle = TextStyle(
    fontFamily: montserratFamily,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: textBlack,
  );

  static const TextStyle termsLinkStyle = TextStyle(
    fontFamily: montserratFamily,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: linkBlue,
  );

  static const TextStyle homeLocationTextStyle = TextStyle(
    fontFamily: montserratFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: Colors.white,
  );

  static const TextStyle homeSearchHintStyle = TextStyle(
    fontFamily: montserratFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: homeSearchHintColor,
  );

  static const TextStyle homeSearchInputStyle = TextStyle(
    fontFamily: montserratFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: homeCardTextColor,
  );

  static const TextStyle homeSectionTitleStyle = TextStyle(
    fontFamily: montserratFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: homeSectionTitleColor,
  );

  static const TextStyle homeUserNameStyle = TextStyle(
    fontFamily: montserratFamily,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: homeCardTextColor,
  );

  static const TextStyle homeUserAgeStyle = TextStyle(
    fontFamily: montserratFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: homeCardTextColor,
  );

  static const TextStyle homeEmptyStateStyle = TextStyle(
    fontFamily: montserratFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: homeSectionTitleColor,
  );

  static const TextStyle addUserErrorStyle = TextStyle(
    fontFamily: montserratFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: addUserErrorColor,
  );

  static const TextStyle addUserTitleStyle = TextStyle(
    fontFamily: montserratFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: textBlack,
    height: 23 / 13,
  );

  static const TextStyle addUserLabelStyle = TextStyle(
    fontFamily: montserratFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: addUserLabelColor,
    height: 23 / 12,
  );

  static const TextStyle addUserInputStyle = TextStyle(
    fontFamily: montserratFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: textPrimary,
    height: 23 / 14,
  );

  static const TextStyle addUserHintStyle = TextStyle(
    fontFamily: montserratFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: addUserHintColor,
    height: 23 / 13,
  );

  static const TextStyle addUserCancelButtonStyle = TextStyle(
    fontFamily: montserratFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: addUserCancelButtonText,
    height: 23 / 12,
  );

  static const TextStyle addUserSaveButtonStyle = TextStyle(
    fontFamily: montserratFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: Colors.white,
    height: 23 / 12,
  );

  static const TextStyle filterTitleStyle = TextStyle(
    fontFamily: montserratFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: textBlack,
  );

  static const TextStyle filterOptionStyle = TextStyle(
    fontFamily: montserratFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: textPrimary,
  );

  static final ThemeData lightTheme = _buildLightTheme();

  static ThemeData _buildLightTheme() {
    final baseTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: seedColor),
      scaffoldBackgroundColor: scaffoldBackground,
    );

    final interTextTheme = baseTheme.textTheme.apply(
      fontFamily: interFamily,
    );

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
