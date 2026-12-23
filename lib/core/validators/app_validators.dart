import 'package:tdb_shuttle_mobile/core/utils/digit_normalizer.dart';
import 'package:tdb_shuttle_mobile/core/utils/phone_normalizer.dart';

/// Centralized form validators enforcing App Form Standards across all screens.
abstract final class AppValidators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );

  /// Required text validator (trims whitespace; whitespace-only counts as empty).
  static String? requiredText(
    String? value, {
    required String message,
    int minLength = 1,
    int maxLength = 500,
    String? maxLengthMessage,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty || trimmed.length < minLength) {
      return message;
    }
    if (trimmed.length > maxLength) {
      return maxLengthMessage ?? message;
    }
    return null;
  }

  /// Optional text validator: empty/whitespace is allowed, enforces [maxLength] when filled.
  static String? optionalText(
    String? value, {
    required String maxLengthMessage,
    int maxLength = 500,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    return trimmed.length > maxLength ? maxLengthMessage : null;
  }

  /// Validates a 10-digit Indian mobile number (supports Malayalam/Arabic/Hindi digits).
  static String? indianPhone(
    String? value, {
    required String requiredMessage,
    required String invalidMessage,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return requiredMessage;
    }
    if (!PhoneNormalizer.isValidIndianMobile(trimmed)) {
      return invalidMessage;
    }
    return null;
  }

  /// Validates an email address (required or optional).
  static String? email(
    String? value, {
    required String invalidMessage,
    String? requiredMessage,
    bool isRequired = true,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return isRequired ? (requiredMessage ?? invalidMessage) : null;
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return invalidMessage;
    }
    return null;
  }

  /// Validates password strength: minimum 6 chars, at least 1 letter and 1 digit.
  static String? strongPassword(
    String? value, {
    required String requiredMessage,
    required String weakMessage,
    int minLength = 6,
  }) {
    final raw = value ?? '';
    if (raw.trim().isEmpty) {
      return requiredMessage;
    }
    final normalized = DigitNormalizer.normalize(raw);
    final hasLetter = RegExp('[A-Za-z]').hasMatch(raw);
    final hasDigit = RegExp(r'\d').hasMatch(normalized);
    if (raw.length < minLength || !hasLetter || !hasDigit) {
      return weakMessage;
    }
    return null;
  }

  /// Login password check (required only, no strength/confirm leak).
  static String? loginPassword(
    String? value, {
    required String requiredMessage,
  }) {
    final raw = value ?? '';
    if (raw.trim().isEmpty) {
      return requiredMessage;
    }
    return null;
  }

  /// Confirm-password check: required and must match [password] character-for-character.
  static String? confirmPassword(
    String? value, {
    required String password,
    required String requiredMessage,
    required String mismatchMessage,
  }) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return requiredMessage;
    }
    if (raw != password) {
      return mismatchMessage;
    }
    return null;
  }

  /// Validates a 6-digit OTP (normalizes Unicode digits first).
  static String? otpSixDigit(
    String? value, {
    required String requiredMessage,
    required String invalidMessage,
  }) {
    final normalized = DigitNormalizer.normalize(value?.trim() ?? '');
    if (normalized.isEmpty) {
      return requiredMessage;
    }
    if (!RegExp(r'^\d{6}$').hasMatch(normalized)) {
      return invalidMessage;
    }
    return null;
  }

  /// Validates numeric input (supports Malayalam/Arabic-Indic/Hindi digits).
  static String? positiveNumber(
    String? value, {
    required String requiredMessage,
    required String invalidMessage,
    bool allowZero = false,
  }) {
    final normalized = DigitNormalizer.normalize(value?.trim() ?? '');
    if (normalized.isEmpty) {
      return requiredMessage;
    }
    final parsed = num.tryParse(normalized);
    if (parsed == null || (allowZero ? parsed < 0 : parsed <= 0)) {
      return invalidMessage;
    }
    return null;
  }
}
