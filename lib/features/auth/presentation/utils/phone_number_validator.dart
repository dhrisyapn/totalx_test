import 'package:country_picker/country_picker.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';

/// Validates and formats phone numbers using the selected [Country].
class PhoneNumberValidator {
  PhoneNumberValidator._();

  static const int maxE164Digits = 15;
  static const int fallbackMinDigits = 6;

  /// Returns an error message when [value] is invalid for [country], or null.
  static String? validate({
    required String? value,
    required Country country,
  }) {
    final digits = (value ?? '').trim();
    if (digits.isEmpty) {
      return 'Enter your phone number';
    }

    final iso = IsoCode.values.asNameMap()[country.countryCode];
    if (iso == null) {
      if (digits.length < fallbackMinDigits || digits.length > maxE164Digits) {
        return 'Enter a valid mobile number for ${country.name}';
      }
      return null;
    }

    try {
      final phone = PhoneNumber.parse(digits, callerCountry: iso);
      final isValid =
          phone.isoCode == iso && phone.isValid(type: PhoneNumberType.mobile);
      if (!isValid) {
        return 'Enter a valid mobile number for ${country.name}';
      }
      return null;
    } on PhoneNumberException {
      return 'Enter a valid mobile number for ${country.name}';
    }
  }

  /// Builds the E.164 phone number string for [digits] and [country].
  static String toE164({
    required String digits,
    required Country country,
  }) {
    final trimmed = digits.trim();
    final iso = IsoCode.values.asNameMap()[country.countryCode];
    if (iso == null) {
      return '+${country.phoneCode}$trimmed';
    }
    final phone = PhoneNumber.parse(trimmed, callerCountry: iso);
    return phone.international;
  }
}
