// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'टीडीबी शटल';

  @override
  String get retry => 'पुनः प्रयास करें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get confirm => 'पुष्टि करें';

  @override
  String get save => 'सहेजें';

  @override
  String get searchHint => 'खोजें...';

  @override
  String get allFilter => 'सभी';

  @override
  String get offlineBannerMessage =>
      'आप ऑफ़लाइन हैं। कनेक्ट होने पर डेटा सिंक हो जाएगा।';

  @override
  String get emptyStateTitle => 'यहाँ अभी कुछ नहीं है';

  @override
  String get emptyStateSubtitle => 'आइटम बनने के बाद यहाँ दिखाई देंगे।';

  @override
  String get errorStateTitle => 'कुछ गलत हो गया';

  @override
  String get networkErrorMessage =>
      'नेटवर्क कनेक्शन विफल रहा। कृपया पुनः प्रयास करें।';

  @override
  String get requiredFieldError => 'यह फ़ील्ड आवश्यक है';

  @override
  String get invalidPhoneError => 'मान्य 10 अंकों का मोबाइल नंबर दर्ज करें';

  @override
  String get invalidEmailError => 'मान्य ईमेल पता दर्ज करें';

  @override
  String get weakPasswordError => 'कम से कम 6 अक्षर और एक अंक का उपयोग करें';

  @override
  String get passwordMismatchError => 'पासवर्ड मेल नहीं खाते';

  @override
  String get invalidOtpError => 'मान्य 6 अंकों का ओटीपी दर्ज करें';

  @override
  String get invalidNumberError => 'मान्य संख्या दर्ज करें';

  @override
  String get maxLengthError => 'अधिकतम लंबाई पार हो गई';

  @override
  String get selectLanguage => 'भाषा चुनें';

  @override
  String get themeLight => 'लाइट';

  @override
  String get themeDark => 'डार्क';

  @override
  String get themeSystem => 'सिस्टम';
}
