// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'TDB Shuttle';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get save => 'Save';

  @override
  String get searchHint => 'Search...';

  @override
  String get allFilter => 'All';

  @override
  String get offlineBannerMessage =>
      'You are offline. Changes will sync when connected.';

  @override
  String get emptyStateTitle => 'Nothing here yet';

  @override
  String get emptyStateSubtitle => 'Items will appear here once created.';

  @override
  String get errorStateTitle => 'Something went wrong';

  @override
  String get networkErrorMessage =>
      'Network connection failed. Please try again.';

  @override
  String get requiredFieldError => 'This field is required';

  @override
  String get invalidPhoneError => 'Enter a valid 10-digit mobile number';

  @override
  String get invalidEmailError => 'Enter a valid email address';

  @override
  String get weakPasswordError =>
      'Use at least 6 characters with a letter and a number';

  @override
  String get passwordMismatchError => 'Passwords do not match';

  @override
  String get invalidOtpError => 'Enter a valid 6-digit OTP';

  @override
  String get invalidNumberError => 'Enter a valid number';

  @override
  String get maxLengthError => 'Maximum length exceeded';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';
}
