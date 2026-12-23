abstract final class AppConstants {
  static const String appName = 'TDB Shuttle';
  static const int defaultPageSize = 20;
  static const Duration searchDebounce = Duration(milliseconds: 350);
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
