import 'package:intl/intl.dart';

abstract final class AppFormatters {
  static String formatInrFromPaise(int paise, {bool showDecimals = true}) {
    final rupees = paise / 100.0;
    final formatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: showDecimals ? 2 : 0,
    );
    return formatter.format(rupees);
  }

  static String formatCompactNumber(num value) {
    return NumberFormat.compact(locale: 'en_IN').format(value);
  }
}
