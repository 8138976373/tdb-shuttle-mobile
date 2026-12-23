import 'package:dio/dio.dart';
import 'package:tdb_shuttle_mobile/api/mock_api_exception.dart';

class ApiException implements Exception {
  const ApiException(
    this.message, {
    required this.statusCode,
    this.fieldErrors = const <String, List<String>>{},
  });

  final String message;
  final int statusCode;
  final Map<String, List<String>> fieldErrors;

  @override
  String toString() => message;
}

/// PaperBala-style error message sanitizer preventing raw HTML or stack traces
/// from leaking into user-facing UI banners.
String sanitizeApiErrorMessage(String rawMsg) {
  final lower = rawMsg.toLowerCase();
  if (lower.contains('<html') ||
      lower.contains('<!doctype') ||
      lower.contains('<head') ||
      lower.contains('<body') ||
      lower.contains('503 service') ||
      lower.contains('502 bad gateway') ||
      lower.contains('504 gateway timeout') ||
      lower.contains('database connection error')) {
    return 'Server is currently undergoing maintenance. Please try again shortly.';
  }

  final cleaned = rawMsg
      .replaceAll(RegExp(r'DioException\s*\[.*?\]:\s*', caseSensitive: false), '')
      .replaceAll(RegExp(r'MockApiException\(.*?\):\s*', caseSensitive: false), '')
      .replaceAll(RegExp(r'ApiException:\s*', caseSensitive: false), '')
      .replaceAll(RegExp(r'Exception:\s*', caseSensitive: false), '')
      .trim();

  if (cleaned.toLowerCase().contains('connection refused') ||
      cleaned.toLowerCase().contains('connection reset') ||
      cleaned.toLowerCase().contains('connection closed')) {
    return 'Network connection interrupted. Please try again.';
  }

  return cleaned.isNotEmpty ? cleaned : 'Something went wrong.';
}

String extractReadableErrorMessage(Object error) {
  if (error is MockApiException) {
    return sanitizeApiErrorMessage(error.message);
  }
  if (error is ApiException) {
    return sanitizeApiErrorMessage(error.message);
  }
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final firstVal = errors.values.first;
        if (firstVal is List && firstVal.isNotEmpty) {
          return sanitizeApiErrorMessage(firstVal.first.toString());
        }
        return sanitizeApiErrorMessage(firstVal.toString());
      }
      final msg = data['message'] ?? data['error'];
      if (msg != null && msg.toString().isNotEmpty) {
        return sanitizeApiErrorMessage(msg.toString());
      }
    }
    return sanitizeApiErrorMessage(error.message ?? 'Network request failed.');
  }
  return sanitizeApiErrorMessage(error.toString());
}
