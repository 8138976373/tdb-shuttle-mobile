import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_ml.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('ml'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'TDB Shuttle'**
  String get appTitle;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get searchHint;

  /// No description provided for @allFilter.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allFilter;

  /// No description provided for @offlineBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Changes will sync when connected.'**
  String get offlineBannerMessage;

  /// No description provided for @emptyStateTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get emptyStateTitle;

  /// No description provided for @emptyStateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Items will appear here once created.'**
  String get emptyStateSubtitle;

  /// No description provided for @errorStateTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorStateTitle;

  /// No description provided for @networkErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Network connection failed. Please try again.'**
  String get networkErrorMessage;

  /// No description provided for @requiredFieldError.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get requiredFieldError;

  /// No description provided for @invalidPhoneError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit mobile number'**
  String get invalidPhoneError;

  /// No description provided for @invalidEmailError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get invalidEmailError;

  /// No description provided for @weakPasswordError.
  ///
  /// In en, this message translates to:
  /// **'Use at least 6 characters with a letter and a number'**
  String get weakPasswordError;

  /// No description provided for @passwordMismatchError.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordMismatchError;

  /// No description provided for @invalidOtpError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 6-digit OTP'**
  String get invalidOtpError;

  /// No description provided for @invalidNumberError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get invalidNumberError;

  /// No description provided for @maxLengthError.
  ///
  /// In en, this message translates to:
  /// **'Maximum length exceeded'**
  String get maxLengthError;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @tripsIntro.
  ///
  /// In en, this message translates to:
  /// **'Pick your pilgrim shuttle route and travel date — live seat availability, instant booking, nothing hidden.'**
  String get tripsIntro;

  /// No description provided for @departureSection.
  ///
  /// In en, this message translates to:
  /// **'Departures · {date}'**
  String departureSection(String date);

  /// No description provided for @tripCount.
  ///
  /// In en, this message translates to:
  /// **'{loaded} of {total} trip(s)'**
  String tripCount(int loaded, int total);

  /// No description provided for @loadingTrips.
  ///
  /// In en, this message translates to:
  /// **'Loading shuttle departures...'**
  String get loadingTrips;

  /// No description provided for @tripsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load trips'**
  String get tripsLoadFailed;

  /// No description provided for @noTrips.
  ///
  /// In en, this message translates to:
  /// **'No shuttles scheduled'**
  String get noTrips;

  /// No description provided for @noTripsForDate.
  ///
  /// In en, this message translates to:
  /// **'No trips found for this route on {date}.'**
  String noTripsForDate(String date);

  /// No description provided for @pickAnotherDate.
  ///
  /// In en, this message translates to:
  /// **'Pick Another Date'**
  String get pickAnotherDate;

  /// No description provided for @loadMoreTrips.
  ///
  /// In en, this message translates to:
  /// **'Load more departures'**
  String get loadMoreTrips;

  /// No description provided for @retryTripsPage.
  ///
  /// In en, this message translates to:
  /// **'Retry loading more trips'**
  String get retryTripsPage;

  /// No description provided for @previousSelection.
  ///
  /// In en, this message translates to:
  /// **'Previous selection'**
  String get previousSelection;

  /// No description provided for @myBookings.
  ///
  /// In en, this message translates to:
  /// **'My Bookings'**
  String get myBookings;

  /// No description provided for @toggleTheme.
  ///
  /// In en, this message translates to:
  /// **'Toggle theme'**
  String get toggleTheme;

  /// No description provided for @selectRouteLabel.
  ///
  /// In en, this message translates to:
  /// **'Select route {route}'**
  String selectRouteLabel(String route);

  /// No description provided for @selectTravelDate.
  ///
  /// In en, this message translates to:
  /// **'Select travel date. Current date: {date}'**
  String selectTravelDate(String date);

  /// No description provided for @fixedSchedule.
  ///
  /// In en, this message translates to:
  /// **'Fixed-schedule pilgrim shuttles · TDB'**
  String get fixedSchedule;

  /// No description provided for @bookingTitle.
  ///
  /// In en, this message translates to:
  /// **'Book Shuttle Seats'**
  String get bookingTitle;

  /// No description provided for @pilgrimName.
  ///
  /// In en, this message translates to:
  /// **'Pilgrim Name'**
  String get pilgrimName;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter full name'**
  String get fullNameHint;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @mobileNumberHint.
  ///
  /// In en, this message translates to:
  /// **'10-digit mobile number'**
  String get mobileNumberHint;

  /// No description provided for @seatCount.
  ///
  /// In en, this message translates to:
  /// **'Number of Seats (Max {count})'**
  String seatCount(int count);

  /// No description provided for @seatCountHint.
  ///
  /// In en, this message translates to:
  /// **'1 - {count}'**
  String seatCountHint(int count);

  /// No description provided for @enterSeatCount.
  ///
  /// In en, this message translates to:
  /// **'Enter number of seats'**
  String get enterSeatCount;

  /// No description provided for @minSeatsError.
  ///
  /// In en, this message translates to:
  /// **'Enter at least 1 seat'**
  String get minSeatsError;

  /// No description provided for @maxSeatsError.
  ///
  /// In en, this message translates to:
  /// **'Cannot exceed {count} remaining seats'**
  String maxSeatsError(int count);

  /// No description provided for @tripNoLongerBookable.
  ///
  /// In en, this message translates to:
  /// **'This trip is no longer available for booking.'**
  String get tripNoLongerBookable;

  /// No description provided for @reserveSeats.
  ///
  /// In en, this message translates to:
  /// **'Reserving Seats...'**
  String get reserveSeats;

  /// No description provided for @confirmBooking.
  ///
  /// In en, this message translates to:
  /// **'Confirm Booking'**
  String get confirmBooking;

  /// No description provided for @discardBookingAttempt.
  ///
  /// In en, this message translates to:
  /// **'Discard booking attempt'**
  String get discardBookingAttempt;

  /// No description provided for @bookingSuccess.
  ///
  /// In en, this message translates to:
  /// **'Booking confirmed for {name}. {count} seat(s) reserved.'**
  String bookingSuccess(String name, int count);

  /// No description provided for @bookingFailedAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Booking failed. Review the error shown in the booking form.'**
  String get bookingFailedAnnouncement;

  /// No description provided for @bookingsHeadline.
  ///
  /// In en, this message translates to:
  /// **'Your pilgrim bookings.'**
  String get bookingsHeadline;

  /// No description provided for @bookingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your shuttle details and booking status, all in one place.'**
  String get bookingsSubtitle;

  /// No description provided for @couldNotLoadBookings.
  ///
  /// In en, this message translates to:
  /// **'Could not load bookings'**
  String get couldNotLoadBookings;

  /// No description provided for @noBookingsTitle.
  ///
  /// In en, this message translates to:
  /// **'No bookings yet'**
  String get noBookingsTitle;

  /// No description provided for @noBookingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Book a shuttle from the trips screen and your details will appear here.'**
  String get noBookingsSubtitle;

  /// No description provided for @departureLabel.
  ///
  /// In en, this message translates to:
  /// **'Departure: {date} · {time}'**
  String departureLabel(String date, String time);

  /// No description provided for @seatsAndBookingId.
  ///
  /// In en, this message translates to:
  /// **'Seats: {count} · Booking {id}'**
  String seatsAndBookingId(int count, String id);

  /// No description provided for @confirmedStatus.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get confirmedStatus;

  /// No description provided for @cancelledStatus.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelledStatus;

  /// No description provided for @cancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get cancelBooking;

  /// No description provided for @cancelBookingConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this booking?'**
  String get cancelBookingConfirmation;

  /// No description provided for @keepBooking.
  ///
  /// In en, this message translates to:
  /// **'Keep booking'**
  String get keepBooking;

  /// No description provided for @departedCancellationReason.
  ///
  /// In en, this message translates to:
  /// **'This trip has departed. Its booking can no longer be cancelled.'**
  String get departedCancellationReason;

  /// No description provided for @dateUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Date unavailable'**
  String get dateUnavailable;

  /// No description provided for @timeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Time unavailable'**
  String get timeUnavailable;

  /// No description provided for @backToTrips.
  ///
  /// In en, this message translates to:
  /// **'Back to trips'**
  String get backToTrips;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageMalayalam.
  ///
  /// In en, this message translates to:
  /// **'മലയാളം'**
  String get languageMalayalam;

  /// No description provided for @routeNilakkalPamba.
  ///
  /// In en, this message translates to:
  /// **'Nilakkal → Pamba'**
  String get routeNilakkalPamba;

  /// No description provided for @routePambaNilakkal.
  ///
  /// In en, this message translates to:
  /// **'Pamba → Nilakkal'**
  String get routePambaNilakkal;

  /// No description provided for @routeChengannurPamba.
  ///
  /// In en, this message translates to:
  /// **'Chengannur → Pamba'**
  String get routeChengannurPamba;

  /// No description provided for @routeBaseShuttle.
  ///
  /// In en, this message translates to:
  /// **'Base Shuttle'**
  String get routeBaseShuttle;

  /// No description provided for @routeReturnShuttle.
  ///
  /// In en, this message translates to:
  /// **'Return Shuttle'**
  String get routeReturnShuttle;

  /// No description provided for @routeRailExpress.
  ///
  /// In en, this message translates to:
  /// **'Rail Express'**
  String get routeRailExpress;

  /// No description provided for @remainingSeats.
  ///
  /// In en, this message translates to:
  /// **'{count} seats remaining'**
  String remainingSeats(int count);

  /// No description provided for @departedSeats.
  ///
  /// In en, this message translates to:
  /// **'Departed · {count} seats'**
  String departedSeats(int count);

  /// No description provided for @fullSeats.
  ///
  /// In en, this message translates to:
  /// **'Full · 0 seats'**
  String get fullSeats;

  /// No description provided for @tripFull.
  ///
  /// In en, this message translates to:
  /// **'Trip Full'**
  String get tripFull;

  /// No description provided for @departedStatus.
  ///
  /// In en, this message translates to:
  /// **'Departed'**
  String get departedStatus;

  /// No description provided for @bookSeats.
  ///
  /// In en, this message translates to:
  /// **'Book Seats'**
  String get bookSeats;

  /// No description provided for @shuttleDeparture.
  ///
  /// In en, this message translates to:
  /// **'Shuttle Departure'**
  String get shuttleDeparture;

  /// No description provided for @seatsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String seatsLeft(int count);

  /// No description provided for @homeHeadlineStart.
  ///
  /// In en, this message translates to:
  /// **'Sacred pilgrim'**
  String get homeHeadlineStart;

  /// No description provided for @homeHeadlineMiddle.
  ///
  /// In en, this message translates to:
  /// **'shuttles'**
  String get homeHeadlineMiddle;

  /// No description provided for @homeHeadlineEnd.
  ///
  /// In en, this message translates to:
  /// **', together.'**
  String get homeHeadlineEnd;

  /// No description provided for @tripOriginNilakkal.
  ///
  /// In en, this message translates to:
  /// **'Nilakkal Base'**
  String get tripOriginNilakkal;

  /// No description provided for @tripOriginPamba.
  ///
  /// In en, this message translates to:
  /// **'Pamba Triveni'**
  String get tripOriginPamba;

  /// No description provided for @tripDestinationPamba.
  ///
  /// In en, this message translates to:
  /// **'Pamba Triveni'**
  String get tripDestinationPamba;

  /// No description provided for @tripDestinationNilakkal.
  ///
  /// In en, this message translates to:
  /// **'Nilakkal Base'**
  String get tripDestinationNilakkal;

  /// No description provided for @tripOriginChengannur.
  ///
  /// In en, this message translates to:
  /// **'Chengannur Station'**
  String get tripOriginChengannur;

  /// No description provided for @tripNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter pilgrim name (min 2 characters)'**
  String get tripNameRequired;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required'**
  String get phoneRequired;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit mobile number'**
  String get phoneInvalid;

  /// No description provided for @decreaseSeats.
  ///
  /// In en, this message translates to:
  /// **'Decrease number of seats'**
  String get decreaseSeats;

  /// No description provided for @increaseSeats.
  ///
  /// In en, this message translates to:
  /// **'Increase number of seats'**
  String get increaseSeats;

  /// No description provided for @bookingSubmitError.
  ///
  /// In en, this message translates to:
  /// **'We could not confirm this booking. Please review the form or try again.'**
  String get bookingSubmitError;

  /// No description provided for @cancellationFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not cancel. Your booking is still confirmed. Please try again.'**
  String get cancellationFailed;

  /// No description provided for @cancellationSucceeded.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled.'**
  String get cancellationSucceeded;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @previousYear.
  ///
  /// In en, this message translates to:
  /// **'Previous year'**
  String get previousYear;

  /// No description provided for @nextYear.
  ///
  /// In en, this message translates to:
  /// **'Next year'**
  String get nextYear;

  /// No description provided for @chooseMonthYear.
  ///
  /// In en, this message translates to:
  /// **'Choose month and year'**
  String get chooseMonthYear;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'ml'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'ml':
      return AppLocalizationsMl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
