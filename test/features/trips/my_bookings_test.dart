import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/api/api.dart';
import 'package:tdb_shuttle_mobile/features/trips/data/datasources/trip_mock_data_source.dart';
import 'package:tdb_shuttle_mobile/features/trips/data/repositories/trip_repository_impl.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/usecases/cancel_booking_usecase.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/usecases/get_bookings_usecase.dart';
import 'package:tdb_shuttle_mobile/features/trips/presentation/bloc/my_bookings_cubit.dart';

void main() {
  final now = DateTime(2026, 12, 23, 10);

  test(
    'cancellation rolls back on API failure and succeeds on retry',
    () async {
      final api = MockApi(
        config: const MockNetworkConfig(
          minDelayMs: 0,
          maxDelayMs: 0,
          failureRate: 0,
        ),
      );
      registerShuttleMockRoutes(api, clock: () => now);
      final repository = TripRepositoryImpl(TripMockDataSourceImpl(api));
      final bookingResult = await repository.bookSeats(
        tripId: 'trip_np_10seats',
        pilgrimName: 'Ayyappa Pilgrim',
        phone: '9876543210',
        seats: 1,
        idempotencyKey: 'my-bookings-test',
      );
      final booking = bookingResult.when(
        onSuccess: (confirmation) => confirmation.booking,
        onFailure: (failure) => throw StateError(failure.message),
      );
      final cubit = MyBookingsCubit(
        GetBookingsUseCase(repository),
        CancelBookingUseCase(repository),
        clock: () => now,
      );
      await cubit.load();
      expect(cubit.state.bookings.single.id, booking.id);
      expect(cubit.state.bookings.single.isCancelled, isFalse);
      final loadedBooking = cubit.state.bookings.single;

      api.nextForcedFailure =
          (latency) => MockApiException.timeout(latencyMs: latency);
      final cancellation = cubit.cancel(loadedBooking);
      expect(cubit.state.bookings.single.isCancelled, isTrue);
      await cancellation;
      expect(cubit.state.bookings.single.isCancelled, isFalse);
      expect(cubit.state.errorMessage, isNotNull);

      await cubit.cancel(loadedBooking);
      expect(cubit.state.bookings.single.isCancelled, isTrue);
      await cubit.close();
    },
  );

  test('departed booking is not cancelled', () async {
    final api = MockApi(
      config: const MockNetworkConfig(
        minDelayMs: 0,
        maxDelayMs: 0,
        failureRate: 0,
      ),
    );
    registerShuttleMockRoutes(api, clock: () => now);
    final repository = TripRepositoryImpl(TripMockDataSourceImpl(api));
    final departed = Booking(
      id: 'departed-booking',
      tripId: 'trip_np_departed',
      pilgrimName: 'Ayyappa Pilgrim',
      phone: '9876543210',
      seats: 1,
      routeName: 'Nilakkal → Pamba',
      departureTime: now.subtract(const Duration(minutes: 1)),
    );
    final cubit = _TestMyBookingsCubit(
      GetBookingsUseCase(repository),
      CancelBookingUseCase(repository),
      clock: () => now,
    );
    final cancellation = (cubit..seed(departed)).cancel(departed);
    await cancellation;
    expect(cubit.state.bookings.single.isCancelled, isFalse);
    expect(api.store.count('bookings'), 0);
    await cubit.close();
  });
}

class _TestMyBookingsCubit extends MyBookingsCubit {
  _TestMyBookingsCubit(super.getBookings, super.cancelBooking, {super.clock});

  void seed(Booking booking) {
    emit(MyBookingsState(bookings: <Booking>[booking]));
  }
}
