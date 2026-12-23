import 'package:dio/dio.dart';
import 'package:tdb_shuttle_mobile/api/mock_api_exception.dart';
import 'package:tdb_shuttle_mobile/core/errors/api_exceptions.dart';
import 'package:tdb_shuttle_mobile/core/errors/failures.dart';
import 'package:tdb_shuttle_mobile/core/errors/result.dart';

/// Base Clean Architecture repository providing unified exception-to-[Failure]
/// mapping for both `MockApi` (`lib/api`) and real [Dio] HTTP datasources.
abstract class BaseRepository {
  const BaseRepository();

  Future<Result<T>> guard<T>(Future<T> Function() action) async {
    try {
      final data = await action();
      return Success<T>(data);
    } on MockApiException catch (e) {
      return Err<T>(_mapMockException(e));
    } on ApiException catch (e) {
      return Err<T>(_mapApiException(e));
    } on DioException catch (e) {
      return Err<T>(_mapDioException(e));
    } on Object catch (e) {
      return Err<T>(
        UnexpectedFailure(message: extractReadableErrorMessage(e)),
      );
    }
  }

  Failure _mapMockException(MockApiException e) {
    final msg = sanitizeApiErrorMessage(e.message);
    return switch (e.kind) {
      MockFailureKind.offline ||
      MockFailureKind.timeout ||
      MockFailureKind.connectionReset => NetworkFailure(
        message: msg,
        statusCode: e.statusCode,
      ),
      MockFailureKind.unauthorized => UnauthorizedFailure(
        message: msg,
        statusCode: e.statusCode,
      ),
      MockFailureKind.forbidden => ForbiddenFailure(
        message: msg,
        statusCode: e.statusCode,
      ),
      MockFailureKind.notFound => NotFoundFailure(
        message: msg,
        statusCode: e.statusCode,
      ),
      MockFailureKind.conflict => ConflictFailure(
        message: msg,
        statusCode: e.statusCode,
      ),
      MockFailureKind.validation => ValidationFailure(
        message: msg,
        fieldErrors: e.fieldErrors,
        statusCode: e.statusCode,
      ),
      MockFailureKind.badRequest ||
      MockFailureKind.serviceUnavailable ||
      MockFailureKind.serverError => ServerFailure(
        message: msg,
        statusCode: e.statusCode,
      ),
    };
  }

  Failure _mapApiException(ApiException e) {
    final msg = sanitizeApiErrorMessage(e.message);
    return switch (e.statusCode) {
      401 => UnauthorizedFailure(message: msg),
      403 => ForbiddenFailure(message: msg),
      404 => NotFoundFailure(message: msg),
      409 => ConflictFailure(message: msg),
      422 => ValidationFailure(
        message: msg,
        fieldErrors: e.fieldErrors,
      ),
      _ => ServerFailure(message: msg, statusCode: e.statusCode),
    };
  }

  Failure _mapDioException(DioException e) {
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return const NetworkFailure();
    }

    final statusCode = e.response?.statusCode;
    final payload = e.response?.data;
    final message = extractReadableErrorMessage(e);

    if (statusCode == 422 && payload is Map<String, dynamic>) {
      final rawErrors = payload['errors'];
      final fieldErrors = <String, List<String>>{};
      if (rawErrors is Map) {
        for (final entry in rawErrors.entries) {
          final value = entry.value;
          if (value is List) {
            fieldErrors[entry.key.toString()] = value
                .map((v) => v.toString())
                .toList();
          } else if (value != null) {
            fieldErrors[entry.key.toString()] = <String>[value.toString()];
          }
        }
      }
      return ValidationFailure(message: message, fieldErrors: fieldErrors);
    }

    return switch (statusCode) {
      401 => UnauthorizedFailure(message: message),
      403 => ForbiddenFailure(message: message),
      404 => NotFoundFailure(message: message),
      409 => ConflictFailure(message: message),
      _ => ServerFailure(message: message, statusCode: statusCode),
    };
  }
}
