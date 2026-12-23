class ApiResponse<T> {
  const ApiResponse({
    required this.success,
    required this.data,
    this.message = '',
    this.statusCode = 200,
    this.meta = const <String, dynamic>{},
  });

  final bool success;
  final T data;
  final String message;
  final int statusCode;
  final Map<String, dynamic> meta;
}

class PaginatedResponse<T> {
  const PaginatedResponse({
    required this.items,
    required this.total,
    required this.page,
    required this.perPage,
  });

  final List<T> items;
  final int total;
  final int page;
  final int perPage;

  bool get hasNextPage => page * perPage < total;
}
