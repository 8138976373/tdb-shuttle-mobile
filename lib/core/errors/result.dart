import 'package:tdb_shuttle_mobile/core/errors/failures.dart';

/// Functional result type representing either a [Success] value or an [Err] [Failure].
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Err<T>;

  T? get dataOrNull => switch (this) {
    Success<T>(data: final data) => data,
    Err<T>() => null,
  };

  Failure? get failureOrNull => switch (this) {
    Success<T>() => null,
    Err<T>(failure: final failure) => failure,
  };

  R when<R>({
    required R Function(T data) onSuccess,
    required R Function(Failure failure) onFailure,
  }) {
    return switch (this) {
      Success<T>(data: final data) => onSuccess(data),
      Err<T>(failure: final failure) => onFailure(failure),
    };
  }

  Result<R> map<R>(R Function(T data) mapper) {
    return switch (this) {
      Success<T>(data: final data) => Success<R>(mapper(data)),
      Err<T>(failure: final failure) => Err<R>(failure),
    };
  }
}

final class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}
