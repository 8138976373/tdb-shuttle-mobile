import 'package:equatable/equatable.dart';
import 'package:tdb_shuttle_mobile/core/errors/result.dart';
import 'package:tdb_shuttle_mobile/core/network/api_response.dart';
import 'package:tdb_shuttle_mobile/core/usecases/usecase.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/trip.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/repositories/trip_repository.dart';

class GetTripsParams extends Equatable {
  const GetTripsParams({
    required this.routeId,
    required this.date,
    this.page = 1,
    this.perPage = 5,
  });

  final String routeId;
  final DateTime date;
  final int page;
  final int perPage;

  @override
  List<Object?> get props => <Object?>[routeId, date, page, perPage];
}

class GetTripsUseCase
    implements UseCase<PaginatedResponse<Trip>, GetTripsParams> {
  const GetTripsUseCase(this._repository);

  final TripRepository _repository;

  @override
  Future<Result<PaginatedResponse<Trip>>> call(GetTripsParams params) {
    return _repository.getTrips(
      routeId: params.routeId,
      date: params.date,
      page: params.page,
      perPage: params.perPage,
    );
  }
}
