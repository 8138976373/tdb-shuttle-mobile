import 'package:equatable/equatable.dart';
import 'package:tdb_shuttle_mobile/core/errors/result.dart';

/// Clean Architecture base contract for every single-responsibility UseCase.
abstract interface class UseCase<TResult, Params> {
  Future<Result<TResult>> call(Params params);
}

/// Parameter placeholder for use cases that require no input arguments.
final class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => const <Object?>[];
}
