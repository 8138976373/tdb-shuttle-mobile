import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:tdb_shuttle_mobile/core/services/logger_service.dart';
import 'package:tdb_shuttle_mobile/core/storage/secure_local_storage.dart';

class AppDioInterceptor extends Interceptor {
  AppDioInterceptor({
    required SecureLocalStorage secureStorage,
    this.onUnauthorized,
  }) : _secureStorage = secureStorage;

  final SecureLocalStorage _secureStorage;
  final VoidCallback? onUnauthorized;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _secureStorage.readAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    LoggerService.info(
      'HTTP ${options.method} -> ${options.uri}',
      tag: 'Dio',
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    LoggerService.info(
      'HTTP ${response.statusCode} <- ${response.requestOptions.uri}',
      tag: 'Dio',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final path = err.requestOptions.uri.path;
    final isPublicAuth = path.endsWith('/auth/login');
    if (err.response?.statusCode == 401 && !isPublicAuth) {
      onUnauthorized?.call();
    }
    LoggerService.error(
      'HTTP ERROR [${err.response?.statusCode}] ${err.requestOptions.uri}',
      error: err,
      tag: 'Dio',
    );
    handler.next(err);
  }
}
