// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malayalam (`ml`).
class AppLocalizationsMl extends AppLocalizations {
  AppLocalizationsMl([String locale = 'ml']) : super(locale);

  @override
  String get appTitle => 'ടിഡിബി ഷട്ടിൽ';

  @override
  String get retry => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get cancel => 'റദ്ദാക്കുക';

  @override
  String get confirm => 'സ്ഥിരീകരിക്കുക';

  @override
  String get save => 'സേവ് ചെയ്യുക';

  @override
  String get searchHint => 'തിരയുക...';

  @override
  String get allFilter => 'എല്ലാം';

  @override
  String get offlineBannerMessage =>
      'നിങ്ങൾ ഓഫ്‌ലൈനിലാണ്. കണക്ട് ചെയ്യുമ്പോൾ ഡാറ്റ സമന്വയിപ്പിക്കും.';

  @override
  String get emptyStateTitle => 'ഇവിടെ ഒന്നും ലഭ്യമല്ല';

  @override
  String get emptyStateSubtitle => 'വിവരങ്ങൾ ചേർത്തതിന് ശേഷം ഇവിടെ കാണാം.';

  @override
  String get errorStateTitle => 'എന്തോ പിശക് സംഭവിച്ചു';

  @override
  String get networkErrorMessage =>
      'നെറ്റ്‌വർക്ക് തകരാർ. ദയവായി വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get requiredFieldError => 'ഈ വിവരം നിർബന്ധമാണ്';

  @override
  String get invalidPhoneError => 'ശരിയായ 10 അക്ക മൊബൈൽ നമ്പർ നൽകുക';

  @override
  String get invalidEmailError => 'ശരിയായ ഇമെയിൽ വിലാസം നൽകുക';

  @override
  String get weakPasswordError =>
      'കുറഞ്ഞത് 6 അക്ഷരങ്ങളും ഒരു അക്കവും ഉപയോഗിക്കുക';

  @override
  String get passwordMismatchError => 'പാസ്‌വേഡുകൾ തമ്മിൽ പൊരുത്തപ്പെടുന്നില്ല';

  @override
  String get invalidOtpError => 'ശരിയായ 6 അക്ക OTP നൽകുക';

  @override
  String get invalidNumberError => 'ശരിയായ സംഖ്യ നൽകുക';

  @override
  String get maxLengthError => 'പരമാവധി അക്ഷരപരിധി കഴിഞ്ഞു';

  @override
  String get selectLanguage => 'ഭാഷ തിരഞ്ഞെടുക്കുക';

  @override
  String get themeLight => 'ലൈറ്റ്';

  @override
  String get themeDark => 'ഡാർക്ക്';

  @override
  String get themeSystem => 'സിസ്റ്റം';

  @override
  String get tripsIntro =>
      'യാത്രാ തീയതിയും തീർത്ഥാടക ഷട്ടിൽ റൂട്ടും തിരഞ്ഞെടുക്കുക — സീറ്റ് ലഭ്യതയും ബുക്കിംഗും ഇവിടെ കാണാം.';

  @override
  String departureSection(String date) {
    return 'പുറപ്പെടുന്ന സമയം · $date';
  }

  @override
  String tripCount(int loaded, int total) {
    return '$total യാത്രകളിൽ $loaded എണ്ണം';
  }

  @override
  String get loadingTrips => 'ഷട്ടിൽ യാത്രകൾ ലോഡ് ചെയ്യുന്നു...';

  @override
  String get tripsLoadFailed => 'യാത്രകൾ ലോഡ് ചെയ്യാനായില്ല';

  @override
  String get noTrips => 'ഷട്ടിൽ യാത്രകൾ ലഭ്യമല്ല';

  @override
  String noTripsForDate(String date) {
    return 'ഈ റൂട്ടിൽ $date തീയതിക്ക് യാത്രകളില്ല.';
  }

  @override
  String get pickAnotherDate => 'മറ്റൊരു തീയതി തിരഞ്ഞെടുക്കുക';

  @override
  String get loadMoreTrips => 'കൂടുതൽ യാത്രകൾ കാണുക';

  @override
  String get retryTripsPage => 'കൂടുതൽ യാത്രകൾ വീണ്ടും ലോഡ് ചെയ്യുക';

  @override
  String get previousSelection => 'മുമ്പത്തെ തിരഞ്ഞെടുപ്പ്';

  @override
  String get myBookings => 'എന്റെ ബുക്കിംഗുകൾ';

  @override
  String get toggleTheme => 'തീം മാറ്റുക';

  @override
  String selectRouteLabel(String route) {
    return '$route റൂട്ട് തിരഞ്ഞെടുക്കുക';
  }

  @override
  String selectTravelDate(String date) {
    return 'യാത്രാ തീയതി തിരഞ്ഞെടുക്കുക. നിലവിലെ തീയതി: $date';
  }

  @override
  String get fixedSchedule => 'നിശ്ചിത സമയത്തെ തീർത്ഥാടക ഷട്ടിലുകൾ · TDB';

  @override
  String get bookingTitle => 'ഷട്ടിൽ സീറ്റുകൾ ബുക്ക് ചെയ്യുക';

  @override
  String get pilgrimName => 'തീർത്ഥാടകന്റെ പേര്';

  @override
  String get fullNameHint => 'പൂർണ്ണ പേര് നൽകുക';

  @override
  String get phoneNumber => 'ഫോൺ നമ്പർ';

  @override
  String get mobileNumberHint => '10 അക്ക മൊബൈൽ നമ്പർ';

  @override
  String seatCount(int count) {
    return 'സീറ്റുകളുടെ എണ്ണം (പരമാവധി $count)';
  }

  @override
  String seatCountHint(int count) {
    return '1 - $count';
  }

  @override
  String get enterSeatCount => 'സീറ്റുകളുടെ എണ്ണം നൽകുക';

  @override
  String get minSeatsError => 'കുറഞ്ഞത് 1 സീറ്റ് തിരഞ്ഞെടുക്കുക';

  @override
  String maxSeatsError(int count) {
    return 'ബാക്കിയുള്ള $count സീറ്റിൽ കൂടുതൽ തിരഞ്ഞെടുക്കാനാവില്ല';
  }

  @override
  String get tripNoLongerBookable => 'ഈ യാത്രയിൽ ഇനി ബുക്ക് ചെയ്യാനാവില്ല.';

  @override
  String get reserveSeats => 'സീറ്റുകൾ റിസർവ് ചെയ്യുന്നു...';

  @override
  String get confirmBooking => 'ബുക്കിംഗ് സ്ഥിരീകരിക്കുക';

  @override
  String get discardBookingAttempt => 'ബുക്കിംഗ് ശ്രമം ഉപേക്ഷിക്കുക';

  @override
  String bookingSuccess(String name, int count) {
    return '$name ന്റെ ബുക്കിംഗ് സ്ഥിരീകരിച്ചു. $count സീറ്റ് റിസർവ് ചെയ്തു.';
  }

  @override
  String get bookingFailedAnnouncement =>
      'ബുക്കിംഗ് പരാജയപ്പെട്ടു. ഫോമിൽ കാണിച്ച പിശക് പരിശോധിക്കുക.';

  @override
  String get bookingsHeadline => 'നിങ്ങളുടെ തീർത്ഥാടക ബുക്കിംഗുകൾ.';

  @override
  String get bookingsSubtitle =>
      'ഷട്ടിൽ വിവരങ്ങളും ബുക്കിംഗ് നിലയും ഇവിടെ കാണാം.';

  @override
  String get couldNotLoadBookings => 'ബുക്കിംഗുകൾ ലോഡ് ചെയ്യാനായില്ല';

  @override
  String get noBookingsTitle => 'ബുക്കിംഗുകളൊന്നുമില്ല';

  @override
  String get noBookingsSubtitle =>
      'യാത്രാ സ്ക്രീനിൽ ഷട്ടിൽ ബുക്ക് ചെയ്താൽ വിവരങ്ങൾ ഇവിടെ കാണാം.';

  @override
  String departureLabel(String date, String time) {
    return 'പുറപ്പെടൽ: $date · $time';
  }

  @override
  String seatsAndBookingId(int count, String id) {
    return 'സീറ്റുകൾ: $count · ബുക്കിംഗ് $id';
  }

  @override
  String get confirmedStatus => 'സ്ഥിരീകരിച്ചു';

  @override
  String get cancelledStatus => 'റദ്ദാക്കി';

  @override
  String get cancelBooking => 'ബുക്കിംഗ് റദ്ദാക്കുക';

  @override
  String get cancelBookingConfirmation =>
      'ഈ ബുക്കിംഗ് റദ്ദാക്കണമെന്ന് ഉറപ്പാണോ?';

  @override
  String get keepBooking => 'ബുക്കിംഗ് നിലനിർത്തുക';

  @override
  String get departedCancellationReason =>
      'ഈ യാത്ര പുറപ്പെട്ടു. ഇനി ബുക്കിംഗ് റദ്ദാക്കാനാവില്ല.';

  @override
  String get dateUnavailable => 'തീയതി ലഭ്യമല്ല';

  @override
  String get timeUnavailable => 'സമയം ലഭ്യമല്ല';

  @override
  String get backToTrips => 'യാത്രകളിലേക്ക് മടങ്ങുക';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageMalayalam => 'മലയാളം';

  @override
  String get routeNilakkalPamba => 'നിലയ്ക്കൽ → പമ്പ';

  @override
  String get routePambaNilakkal => 'പമ്പ → നിലയ്ക്കൽ';

  @override
  String get routeChengannurPamba => 'ചെങ്ങന്നൂർ → പമ്പ';

  @override
  String get routeBaseShuttle => 'ബേസ് ഷട്ടിൽ';

  @override
  String get routeReturnShuttle => 'മടക്ക ഷട്ടിൽ';

  @override
  String get routeRailExpress => 'റെയിൽ എക്സ്പ്രസ്';

  @override
  String remainingSeats(int count) {
    return '$count സീറ്റുകൾ ബാക്കി';
  }

  @override
  String departedSeats(int count) {
    return 'പുറപ്പെട്ടു · $count സീറ്റുകൾ';
  }

  @override
  String get fullSeats => 'നിറഞ്ഞു · 0 സീറ്റ്';

  @override
  String get tripFull => 'യാത്ര നിറഞ്ഞു';

  @override
  String get departedStatus => 'പുറപ്പെട്ടു';

  @override
  String get bookSeats => 'സീറ്റുകൾ ബുക്ക് ചെയ്യുക';

  @override
  String get shuttleDeparture => 'ഷട്ടിൽ പുറപ്പെടൽ';

  @override
  String seatsLeft(int count) {
    return '$count സീറ്റ് ബാക്കി';
  }

  @override
  String get homeHeadlineStart => 'പുണ്യ തീർത്ഥാടക';

  @override
  String get homeHeadlineMiddle => 'ഷട്ടിലുകൾ';

  @override
  String get homeHeadlineEnd => ', ഒരുമിച്ച്.';

  @override
  String get tripOriginNilakkal => 'നിലയ്ക്കൽ ബേസ്';

  @override
  String get tripOriginPamba => 'പമ്പ ത്രിവേണി';

  @override
  String get tripDestinationPamba => 'പമ്പ ത്രിവേണി';

  @override
  String get tripDestinationNilakkal => 'നിലയ്ക്കൽ ബേസ്';

  @override
  String get tripOriginChengannur => 'ചെങ്ങന്നൂർ സ്റ്റേഷൻ';

  @override
  String get tripNameRequired =>
      'തീർത്ഥാടകന്റെ പേര് നൽകുക (കുറഞ്ഞത് 2 അക്ഷരങ്ങൾ)';

  @override
  String get phoneRequired => 'ഫോൺ നമ്പർ നൽകണം';

  @override
  String get phoneInvalid => 'ശരിയായ 10 അക്ക മൊബൈൽ നമ്പർ നൽകുക';

  @override
  String get decreaseSeats => 'സീറ്റുകളുടെ എണ്ണം കുറയ്ക്കുക';

  @override
  String get increaseSeats => 'സീറ്റുകളുടെ എണ്ണം കൂട്ടുക';

  @override
  String get bookingSubmitError =>
      'ബുക്കിംഗ് സ്ഥിരീകരിക്കാനായില്ല. ഫോം പരിശോധിച്ച് വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get cancellationFailed =>
      'റദ്ദാക്കാനായില്ല. ബുക്കിംഗ് സ്ഥിരീകരിച്ച നിലയിൽ തുടരും. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get cancellationSucceeded => 'ബുക്കിംഗ് റദ്ദാക്കി.';

  @override
  String get previousMonth => 'മുമ്പത്തെ മാസം';

  @override
  String get nextMonth => 'അടുത്ത മാസം';

  @override
  String get previousYear => 'മുമ്പത്തെ വർഷം';

  @override
  String get nextYear => 'അടുത്ത വർഷം';

  @override
  String get chooseMonthYear => 'മാസവും വർഷവും തിരഞ്ഞെടുക്കുക';
}
