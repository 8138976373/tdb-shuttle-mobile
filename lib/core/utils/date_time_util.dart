import 'package:intl/intl.dart';

abstract final class DateTimeUtil {
  static String formatShort(DateTime date, {String? locale}) {
    return DateFormat('dd MMM yyyy', locale).format(date);
  }

  static String formatCompact(DateTime date, {String? locale}) {
    return DateFormat('dd/MM/yyyy', locale).format(date);
  }

  static String formatTime12h(DateTime date, {String? locale}) {
    return DateFormat('hh:mm a', locale).format(_asIstWallTime(date));
  }

  static String formatDateTime(DateTime date, {String? locale}) {
    return DateFormat(
      'dd MMM yyyy, hh:mm a',
      locale,
    ).format(_asIstWallTime(date));
  }

  static DateTime _asIstWallTime(DateTime value) =>
      value.toUtc().add(const Duration(hours: 5, minutes: 30));

  static DateTime dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
