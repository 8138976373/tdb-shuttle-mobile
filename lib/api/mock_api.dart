import 'dart:async';
import 'dart:math';

import 'package:tdb_shuttle_mobile/api/in_memory_store.dart';
import 'package:tdb_shuttle_mobile/api/mock_api_exception.dart';
import 'package:tdb_shuttle_mobile/api/mock_api_response.dart';
import 'package:tdb_shuttle_mobile/api/mock_network_config.dart';
import 'package:tdb_shuttle_mobile/api/mock_network_simulator.dart';

enum MockHttpMethod { get, post, put, patch, delete }

/// Context passed to custom route handlers registered on [MockApi].
class MockRequestContext {
  const MockRequestContext({
    required this.method,
    required this.path,
    required this.pathParams,
    required this.queryParameters,
    required this.headers,
    required this.store,
    required this.latencyMs,
    this.body,
  });

  final MockHttpMethod method;
  final String path;
  final Map<String, String> pathParams;
  final Map<String, dynamic> queryParameters;
  final Map<String, String> headers;
  final Map<String, dynamic>? body;
  final InMemoryStore store;
  final int latencyMs;
}

typedef MockRouteHandler =
    FutureOr<dynamic> Function(MockRequestContext context);

class _RegisteredRoute {
  const _RegisteredRoute({
    required this.method,
    required this.segments,
    required this.handler,
  });

  final MockHttpMethod method;
  final List<String> segments;
  final MockRouteHandler handler;

  Map<String, String>? match(MockHttpMethod incomingMethod, List<String> path) {
    if (method != incomingMethod || segments.length != path.length) {
      return null;
    }
    final params = <String, String>{};
    for (var i = 0; i < segments.length; i++) {
      final patternPart = segments[i];
      final actualPart = path[i];
      if (patternPart.startsWith(':')) {
        params[patternPart.substring(1)] = actualPart;
      } else if (patternPart != actualPart) {
        return null;
      }
    }
    return params;
  }
}

/// In-memory Mock API that behaves like a real and unreliable network.
///
/// - Keeps all collections, tokens, and idempotency keys in [InMemoryStore].
/// - Every public call returns a [Future] and takes a random `200–1500 ms`
///   delay (configurable via [MockNetworkConfig]).
/// - Randomly fails with realistic transient network/server errors according
///   to [MockNetworkConfig.failureRate] (default 15%).
/// - Supports custom route handlers via [registerRoute] as well as built-in
///   RESTful CRUD over any in-memory collection (`/collection` and `/collection/:id`).
class MockApi {
  MockApi({
    InMemoryStore? store,
    MockNetworkConfig config = const MockNetworkConfig(),
    Random? random,
    Future<String?> Function()? authTokenReader,
  }) : store = store ?? InMemoryStore(),
       _simulator = MockNetworkSimulator(config: config, random: random),
       _authTokenReader = authTokenReader {
    _registerBuiltInRoutes();
  }

  final InMemoryStore store;
  final MockNetworkSimulator _simulator;
  final Future<String?> Function()? _authTokenReader;
  final List<_RegisteredRoute> _routes = <_RegisteredRoute>[];
  final Map<
    String,
    Future<({dynamic payload, int statusCode, Map<String, dynamic> meta})>
  > _idempotentInFlight = {};

  int _totalRequests = 0;
  int _failedRequests = 0;
  MockApiException Function(int latencyMs)? nextForcedResponseFailure;

  MockNetworkConfig get config => _simulator.config;
  set config(MockNetworkConfig newConfig) {
    _simulator.config = newConfig;
  }

  MockApiException Function(int latencyMs)? get nextForcedFailure =>
      _simulator.nextForcedFailure;
  set nextForcedFailure(MockApiException Function(int latencyMs)? builder) {
    _simulator.nextForcedFailure = builder;
  }

  int get totalRequests => _totalRequests;
  int get failedRequests => _failedRequests;

  /// Toggles simulated offline mode at runtime.
  void setOffline({required bool isOffline}) {
    _simulator.config = config.copyWith(isOffline: isOffline);
  }

  /// Resets in-memory data and re-registers built-in routes.
  void reset() {
    store.reset();
    _totalRequests = 0;
    _failedRequests = 0;
    nextForcedResponseFailure = null;
    _idempotentInFlight.clear();
  }

  /// Registers a custom route handler, e.g. `registerRoute(MockHttpMethod.post, '/trips/:id/book', ...)`.
  void registerRoute(
    MockHttpMethod method,
    String pathPattern,
    MockRouteHandler handler,
  ) {
    final segments = _splitPath(pathPattern);
    _routes
      ..removeWhere(
        (r) =>
            r.method == method &&
            r.segments.length == segments.length &&
            r.segments.join('/') == segments.join('/'),
      )
      ..add(
        _RegisteredRoute(
          method: method,
          segments: segments,
          handler: handler,
        ),
      );
  }

  /// Health check endpoint demonstrating latency & network reliability.
  Future<MockApiResponse<Map<String, dynamic>>> ping() {
    return get<Map<String, dynamic>>(
      '/health',
      parser: (raw) => Map<String, dynamic>.from(raw as Map),
    );
  }

  Future<MockApiResponse<T>> get<T>(
    String path, {
    required T Function(dynamic data) parser,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
    bool requireAuth = false,
  }) {
    return _dispatch<T>(
      method: MockHttpMethod.get,
      path: path,
      parser: parser,
      queryParameters: queryParameters,
      headers: headers,
      requireAuth: requireAuth,
    );
  }

  Future<MockApiResponse<T>> post<T>(
    String path, {
    required T Function(dynamic data) parser,
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    bool requireAuth = false,
  }) {
    return _dispatch<T>(
      method: MockHttpMethod.post,
      path: path,
      parser: parser,
      body: body,
      headers: headers,
      requireAuth: requireAuth,
    );
  }

  Future<MockApiResponse<T>> put<T>(
    String path, {
    required T Function(dynamic data) parser,
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    bool requireAuth = false,
  }) {
    return _dispatch<T>(
      method: MockHttpMethod.put,
      path: path,
      parser: parser,
      body: body,
      headers: headers,
      requireAuth: requireAuth,
    );
  }

  Future<MockApiResponse<T>> patch<T>(
    String path, {
    required T Function(dynamic data) parser,
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    bool requireAuth = false,
  }) {
    return _dispatch<T>(
      method: MockHttpMethod.patch,
      path: path,
      parser: parser,
      body: body,
      headers: headers,
      requireAuth: requireAuth,
    );
  }

  Future<MockApiResponse<T>> delete<T>(
    String path, {
    required T Function(dynamic data) parser,
    Map<String, String>? headers,
    bool requireAuth = false,
  }) {
    return _dispatch<T>(
      method: MockHttpMethod.delete,
      path: path,
      parser: parser,
      headers: headers,
      requireAuth: requireAuth,
    );
  }

  Future<MockApiResponse<T>> _dispatch<T>({
    required MockHttpMethod method,
    required String path,
    required T Function(dynamic data) parser,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    bool requireAuth = false,
  }) async {
    _totalRequests++;
    final effectiveHeaders = <String, String>{...?headers};
    final effectiveQuery = <String, dynamic>{...?queryParameters};

    late final int latencyMs;
    try {
      latencyMs = await _simulator.simulateLatencyAndReliability();
    } on MockApiException {
      _failedRequests++;
      rethrow;
    }

    try {
      if (requireAuth) {
        final authHeader =
            effectiveHeaders['Authorization'] ??
            effectiveHeaders['authorization'];
        final headerToken = authHeader?.replaceFirst(
          RegExp(r'^Bearer\s+', caseSensitive: false),
          '',
        );
        final storedToken = headerToken ?? await _authTokenReader?.call();
        if (!store.isTokenValid(storedToken)) {
          throw MockApiException.unauthorized(latencyMs: latencyMs);
        }
      }

      final idempotencyKey =
          effectiveHeaders['Idempotency-Key'] ??
          effectiveHeaders['idempotency-key'];
      if (idempotencyKey != null &&
          idempotencyKey.trim().isNotEmpty &&
          (method == MockHttpMethod.post ||
              method == MockHttpMethod.put ||
              method == MockHttpMethod.patch)) {
        final compositeKey = '${method.name}:$path:${idempotencyKey.trim()}';
        if (store.hasIdempotencyKey(compositeKey)) {
          final cached = store.readIdempotentResponse(compositeKey);
          return MockApiResponse<T>(
            data: parser(cached),
            statusCode: method == MockHttpMethod.post ? 201 : 200,
            latencyMs: latencyMs,
            meta: const <String, dynamic>{'idempotentReplay': true},
          );
        }

        final existingExecution = _idempotentInFlight[compositeKey];
        if (existingExecution != null) {
          final executed = await existingExecution;
          return MockApiResponse<T>(
            data: parser(executed.payload),
            statusCode: executed.statusCode,
            latencyMs: latencyMs,
            meta: const <String, dynamic>{'idempotentReplay': true},
          );
        }

        final completion = Completer<
          ({dynamic payload, int statusCode, Map<String, dynamic> meta})
        >();
        final execution = completion.future;
        _idempotentInFlight[compositeKey] = execution;
        unawaited(
          Future<void>(() async {
            try {
              final executed = await _executeRoute(
                method: method,
                path: path,
                queryParameters: effectiveQuery,
                body: body,
                headers: effectiveHeaders,
                latencyMs: latencyMs,
              );
              store.writeIdempotentResponse(compositeKey, executed.payload);
              completion.complete(executed);
            } catch (error, stackTrace) {
              completion.completeError(error, stackTrace);
            }
          }),
        );
        late final ({dynamic payload, int statusCode, Map<String, dynamic> meta})
        executed;
        try {
          executed = await execution;
        } finally {
          if (identical(_idempotentInFlight[compositeKey], execution)) {
            unawaited(
              _idempotentInFlight.remove(compositeKey)?.then<void>((_) {}),
            );
          }
        }
        final responseFailure = nextForcedResponseFailure;
        if (responseFailure != null) {
          nextForcedResponseFailure = null;
          throw responseFailure(latencyMs);
        }
        return MockApiResponse<T>(
          data: parser(executed.payload),
          statusCode: executed.statusCode,
          latencyMs: latencyMs,
          meta: executed.meta,
        );
      }

      final executed = await _executeRoute(
        method: method,
        path: path,
        queryParameters: effectiveQuery,
        body: body,
        headers: effectiveHeaders,
        latencyMs: latencyMs,
      );

      return MockApiResponse<T>(
        data: parser(executed.payload),
        statusCode: executed.statusCode,
        latencyMs: latencyMs,
        meta: executed.meta,
      );
    } on MockApiException catch (e) {
      _failedRequests++;
      if (e.latencyMs == 0 && latencyMs > 0) {
        throw MockApiException(
          message: e.message,
          statusCode: e.statusCode,
          kind: e.kind,
          fieldErrors: e.fieldErrors,
          latencyMs: latencyMs,
        );
      }
      rethrow;
    }
  }

  Future<({dynamic payload, int statusCode, Map<String, dynamic> meta})>
  _executeRoute({
    required MockHttpMethod method,
    required String path,
    required Map<String, dynamic> queryParameters,
    required Map<String, dynamic>? body,
    required Map<String, String> headers,
    required int latencyMs,
  }) async {
    final segments = _splitPath(path);

    for (final route in _routes) {
      final params = route.match(method, segments);
      if (params != null) {
        final context = MockRequestContext(
          method: method,
          path: path,
          pathParams: params,
          queryParameters: queryParameters,
          headers: headers,
          body: body,
          store: store,
          latencyMs: latencyMs,
        );
        final result = await route.handler(context);
        return (
          payload: result,
          statusCode: method == MockHttpMethod.post ? 201 : 200,
          meta: const <String, dynamic>{},
        );
      }
    }

    return _handleRestCollectionFallback(
      method: method,
      segments: segments,
      queryParameters: queryParameters,
      body: body,
      latencyMs: latencyMs,
    );
  }

  ({dynamic payload, int statusCode, Map<String, dynamic> meta})
  _handleRestCollectionFallback({
    required MockHttpMethod method,
    required List<String> segments,
    required Map<String, dynamic> queryParameters,
    required Map<String, dynamic>? body,
    required int latencyMs,
  }) {
    if (segments.isEmpty || segments.length > 2) {
      throw MockApiException.notFound(
        message: 'Endpoint /${segments.join('/')} not found.',
        latencyMs: latencyMs,
      );
    }

    final collection = segments.first;
    final resourceId = segments.length == 2 ? segments[1] : null;

    switch (method) {
      case MockHttpMethod.get:
        if (resourceId != null) {
          final item = store.findById(collection, resourceId);
          if (item == null) {
            throw MockApiException.notFound(
              message: '$collection/$resourceId was not found.',
              latencyMs: latencyMs,
            );
          }
          return (
            payload: item,
            statusCode: 200,
            meta: const <String, dynamic>{},
          );
        }

        var items = store.list(collection);
        final searchQuery = queryParameters['q']?.toString().trim().toLowerCase();
        if (searchQuery != null && searchQuery.isNotEmpty) {
          items = items.where((doc) {
            return doc.values.any(
              (v) => v != null && v.toString().toLowerCase().contains(searchQuery),
            );
          }).toList();
        }

        for (final entry in queryParameters.entries) {
          if (const <String>{
            'q',
            'page',
            'perPage',
            'sortBy',
            'descending',
          }.contains(entry.key)) {
            continue;
          }
          if (entry.value != null && entry.value.toString().isNotEmpty) {
            items = items
                .where((doc) => doc[entry.key]?.toString() == entry.value.toString())
                .toList();
          }
        }

        final sortBy = queryParameters['sortBy']?.toString();
        final descending = queryParameters['descending'] == true ||
            queryParameters['descending']?.toString() == 'true';
        if (sortBy != null && sortBy.isNotEmpty) {
          items.sort((a, b) {
            final av = a[sortBy]?.toString() ?? '';
            final bv = b[sortBy]?.toString() ?? '';
            return descending ? bv.compareTo(av) : av.compareTo(bv);
          });
        }

        final total = items.length;
        final page = int.tryParse(queryParameters['page']?.toString() ?? '');
        final perPage = int.tryParse(
          queryParameters['perPage']?.toString() ?? '',
        );

        if (page != null && perPage != null && page > 0 && perPage > 0) {
          final start = (page - 1) * perPage;
          items = start >= total
              ? <Map<String, dynamic>>[]
              : items.skip(start).take(perPage).toList();
        }

        return (
          payload: items,
          statusCode: 200,
          meta: <String, dynamic>{
            'total': total,
            if (page != null) 'page': page,
            if (perPage != null) 'perPage': perPage,
          },
        );

      case MockHttpMethod.post:
        if (resourceId != null) {
          throw MockApiException(
            message: 'POST does not accept a resource ID in path.',
            statusCode: 400,
            kind: MockFailureKind.badRequest,
            latencyMs: latencyMs,
          );
        }
        if (body == null || body.isEmpty) {
          throw MockApiException.validation(
            message: 'Request body cannot be empty.',
            fieldErrors: const <String, List<String>>{
              'body': <String>['Payload is required.'],
            },
            latencyMs: latencyMs,
          );
        }
        final explicitId = body['id']?.toString().trim();
        if (explicitId != null &&
            explicitId.isNotEmpty &&
            store.findById(collection, explicitId) != null) {
          throw MockApiException.conflict(
            message: '$collection/$explicitId already exists.',
            latencyMs: latencyMs,
          );
        }
        final created = store.insert(collection, body);
        return (
          payload: created,
          statusCode: 201,
          meta: const <String, dynamic>{},
        );

      case MockHttpMethod.put:
      case MockHttpMethod.patch:
        if (resourceId == null) {
          throw MockApiException(
            message: 'Resource ID is required for ${method.name.toUpperCase()}.',
            statusCode: 400,
            kind: MockFailureKind.badRequest,
            latencyMs: latencyMs,
          );
        }
        final updated = store.update(
          collection,
          resourceId,
          body ?? const <String, dynamic>{},
          merge: method == MockHttpMethod.patch,
        );
        if (updated == null) {
          throw MockApiException.notFound(
            message: '$collection/$resourceId was not found.',
            latencyMs: latencyMs,
          );
        }
        return (
          payload: updated,
          statusCode: 200,
          meta: const <String, dynamic>{},
        );

      case MockHttpMethod.delete:
        if (resourceId == null) {
          throw MockApiException(
            message: 'Resource ID is required for DELETE.',
            statusCode: 400,
            kind: MockFailureKind.badRequest,
            latencyMs: latencyMs,
          );
        }
        final removed = store.delete(collection, resourceId);
        if (!removed) {
          throw MockApiException.notFound(
            message: '$collection/$resourceId was not found.',
            latencyMs: latencyMs,
          );
        }
        return (
          payload: <String, dynamic>{'id': resourceId, 'deleted': true},
          statusCode: 200,
          meta: const <String, dynamic>{},
        );
    }
  }

  void _registerBuiltInRoutes() {
    registerRoute(MockHttpMethod.get, '/health', (ctx) {
      return <String, dynamic>{
        'status': 'healthy',
        'latencyMs': ctx.latencyMs,
        'collections': ctx.store.collectionNames,
        'timestamp': DateTime.now().toUtc().toIso8601String(),
      };
    });
  }

  List<String> _splitPath(String rawPath) {
    final trimmed = rawPath.trim();
    final withoutApiPrefix = trimmed.replaceFirst(
      RegExp(r'^/?api(/v\d+)?/'),
      '/',
    );
    return withoutApiPrefix
        .split('/')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
  }
}
