import 'package:tdb_shuttle_mobile/core/errors/result.dart';
import 'package:tdb_shuttle_mobile/core/usecases/usecase.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/repositories/trip_repository.dart';

class GetRoutesUseCase implements UseCase<List<ShuttleRoute>, NoParams> {
  const GetRoutesUseCase(this._repository);

  final TripRepository _repository;

  @override
  Future<Result<List<ShuttleRoute>>> call(NoParams params) =>
      _repository.getRoutes();
}
