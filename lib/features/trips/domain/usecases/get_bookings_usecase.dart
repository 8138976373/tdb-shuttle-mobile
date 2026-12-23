import 'package:tdb_shuttle_mobile/core/errors/result.dart';
import 'package:tdb_shuttle_mobile/core/usecases/usecase.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/repositories/trip_repository.dart';

class GetBookingsUseCase implements UseCase<List<Booking>, NoParams> {
  const GetBookingsUseCase(this._repository);
  final TripRepository _repository;
  @override
  Future<Result<List<Booking>>> call(NoParams params) => _repository.getBookings();
}
