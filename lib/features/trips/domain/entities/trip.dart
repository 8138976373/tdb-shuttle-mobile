import 'package:equatable/equatable.dart';

class Trip extends Equatable {
  const Trip({
    required this.id,
    required this.routeId,
    required this.coachCode,
    required this.departureTime,
    required this.totalSeats,
    required this.remainingSeats,
  });

  final String id;
  final String routeId;
  final String coachCode;
  final DateTime departureTime;
  final int totalSeats;
  final int remainingSeats;

  bool get isFull => remainingSeats <= 0;

  bool hasDeparted(DateTime now) => !departureTime.isAfter(now);

  bool canBook(DateTime now) => !isFull && !hasDeparted(now);

  @override
  List<Object?> get props => <Object?>[
    id,
    routeId,
    coachCode,
    departureTime,
    totalSeats,
    remainingSeats,
  ];
}
