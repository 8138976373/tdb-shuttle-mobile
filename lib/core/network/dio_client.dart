import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:tdb_shuttle_mobile/core/constants/app_constants.dart';
import 'package:tdb_shuttle_mobile/core/constants/endpoints.dart';
import 'package:tdb_shuttle_mobile/core/network/dio_interceptor.dart';
import 'package:tdb_shuttle_mobile/core/storage/secure_local_storage.dart';

class DioClient {
  DioClient({
    required SecureLocalStorage secureStorage,
    String baseUrl = Endpoints.baseUrl,
    VoidCallback? onUnauthorized,
    Dio? dio,
  }) : dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: baseUrl,
               connectTimeout: AppConstants.connectTimeout,
               receiveTimeout: AppConstants.receiveTimeout,
               headers: const <String, String>{
                 'Accept': 'application/json',
                 'Content-Type': 'application/json',
               },
             ),
           ) {
    this.dio.interceptors.add(
      AppDioInterceptor(
        secureStorage: secureStorage,
        onUnauthorized: onUnauthorized,
      ),
    );
  }

  final Dio dio;
}
