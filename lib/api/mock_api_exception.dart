enum MockFailureKind {
  offline,
  timeout,
  connectionReset,
  serviceUnavailable,
  serverError,
  badRequest,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  validation,
}

class MockApiException implements Exception {
  const MockApiException({
    required this.message,
    required this.statusCode,
    required this.kind,
    this.fieldErrors = const <String, List<String>>{},
    this.latencyMs = 0,
  });

  factory MockApiException.offline({int latencyMs = 0}) {
    return MockApiException(
      message: 'No internet connection. Please check your network.',
      statusCode: 0,
      kind: MockFailureKind.offline,
      latencyMs: latencyMs,
    );
  }

  factory MockApiException.timeout({int latencyMs = 0}) {
    return MockApiException(
      message: 'Request timed out over unstable network. Please retry.',
      statusCode: 408,
      kind: MockFailureKind.timeout,
      latencyMs: latencyMs,
    );
  }

  factory MockApiException.connectionReset({int latencyMs = 0}) {
    return MockApiException(
      message: 'Network connection dropped unexpectedly. Please try again.',
      statusCode: 0,
      kind: MockFailureKind.connectionReset,
      latencyMs: latencyMs,
    );
  }

  factory MockApiException.serviceUnavailable({int latencyMs = 0}) {
    return MockApiException(
      message: 'Service temporarily unavailable (503). Please retry shortly.',
      statusCode: 503,
      kind: MockFailureKind.serviceUnavailable,
      latencyMs: latencyMs,
    );
  }

  factory MockApiException.serverError({
    String message = 'Internal server error occurred. Please try again.',
    int latencyMs = 0,
  }) {
    return MockApiException(
      message: message,
      statusCode: 500,
      kind: MockFailureKind.serverError,
      latencyMs: latencyMs,
    );
  }

  factory MockApiException.unauthorized({
    String message = 'Unauthorized or expired session.',
    int latencyMs = 0,
  }) {
    return MockApiException(
      message: message,
      statusCode: 401,
      kind: MockFailureKind.unauthorized,
      latencyMs: latencyMs,
    );
  }

  factory MockApiException.forbidden({
    String message = 'You do not have permission to perform this action.',
    int latencyMs = 0,
  }) {
    return MockApiException(
      message: message,
      statusCode: 403,
      kind: MockFailureKind.forbidden,
      latencyMs: latencyMs,
    );
  }

  factory MockApiException.notFound({
    String message = 'Requested resource was not found.',
    int latencyMs = 0,
  }) {
    return MockApiException(
      message: message,
      statusCode: 404,
      kind: MockFailureKind.notFound,
      latencyMs: latencyMs,
    );
  }

  factory MockApiException.conflict({
    String message = 'Resource conflict detected.',
    int latencyMs = 0,
  }) {
    return MockApiException(
      message: message,
      statusCode: 409,
      kind: MockFailureKind.conflict,
      latencyMs: latencyMs,
    );
  }

  factory MockApiException.validation({
    required Map<String, List<String>> fieldErrors,
    String message = 'The given data was invalid.',
    int latencyMs = 0,
  }) {
    return MockApiException(
      message: message,
      statusCode: 422,
      kind: MockFailureKind.validation,
      fieldErrors: fieldErrors,
      latencyMs: latencyMs,
    );
  }

  final String message;
  final int statusCode;
  final MockFailureKind kind;
  final Map<String, List<String>> fieldErrors;
  final int latencyMs;

  bool get isNetworkError =>
      kind == MockFailureKind.offline ||
      kind == MockFailureKind.timeout ||
      kind == MockFailureKind.connectionReset;

  @override
  String toString() =>
      'MockApiException(statusCode: $statusCode, kind: ${kind.name}, message: $message)';
}
