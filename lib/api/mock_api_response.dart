class MockApiResponse<T> {
  const MockApiResponse({
    required this.data,
    this.statusCode = 200,
    this.success = true,
    this.message = 'OK',
    this.latencyMs = 0,
    this.meta = const <String, dynamic>{},
  });

  final bool success;
  final int statusCode;
  final T data;
  final String message;
  final int latencyMs;
  final Map<String, dynamic> meta;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'success': success,
      'statusCode': statusCode,
      'message': message,
      'latencyMs': latencyMs,
      'data': data,
      if (meta.isNotEmpty) 'meta': meta,
    };
  }
}
