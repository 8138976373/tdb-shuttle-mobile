import 'package:tdb_shuttle_mobile/core/errors/result.dart';
import 'package:tdb_shuttle_mobile/core/network/api_response.dart';
import 'package:tdb_shuttle_mobile/core/network/base_repository.dart';
import 'package:tdb_shuttle_mobile/features/trips/data/datasources/trip_mock_data_source.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/trip.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/repositories/trip_repository.dart';

class TripRepositoryImpl extends BaseRepository implements TripRepository {
  const TripRepositoryImpl(this._dataSource);

  final TripMockDataSource _dataSource;

  @override
  Future<Result<List<ShuttleRoute>>> getRoutes() =>
      guard(_dataSource.getRoutes);

  @override
  Future<Result<PaginatedResponse<Trip>>> getTrips({
    required String routeId,
    required DateTime date,
    int page = 1,
    int perPage = 5,
  }) {
    return guard(
      () => _dataSource.getTrips(
        routeId: routeId,
        date: date,
        page: page,
        perPage: perPage,
      ),
    );
  }

  @override
  Future<Result<BookingConfirmation>> bookSeats({
    required String tripId,
    required String pilgrimName,
    required String phone,
    required int seats,
    required String idempotencyKey,
  }) {
    return guard(
      () => _dataSource.bookSeats(
        tripId: tripId,
        pilgrimName: pilgrimName,
        phone: phone,
        seats: seats,
        idempotencyKey: idempotencyKey,
      ),
    );
  }

  @override
  Future<Result<List<Booking>>> getBookings() => guard(_dataSource.getBookings);

  @override
  Future<Result<BookingCancellation>> cancelBooking(String bookingId) =>
      guard(() => _dataSource.cancelBooking(bookingId));
}
