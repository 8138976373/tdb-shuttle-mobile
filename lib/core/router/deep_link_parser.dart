import 'package:equatable/equatable.dart';

/// Parsed route/date target from a `tdbshuttle://trips?routes=NLK-PMB&date=2026-12-27`
/// (or `/trips?routes=...&date=...`) deep link.
class TripDeepLinkTarget extends Equatable {
  const TripDeepLinkTarget({
    this.routeId,
    this.date,
  });

  final String? routeId;
  final DateTime? date;

  bool get hasSelection => routeId != null || date != null;

  @override
  List<Object?> get props => <Object?>[routeId, date];
}

abstract final class DeepLinkParser {
  static final RegExp _isoDatePattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  static const Map<String, String> _legacyAliases = <String, String>{
    'ROUTE_NILAKKAL_PAMBA': 'NLK-PMB',
    'ROUTE_PAMBA_NILAKKAL': 'PMB-NLK',
    'ROUTE_CHENGANNUR_PAMBA': 'CNG-PMB',
  };

  /// Parses custom-scheme (`tdbshuttle://trips?routes=NLK-PMB&date=2026-12-27`)
  /// and internal router URIs (`/trips?routes=NLK-PMB&date=2026-12-27`).
  static TripDeepLinkTarget? parse(Uri uri) {
    final isCustomScheme = uri.scheme.toLowerCase() == 'tdbshuttle';
    final normalizedPath = uri.path.toLowerCase();
    final isTripsHostOrPath =
        uri.host.toLowerCase() == 'trips' ||
        normalizedPath == '/trips' ||
        normalizedPath == 'trips' ||
        normalizedPath == '/' ||
        normalizedPath.isEmpty;

    if (isCustomScheme &&
        uri.host.isNotEmpty &&
        uri.host.toLowerCase() != 'trips') {
      return null;
    }
    if (!isTripsHostOrPath) {
      return null;
    }

    final rawRoute =
        uri.queryParameters['routes'] ?? uri.queryParameters['route'];
    final rawDate = uri.queryParameters['date'];

    final normalizedRoute = normalizeRouteCode(rawRoute);
    final parsedDate = parseIsoDate(rawDate);

    if (normalizedRoute == null && parsedDate == null) {
      return null;
    }
    return TripDeepLinkTarget(routeId: normalizedRoute, date: parsedDate);
  }

  static String? normalizeRouteCode(String? raw) {
    final trimmed = raw?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    final upper = trimmed.toUpperCase();
    return _legacyAliases[upper] ?? upper;
  }

  static DateTime? parseIsoDate(String? raw) {
    final trimmed = raw?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    final match = _isoDatePattern.firstMatch(trimmed);
    if (match == null) {
      return null;
    }
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    if (month < 1 || month > 12 || day < 1 || day > 31) {
      return null;
    }
    final candidate = DateTime(year, month, day);
    if (candidate.year != year ||
        candidate.month != month ||
        candidate.day != day) {
      return null;
    }
    return candidate;
  }
}
