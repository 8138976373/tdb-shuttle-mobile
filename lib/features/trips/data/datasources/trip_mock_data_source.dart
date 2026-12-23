import 'package:intl/intl.dart';
import 'package:tdb_shuttle_mobile/api/api.dart';
import 'package:tdb_shuttle_mobile/core/network/api_response.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/trip.dart';

abstract interface class TripMockDataSource {
  Future<List<ShuttleRoute>> getRoutes();

  Future<PaginatedResponse<Trip>> getTrips({
    required String routeId,
    required DateTime date,
    int page = 1,
    int perPage = 5,
  });

  Future<BookingConfirmation> bookSeats({
    required String tripId,
    required String pilgrimName,
    required String phone,
    required int seats,
    required String idempotencyKey,
  });
}

class TripMockDataSourceImpl implements TripMockDataSource {
  const TripMockDataSourceImpl(this._api);

  final MockApi _api;

  @override
  Future<List<ShuttleRoute>> getRoutes() async {
    final response = await _api.get<List<ShuttleRoute>>(
      '/routes',
      parser: (raw) {
        final list = raw as List<dynamic>;
        return list.map((item) {
          final map = Map<String, dynamic>.from(item as Map);
          return ShuttleRoute(
            id: map['id'].toString(),
            name: map['name'].toString(),
            origin: map['origin'].toString(),
            destination: map['destination'].toString(),
            tag: map['tag']?.toString() ?? '',
          );
        }).toList();
      },
    );
    return response.data;
  }

  @override
  Future<PaginatedResponse<Trip>> getTrips({
    required String routeId,
    required DateTime date,
    int page = 1,
    int perPage = 5,
  }) async {
    final dateKey = DateFormat('yyyy-MM-dd').format(date);
    final response = await _api.get<PaginatedResponse<Trip>>(
      '/trips',
      queryParameters: <String, dynamic>{
        'routeId': routeId,
        'date': dateKey,
        'page': page,
        'perPage': perPage,
      },
      parser: (raw) {
        final map = Map<String, dynamic>.from(raw as Map);
        final list = map['items'] as List<dynamic>;
        final items = list
            .map((item) => _parseTrip(Map<String, dynamic>.from(item as Map)))
            .toList();
        return PaginatedResponse<Trip>(
          items: items,
          total: (map['total'] as num).toInt(),
          page: (map['page'] as num).toInt(),
          perPage: (map['perPage'] as num).toInt(),
        );
      },
    );
    return response.data;
  }

  @override
  Future<BookingConfirmation> bookSeats({
    required String tripId,
    required String pilgrimName,
    required String phone,
    required int seats,
    required String idempotencyKey,
  }) async {
    final response = await _api.post<BookingConfirmation>(
      '/bookings',
      body: <String, dynamic>{
        'tripId': tripId,
        'pilgrimName': pilgrimName,
        'phone': phone,
        'seats': seats,
      },
      headers: <String, String>{'Idempotency-Key': idempotencyKey},
      parser: (raw) {
        final map = Map<String, dynamic>.from(raw as Map);
        final bookingMap = Map<String, dynamic>.from(map['booking'] as Map);
        final tripMap = Map<String, dynamic>.from(map['trip'] as Map);
        return BookingConfirmation(
          booking: Booking(
            id: bookingMap['id'].toString(),
            tripId: bookingMap['tripId'].toString(),
            pilgrimName: bookingMap['pilgrimName'].toString(),
            phone: bookingMap['phone'].toString(),
            seats: (bookingMap['seats'] as num).toInt(),
          ),
          updatedTrip: _parseTrip(tripMap),
        );
      },
    );
    return response.data;
  }

  Trip _parseTrip(Map<String, dynamic> map) {
    return Trip(
      id: map['id'].toString(),
      routeId: map['routeId'].toString(),
      coachCode: map['coachCode']?.toString() ?? 'TDB',
      departureTime: DateTime.parse(map['departureTime'].toString()),
      totalSeats: (map['totalSeats'] as num).toInt(),
      remainingSeats: (map['remainingSeats'] as num).toInt(),
    );
  }
}
