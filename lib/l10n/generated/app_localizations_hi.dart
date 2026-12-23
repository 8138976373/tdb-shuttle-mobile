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

  @override
  String get tripsIntro =>
      'Pick your pilgrim shuttle route and travel date — live seat availability, instant booking, nothing hidden.';

  @override
  String departureSection(String date) {
    return 'Departures · $date';
  }

  @override
  String tripCount(int loaded, int total) {
    return '$loaded of $total trip(s)';
  }

  @override
  String get loadingTrips => 'Loading shuttle departures...';

  @override
  String get tripsLoadFailed => 'Could not load trips';

  @override
  String get noTrips => 'No shuttles scheduled';

  @override
  String noTripsForDate(String date) {
    return 'No trips found for this route on $date.';
  }

  @override
  String get pickAnotherDate => 'Pick Another Date';

  @override
  String get loadMoreTrips => 'Load more departures';

  @override
  String get retryTripsPage => 'Retry loading more trips';

  @override
  String get previousSelection => 'Previous selection';

  @override
  String get myBookings => 'My Bookings';

  @override
  String get toggleTheme => 'Toggle theme';

  @override
  String selectRouteLabel(String route) {
    return 'Select route $route';
  }

  @override
  String selectTravelDate(String date) {
    return 'Select travel date. Current date: $date';
  }

  @override
  String get fixedSchedule => 'Fixed-schedule pilgrim shuttles · TDB';

  @override
  String get bookingTitle => 'Book Shuttle Seats';

  @override
  String get pilgrimName => 'Pilgrim Name';

  @override
  String get fullNameHint => 'Enter full name';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get mobileNumberHint => '10-digit mobile number';

  @override
  String seatCount(int count) {
    return 'Number of Seats (Max $count)';
  }

  @override
  String seatCountHint(int count) {
    return '1 - $count';
  }

  @override
  String get enterSeatCount => 'Enter number of seats';

  @override
  String get minSeatsError => 'Enter at least 1 seat';

  @override
  String maxSeatsError(int count) {
    return 'Cannot exceed $count remaining seats';
  }

  @override
  String get tripNoLongerBookable =>
      'This trip is no longer available for booking.';

  @override
  String get reserveSeats => 'Reserving Seats...';

  @override
  String get confirmBooking => 'Confirm Booking';

  @override
  String get discardBookingAttempt => 'Discard booking attempt';

  @override
  String bookingSuccess(String name, int count) {
    return 'Booking confirmed for $name. $count seat(s) reserved.';
  }

  @override
  String get bookingFailedAnnouncement =>
      'Booking failed. Review the error shown in the booking form.';

  @override
  String get bookingsHeadline => 'Your pilgrim bookings.';

  @override
  String get bookingsSubtitle =>
      'Your shuttle details and booking status, all in one place.';

  @override
  String get couldNotLoadBookings => 'Could not load bookings';

  @override
  String get noBookingsTitle => 'No bookings yet';

  @override
  String get noBookingsSubtitle =>
      'Book a shuttle from the trips screen and your details will appear here.';

  @override
  String departureLabel(String date, String time) {
    return 'Departure: $date · $time';
  }

  @override
  String seatsAndBookingId(int count, String id) {
    return 'Seats: $count · Booking $id';
  }

  @override
  String get confirmedStatus => 'Confirmed';

  @override
  String get cancelledStatus => 'Cancelled';

  @override
  String get cancelBooking => 'Cancel booking';

  @override
  String get cancelBookingConfirmation =>
      'Are you sure you want to cancel this booking?';

  @override
  String get keepBooking => 'Keep booking';

  @override
  String get departedCancellationReason =>
      'This trip has departed. Its booking can no longer be cancelled.';

  @override
  String get dateUnavailable => 'Date unavailable';

  @override
  String get timeUnavailable => 'Time unavailable';

  @override
  String get backToTrips => 'Back to trips';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageMalayalam => 'മലയാളം';

  @override
  String get routeNilakkalPamba => 'Nilakkal → Pamba';

  @override
  String get routePambaNilakkal => 'Pamba → Nilakkal';

  @override
  String get routeChengannurPamba => 'Chengannur → Pamba';

  @override
  String get routeBaseShuttle => 'Base Shuttle';

  @override
  String get routeReturnShuttle => 'Return Shuttle';

  @override
  String get routeRailExpress => 'Rail Express';

  @override
  String remainingSeats(int count) {
    return '$count seats remaining';
  }

  @override
  String departedSeats(int count) {
    return 'Departed · $count seats';
  }

  @override
  String get fullSeats => 'Full · 0 seats';

  @override
  String get tripFull => 'Trip Full';

  @override
  String get departedStatus => 'Departed';

  @override
  String get bookSeats => 'Book Seats';

  @override
  String get shuttleDeparture => 'Shuttle Departure';

  @override
  String seatsLeft(int count) {
    return '$count left';
  }

  @override
  String get homeHeadlineStart => 'Sacred pilgrim';

  @override
  String get homeHeadlineMiddle => 'shuttles';

  @override
  String get homeHeadlineEnd => ', together.';

  @override
  String get tripOriginNilakkal => 'Nilakkal Base';

  @override
  String get tripOriginPamba => 'Pamba Triveni';

  @override
  String get tripDestinationPamba => 'Pamba Triveni';

  @override
  String get tripDestinationNilakkal => 'Nilakkal Base';

  @override
  String get tripOriginChengannur => 'Chengannur Station';

  @override
  String get tripNameRequired => 'Enter pilgrim name (min 2 characters)';

  @override
  String get phoneRequired => 'Phone number is required';

  @override
  String get phoneInvalid => 'Enter a valid 10-digit mobile number';

  @override
  String get decreaseSeats => 'Decrease number of seats';

  @override
  String get increaseSeats => 'Increase number of seats';

  @override
  String get bookingSubmitError =>
      'We could not confirm this booking. Please review the form or try again.';

  @override
  String get cancellationFailed =>
      'Could not cancel. Your booking is still confirmed. Please try again.';

  @override
  String get cancellationSucceeded => 'Booking cancelled.';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get previousYear => 'Previous year';

  @override
  String get nextYear => 'Next year';

  @override
  String get chooseMonthYear => 'Choose month and year';
}
