import 'package:equatable/equatable.dart';

/// Base Clean Architecture failure returned across Data -> Domain -> BLoC layers.
sealed class Failure extends Equatable {
  const Failure({
    required this.message,
    this.statusCode,
    this.fieldErrors = const <String, List<String>>{},
  });

  final String message;
  final int? statusCode;
  final Map<String, List<String>> fieldErrors;

  /// Returns the first validation error for [field], or `null` if none exists.
  String? firstFieldError(String field) {
    final errors = fieldErrors[field];
    if (errors == null || errors.isEmpty) {
      return null;
    }
    return errors.first;
  }

  bool get isNetworkFailure => this is NetworkFailure;

  @override
  List<Object?> get props => <Object?>[message, statusCode, fieldErrors];
}

final class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'Network connection failed. Please check your internet.',
    super.statusCode,
  });
}

final class ServerFailure extends Failure {
  const ServerFailure({
    super.message = 'Server error occurred. Please try again.',
    super.statusCode = 500,
  });
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({
    super.message = 'Session expired or unauthorized request.',
    super.statusCode = 401,
  });
}

final class ForbiddenFailure extends Failure {
  const ForbiddenFailure({
    super.message = 'You do not have permission to perform this action.',
    super.statusCode = 403,
  });
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure({
    super.message = 'Requested resource was not found.',
    super.statusCode = 404,
  });
}

final class ConflictFailure extends Failure {
  const ConflictFailure({
    super.message = 'A conflicting record already exists.',
    super.statusCode = 409,
  });
}

final class ValidationFailure extends Failure {
  const ValidationFailure({
    required super.fieldErrors,
    super.message = 'Please check the highlighted fields.',
    super.statusCode = 422,
  });
}

final class CacheFailure extends Failure {
  const CacheFailure({
    super.message = 'Local storage error occurred.',
  });
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure({
    super.message = 'An unexpected error occurred.',
    super.statusCode,
  });
}
