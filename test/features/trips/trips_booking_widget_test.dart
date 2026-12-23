import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/api/api.dart';
import 'package:tdb_shuttle_mobile/core/core.dart';
import 'package:tdb_shuttle_mobile/features/trips/data/datasources/trip_mock_data_source.dart';
import 'package:tdb_shuttle_mobile/features/trips/data/repositories/trip_repository_impl.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/usecases/create_booking_usecase.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/usecases/get_routes_usecase.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/usecases/get_trips_usecase.dart';
import 'package:tdb_shuttle_mobile/features/trips/presentation/bloc/booking_cubit.dart';
import 'package:tdb_shuttle_mobile/features/trips/presentation/bloc/trip_list_bloc.dart';
import 'package:tdb_shuttle_mobile/features/trips/presentation/screens/trips_screen.dart';
import 'package:tdb_shuttle_mobile/l10n/generated/app_localizations.dart';

void main() {
  final fixedNow = DateTime(2026, 12, 23, 10);

  test('booking idempotency key survives BookingCubit recreation', () async {
    final storage = InMemorySecureLocalStorage();
    final api = MockApi(
      config: const MockNetworkConfig(
        minDelayMs: 0,
        maxDelayMs: 0,
        failureRate: 0,
      ),
    );
    registerShuttleMockRoutes(api, clock: () => fixedNow);
    final repository = TripRepositoryImpl(TripMockDataSourceImpl(api));
    api.nextForcedResponseFailure =
        (latency) => MockApiException.timeout(latencyMs: latency);

    final firstCubit = BookingCubit(
      CreateBookingUseCase(repository),
      storage: storage,
    );
    await firstCubit.submit(
      tripId: 'trip_np_10seats',
      pilgrimName: 'Ayyappa Pilgrim',
      phone: '9876543210',
      seats: 1,
    );
    expect(firstCubit.state.status, SubmitStatus.failure);
    expect(
      await storage.readJson(StorageKeys.pendingBookingAttempts),
      isNotEmpty,
    );
    await firstCubit.close();

    final recreatedCubit = BookingCubit(
      CreateBookingUseCase(repository),
      storage: storage,
    );
    await recreatedCubit.submit(
      tripId: 'trip_np_10seats',
      pilgrimName: 'Ayyappa Pilgrim',
      phone: '9876543210',
      seats: 1,
    );

    expect(recreatedCubit.state.status, SubmitStatus.success);
    expect(api.store.count('bookings'), 1);
    expect(api.store.findById('trips', 'trip_np_10seats')?['remainingSeats'], 9);
    expect(await storage.readJson(StorageKeys.pendingBookingAttempts), isNull);
    await recreatedCubit.close();
  });

  ({
    MockApi api,
    TripListBloc tripListBloc,
    BookingCubit Function() bookingCubitFactory,
    Widget app,
  })
  buildTestHarness({double failureRate = 0}) {
    final storage = InMemorySecureLocalStorage();
    final api = MockApi(
      config: MockNetworkConfig(
        maxDelayMs: 210,
        failureRate: failureRate,
      ),
      random: Random(11),
      authTokenReader: storage.readAccessToken,
    );
    registerShuttleMockRoutes(api, clock: () => fixedNow);

    final repository = TripRepositoryImpl(TripMockDataSourceImpl(api));
    final tripListBloc = TripListBloc(
      getRoutes: GetRoutesUseCase(repository),
      getTrips: GetTripsUseCase(repository),
      initialDate: fixedNow,
    )..add(const TripListStarted());

    BookingCubit createBookingCubit() =>
        BookingCubit(CreateBookingUseCase(repository));

    final app = MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<ThemeCubit>(create: (_) => ThemeCubit(storage)),
        BlocProvider<LocaleCubit>(create: (_) => LocaleCubit(storage)),
        BlocProvider<TripListBloc>.value(value: tripListBloc),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: LocaleCubit.supportedLocales,
        home: TripsScreen(
          clock: () => fixedNow,
          bookingCubitFactory: createBookingCubit,
        ),
      ),
    );

    return (
      api: api,
      tripListBloc: tripListBloc,
      bookingCubitFactory: createBookingCubit,
      app: app,
    );
  }

  group('P1 — Trip List and Booking Form', () {
    testWidgets(
      'booking 3 seats on a trip with 10 remaining updates to 7 remaining, blocks > remaining seats, and disables full/departed trips',
      (tester) async {
        tester.view.physicalSize = const Size(430, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final harness = buildTestHarness();
        await tester.pumpWidget(harness.app);

        // Shows loading shimmer skeletons while MockApi 200-1500ms future is in-flight.
        expect(
          find.byKey(const ValueKey<String>('trips_loading_label')),
          findsOneWidget,
        );
        expect(find.byType(AppShimmer), findsWidgets);

        // Settle initial getRoutes + getTrips network calls.
        await tester.pump(const Duration(milliseconds: 250));
        await tester.pump(const Duration(milliseconds: 250));
        await tester.pump();

        // Departed and Full trips render disabled action buttons.
        final departedBtn = tester.widget<ElevatedButton>(
          find.descendant(
            of: find.byKey(
              const ValueKey<String>('trip_book_btn_trip_np_departed'),
            ),
            matching: find.byType(ElevatedButton),
          ),
        );
        final fullBtn = tester.widget<ElevatedButton>(
          find.descendant(
            of: find.byKey(
              const ValueKey<String>('trip_book_btn_trip_np_full'),
            ),
            matching: find.byType(ElevatedButton),
          ),
        );
        expect(departedBtn.onPressed, isNull);
        expect(fullBtn.onPressed, isNull);

        // Departed card still displays its remaining seats alongside Departed status.
        expect(find.text('Departed · 6 seats'), findsOneWidget);
        expect(find.text('Full · 0 seats'), findsOneWidget);

        // Verify 10-seat trip starts with 10 seats remaining.
        expect(find.text('10 seats remaining'), findsOneWidget);

        // Open booking sheet for the 10-seat trip.
        final bookBtnFinder = find.byKey(
          const ValueKey<String>('trip_book_btn_trip_np_10seats'),
        );
        await tester.ensureVisible(bookBtnFinder);
        await tester.tap(bookBtnFinder);
        await tester.pumpAndSettle();

        // Try booking 11 seats (> 10 remaining) -> blocked by form validation!
        await tester.enterText(
          find.descendant(
            of: find.byKey(const ValueKey<String>('booking_name_field')),
            matching: find.byType(TextFormField),
          ),
          'Ayyappa Pilgrim',
        );
        await tester.enterText(
          find.descendant(
            of: find.byKey(const ValueKey<String>('booking_phone_field')),
            matching: find.byType(TextFormField),
          ),
          '9876543210',
        );
        final seatsInput = find.descendant(
          of: find.byKey(const ValueKey<String>('booking_seats_field')),
          matching: find.byType(TextFormField),
        );
        await tester.enterText(seatsInput, '11');
        await tester.pump();
        expect(find.text('Cannot exceed 10 remaining seats'), findsOneWidget);

        // Attempting Confirm Booking does not send request when seats > remaining.
        await tester.tap(
          find.byKey(const ValueKey<String>('confirm_booking_btn')),
        );
        await tester.pump();
        expect(harness.api.store.count('bookings'), 0);

        // Change to 3 seats and submit.
        await tester.enterText(seatsInput, '3');
        await tester.pump();
        expect(find.text('Cannot exceed 10 remaining seats'), findsNothing);

        // Simulate an unreliable network failure on first booking submit -> shows error banner & preserves inputs.
        harness.api.nextForcedFailure =
            (latency) => MockApiException.timeout(latencyMs: latency);
        await tester.tap(
          find.byKey(const ValueKey<String>('confirm_booking_btn')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 260));
        await tester.pump();
        expect(
          find.textContaining('Request timed out'),
          findsOneWidget,
        );

        // Retry booking submit -> succeeds and updates remaining seats 10 -> 7!
        await tester.tap(
          find.byKey(const ValueKey<String>('confirm_booking_btn')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 260));
        await tester.pumpAndSettle();

        // Remaining seats updated from 10 -> 7!
        expect(find.text('7 seats remaining'), findsOneWidget);
        expect(find.text('10 seats remaining'), findsNothing);
        expect(harness.api.store.count('bookings'), 1);
      },
    );

    testWidgets(
      'displays error state on unreliable network failure with retry recovery, and empty state when date has no trips',
      (tester) async {
        tester.view.physicalSize = const Size(430, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final harness = buildTestHarness();
        harness.api.nextForcedFailure =
            (latency) => MockApiException.serviceUnavailable(latencyMs: latency);

        await tester.pumpWidget(harness.app);
        await tester.pump(const Duration(milliseconds: 250));
        await tester.pump();

        expect(find.text('Could not load trips'), findsOneWidget);

        // Tap Retry -> succeeds on next request.
        await tester.tap(find.text('Retry'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        await tester.pump(const Duration(milliseconds: 250));
        await tester.pump();

        expect(find.text('10 seats remaining'), findsOneWidget);

        // Page 1 loads 5 of 7 paginated trips; requesting next page loads all 7.
        expect(find.text('5 of 7 trip(s)'), findsOneWidget);
        harness.tripListBloc.add(const TripListNextPageRequested());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 260));
        await tester.pump();
        expect(find.text('7 of 7 trip(s)'), findsOneWidget);

        // Switch route via route chip -> loads that route's trips.
        final routeChipFinder = find.byKey(
          const ValueKey<String>('route_chip_PMB-NLK'),
        );
        await tester.ensureVisible(routeChipFinder);
        await tester.pump();
        await tester.tap(routeChipFinder);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 260));
        await tester.pump();
        expect(find.text('1 of 1 trip(s)'), findsOneWidget);

        // Select a future date with no trips -> shows empty state.
        harness.tripListBloc.add(TripDateSelected(DateTime(2026, 12, 28)));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        await tester.pump();

        expect(find.text('No shuttles scheduled'), findsOneWidget);
      },
    );
  });
}
