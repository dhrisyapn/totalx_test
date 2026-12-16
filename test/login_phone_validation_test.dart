import 'package:country_picker/country_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/routes/app_routes.dart';
import 'package:totalx_test/core/theme/app_theme.dart';
import 'package:totalx_test/features/auth/presentation/pages/login_screen.dart';
import 'package:totalx_test/features/auth/presentation/utils/phone_number_validator.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('PhoneNumberValidator unit tests', () {
    final india = Country.parse('IN');
    final us = Country.parse('US');
    final uk = Country.parse('GB');

    test('rejects empty, too short, and too long numbers', () {
      expect(
        PhoneNumberValidator.validate(value: '', country: india),
        'Enter your phone number',
      );
      expect(
        PhoneNumberValidator.validate(value: '98765', country: india),
        'Enter a valid mobile number for India',
      );
      expect(
        PhoneNumberValidator.validate(value: '987654321012345', country: india),
        'Enter a valid mobile number for India',
      );
    });

    test('validates numbers per country and rejects cross-country mismatches',
        () {
      expect(
        PhoneNumberValidator.validate(value: '9876543210', country: india),
        isNull,
      );
      expect(
        PhoneNumberValidator.validate(value: '2025550119', country: india),
        'Enter a valid mobile number for India',
      );
      expect(
        PhoneNumberValidator.validate(value: '2025550119', country: us),
        isNull,
      );
      expect(
        PhoneNumberValidator.validate(value: '7911123456', country: uk),
        isNull,
      );
      expect(
        PhoneNumberValidator.validate(value: '7911123456', country: india),
        'Enter a valid mobile number for India',
      );
    });

    test('handles leading trunk prefix 0 and builds E.164 strings', () {
      expect(
        PhoneNumberValidator.validate(value: '09876543210', country: india),
        isNull,
      );
      expect(
        PhoneNumberValidator.toE164(digits: '09876543210', country: india),
        '+919876543210',
      );
      expect(
        PhoneNumberValidator.toE164(digits: '2025550119', country: us),
        '+12025550119',
      );
    });

    test('falls back to 6-15 digits when country is missing from IsoCode', () {
      final unknownIsoCountry = Country(
        phoneCode: '999',
        countryCode: 'ZZ',
        e164Sc: 0,
        geographic: true,
        level: 1,
        name: 'Testland',
        example: '123456',
        displayName: 'Testland (ZZ)',
        displayNameNoCountryCode: 'Testland',
        e164Key: '999-ZZ-0',
      );

      expect(
        PhoneNumberValidator.validate(
          value: '12345',
          country: unknownIsoCountry,
        ),
        'Enter a valid mobile number for Testland',
      );
      expect(
        PhoneNumberValidator.validate(
          value: '123456',
          country: unknownIsoCountry,
        ),
        isNull,
      );
      expect(
        PhoneNumberValidator.toE164(
          digits: '123456',
          country: unknownIsoCountry,
        ),
        '+999123456',
      );
    });
  });

  group('LoginScreen widget tests', () {
    Widget buildTestApp({ValueChanged<String?>? onOtpNavigated}) {
      final router = GoRouter(
        initialLocation: AppRoutes.login,
        routes: [
          GoRoute(
            path: AppRoutes.login,
            builder: (_, _) => const LoginScreen(),
          ),
          GoRoute(
            path: AppRoutes.otp,
            builder: (_, state) {
              final extra = state.extra as String?;
              onOtpNavigated?.call(extra);
              return const Scaffold(body: Text('OTP Screen'));
            },
          ),
        ],
      );

      return MaterialApp.router(
        theme: AppTheme.lightTheme,
        routerConfig: router,
      );
    }

    testWidgets(
      'defaults to IN, filters bottom sheet, re-validates on switch, and submits E.164',
      (tester) async {
        String? navigatedPhone;

        await tester.pumpWidget(
          buildTestApp(onOtpNavigated: (phone) => navigatedPhone = phone),
        );
        await tester.pumpAndSettle();

        // Default country is IN (+91 with Indian flag emoji).
        expect(find.text('🇮🇳'), findsOneWidget);
        expect(find.text('+91'), findsOneWidget);

        // Empty submit shows required error.
        await tester.tap(find.text('Send code'));
        await tester.pump();
        expect(find.text('Enter your phone number'), findsOneWidget);
        expect(navigatedPhone, isNull);

        // Enter a valid US number while IN is still selected -> error for India.
        await tester.enterText(find.byType(TextFormField), '2025550119');
        await tester.pump();
        expect(
          find.text('Enter a valid mobile number for India'),
          findsOneWidget,
        );

        // Open bottom sheet and search by dial code with leading '+'.
        await tester.tap(find.text('+91'));
        await tester.pumpAndSettle();
        expect(find.byType(ListView), findsOneWidget);

        final searchField = find.byWidgetPredicate(
          (widget) =>
              widget is TextField &&
              widget.decoration?.hintText == 'Search country or dial code',
        );
        await tester.enterText(searchField, '+1');
        await tester.pump();
        expect(find.text('United States'), findsOneWidget);

        // Also verify filtering by country name.
        await tester.enterText(searchField, 'united states');
        await tester.pump();
        expect(find.text('United States'), findsOneWidget);
        expect(find.text('India'), findsNothing);

        // Select United States; sheet closes and existing input re-validates cleanly.
        await tester.tap(find.text('United States'));
        await tester.pumpAndSettle();

        expect(find.text('🇺🇸'), findsOneWidget);
        expect(find.text('+1'), findsOneWidget);
        expect(
          find.text('Enter a valid mobile number for India'),
          findsNothing,
        );
        expect(
          find.text('Enter a valid mobile number for United States'),
          findsNothing,
        );

        // Submit navigates to OTP with E.164 string.
        await tester.tap(find.text('Send code'));
        await tester.pumpAndSettle();
        expect(navigatedPhone, '+12025550119');
        expect(find.text('OTP Screen'), findsOneWidget);
      },
    );

    testWidgets('enforces digits-only and 15-digit cap on input', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField),
        '12a34b56789012345678',
      );
      await tester.pump();

      final field = tester.widget<TextFormField>(find.byType(TextFormField));
      expect(field.controller?.text, '123456789012345');
    });
  });
}
