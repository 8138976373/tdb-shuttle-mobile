import 'package:equatable/equatable.dart';
import 'package:tdb_shuttle_mobile/core/errors/result.dart';
import 'package:tdb_shuttle_mobile/core/usecases/usecase.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/repositories/trip_repository.dart';

class CreateBookingParams extends Equatable {
  const CreateBookingParams({
    required this.tripId,
    required this.pilgrimName,
    required this.phone,
    required this.seats,
    required this.idempotencyKey,
  });

  final String tripId;
  final String pilgrimName;
  final String phone;
  final int seats;
  final String idempotencyKey;

  @override
  List<Object?> get props => <Object?>[
    tripId,
    pilgrimName,
    phone,
    seats,
    idempotencyKey,
  ];
}

class CreateBookingUseCase
    implements UseCase<BookingConfirmation, CreateBookingParams> {
  const CreateBookingUseCase(this._repository);

  final TripRepository _repository;

  @override
  Future<Result<BookingConfirmation>> call(CreateBookingParams params) {
    return _repository.bookSeats(
      tripId: params.tripId,
      pilgrimName: params.pilgrimName,
      phone: params.phone,
      seats: params.seats,
      idempotencyKey: params.idempotencyKey,
    );
  }
}
