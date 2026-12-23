import 'package:equatable/equatable.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/trip.dart';

class Booking extends Equatable {
  const Booking({
    required this.id,
    required this.tripId,
    required this.pilgrimName,
    required this.phone,
    required this.seats,
  });

  final String id;
  final String tripId;
  final String pilgrimName;
  final String phone;
  final int seats;

  @override
  List<Object?> get props => <Object?>[id, tripId, pilgrimName, phone, seats];
}

class BookingConfirmation extends Equatable {
  const BookingConfirmation({
    required this.booking,
    required this.updatedTrip,
  });

  final Booking booking;
  final Trip updatedTrip;

  @override
  List<Object?> get props => <Object?>[booking, updatedTrip];
}
