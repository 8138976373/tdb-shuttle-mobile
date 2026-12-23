import 'package:equatable/equatable.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/trip.dart';

class Booking extends Equatable {
  const Booking({
    required this.id,
    required this.tripId,
    required this.pilgrimName,
    required this.phone,
    required this.seats,
    this.routeName = '',
    this.tripDate,
    this.departureTime,
    this.status = 'confirmed',
  });

  final String id;
  final String tripId;
  final String pilgrimName;
  final String phone;
  final int seats;
  final String routeName;
  final DateTime? tripDate;
  final DateTime? departureTime;
  final String status;

  bool get isCancelled => status == 'cancelled';
  Booking copyWith({String? status}) => Booking(
    id: id, tripId: tripId, pilgrimName: pilgrimName, phone: phone,
    seats: seats, routeName: routeName, tripDate: tripDate,
    departureTime: departureTime, status: status ?? this.status,
  );

  @override
  List<Object?> get props => <Object?>[id, tripId, pilgrimName, phone, seats, routeName, tripDate, departureTime, status];
}

class BookingCancellation extends Equatable {
  const BookingCancellation({required this.booking, required this.updatedTrip});
  final Booking booking;
  final Trip updatedTrip;
  @override
  List<Object?> get props => <Object?>[booking, updatedTrip];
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
