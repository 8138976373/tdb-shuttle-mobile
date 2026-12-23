import 'package:tdb_shuttle_mobile/core/errors/result.dart';
import 'package:tdb_shuttle_mobile/core/network/api_response.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/trip.dart';

abstract interface class TripRepository {
  Future<Result<List<ShuttleRoute>>> getRoutes();

  Future<Result<PaginatedResponse<Trip>>> getTrips({
    required String routeId,
    required DateTime date,
    int page = 1,
    int perPage = 5,
  });

  Future<Result<BookingConfirmation>> bookSeats({
    required String tripId,
    required String pilgrimName,
    required String phone,
    required int seats,
    required String idempotencyKey,
  });
  Future<Result<List<Booking>>> getBookings();
  Future<Result<BookingCancellation>> cancelBooking(String bookingId);
}
