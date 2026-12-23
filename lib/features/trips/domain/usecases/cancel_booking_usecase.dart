import 'package:tdb_shuttle_mobile/core/errors/result.dart';
import 'package:tdb_shuttle_mobile/core/usecases/usecase.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/booking.dart' show BookingCancellation;
import 'package:tdb_shuttle_mobile/features/trips/domain/repositories/trip_repository.dart';

class CancelBookingUseCase implements UseCase<BookingCancellation, String> {
  const CancelBookingUseCase(this._repository);
  final TripRepository _repository;
  @override
  Future<Result<BookingCancellation>> call(String bookingId) => _repository.cancelBooking(bookingId);
}
