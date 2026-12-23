import 'package:tdb_shuttle_mobile/core/utils/digit_normalizer.dart';

abstract final class PhoneNormalizer {
  static final RegExp _indianTenDigit = RegExp(r'^[6-9]\d{9}$');

  /// Strips spaces/hyphens, normalizes Unicode digits, and removes `+91` or leading `0`.
  static String normalizeIndianMobile(String raw) {
    final ascii = DigitNormalizer.normalize(raw).replaceAll(RegExp(r'[\s\-()]'), '');
    if (ascii.startsWith('+91') && ascii.length == 13) {
      return ascii.substring(3);
    }
    if (ascii.startsWith('91') && ascii.length == 12) {
      return ascii.substring(2);
    }
    if (ascii.startsWith('0') && ascii.length == 11) {
      return ascii.substring(1);
    }
    return ascii;
  }

  static bool isValidIndianMobile(String raw) {
    final normalized = normalizeIndianMobile(raw);
    return _indianTenDigit.hasMatch(normalized);
  }
}
