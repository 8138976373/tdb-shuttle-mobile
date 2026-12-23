import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/api/api.dart';
import 'package:tdb_shuttle_mobile/core/core.dart';
import 'package:tdb_shuttle_mobile/features/trips/data/datasources/trip_mock_data_source.dart';
import 'package:tdb_shuttle_mobile/features/trips/data/repositories/trip_repository_impl.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/trip.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/repositories/trip_repository.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/usecases/get_routes_usecase.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/usecases/get_trips_usecase.dart';
import 'package:tdb_shuttle_mobile/features/trips/presentation/bloc/trip_list_bloc.dart';
import 'package:tdb_shuttle_mobile/l10n/generated/app_localizations.dart';

class _ControlledLatencyTripRepository implements TripRepository {
  final Map<String, Completer<Result<PaginatedResponse<Trip>>>> completers =
      <String, Completer<Result<PaginatedResponse<Trip>>>>{};

  static const List<ShuttleRoute> routes = <ShuttleRoute>[
    ShuttleRoute(
      id: 'NLK-PMB',
      name: 'Nilakkal → Pamba',
      origin: 'Nilakkal',
      destination: 'Pamba',
      tag: 'Base Shuttle',
    ),
    ShuttleRoute(
      id: 'PMB-NLK',
      name: 'Pamba → Nilakkal',
      origin: 'Pamba',
      destination: 'Nilakkal',
      tag: 'Return Shuttle',
    ),
    ShuttleRoute(
      id: 'CNG-PMB',
      name: 'Chengannur → Pamba',
      origin: 'Chengannur',
      destination: 'Pamba',
      tag: 'Rail Express',
    ),
  ];

  @override
  Future<Result<List<ShuttleRoute>>> getRoutes() async =>
      const Success<List<ShuttleRoute>>(routes);

  @override
  Future<Result<PaginatedResponse<Trip>>> getTrips({
    required String routeId,
    required DateTime date,
    int page = 1,
    int perPage = 5,
  }) {
    final key = '$routeId:${date.toIso8601String().split('T').first}';
    final completer = Completer<Result<PaginatedResponse<Trip>>>();
    completers[key] = completer;
    return completer.future;
  }

  @override
  Future<Result<BookingConfirmation>> bookSeats({
    required String tripId,
    required String pilgrimName,
    required String phone,
    required int seats,
    required String idempotencyKey,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<Result<List<Booking>>> getBookings() => throw UnimplementedError();

  @override
  Future<Result<BookingCancellation>> cancelBooking(String bookingId) => throw UnimplementedError();
}

void main() {
  final fixedNow = DateTime(2026, 12, 23, 10);

  group('P2 — Deep Links, State Restoration, Back History & Race Protection', () {
    test(
      'DeepLinkParser parses tdbshuttle://trips?routes=NLK-PMB&date=2026-12-27',
      () {
        final parsed = DeepLinkParser.parse(
          Uri.parse('tdbshuttle://trips?routes=NLK-PMB&date=2026-12-27'),
        );
        expect(parsed, isNotNull);
        expect(parsed!.routeId, 'NLK-PMB');
        expect(parsed.date, DateTime(2026, 12, 27));
      },
    );

    testWidgets(
      'opening deep link shows that exact route & date, and system back returns to previous selection',
      (tester) async {
        tester.view.physicalSize = const Size(430, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final storage = InMemorySecureLocalStorage();
        final api = MockApi(
          config: const MockNetworkConfig(maxDelayMs: 210, failureRate: 0),
          random: Random(5),
        );
        registerShuttleMockRoutes(api, clock: () => fixedNow);
        final repo = TripRepositoryImpl(TripMockDataSourceImpl(api));

        final bloc1 = TripListBloc(
          getRoutes: GetRoutesUseCase(repo),
          getTrips: GetTripsUseCase(repo),
          storage: storage,
          initialDate: fixedNow,
        );
        final appRouter = AppRouter(tripListBloc: bloc1);

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: <BlocProvider<dynamic>>[
              BlocProvider<ThemeCubit>(create: (_) => ThemeCubit(storage)),
              BlocProvider<LocaleCubit>(create: (_) => LocaleCubit(storage)),
            ],
            child: MaterialApp.router(
              theme: AppTheme.light,
              localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: LocaleCubit.supportedLocales,
              routerConfig: appRouter.router,
            ),
          ),
        );

        // Settle initial load (NLK-PMB on 23 Dec 2026).
        await tester.pump(const Duration(milliseconds: 250));
        await tester.pump(const Duration(milliseconds: 250));
        await tester.pump();
        expect(bloc1.state.selectedRouteId, 'NLK-PMB');
        expect(bloc1.state.selectedDate, DateTime(2026, 12, 23));

        // Open WhatsApp deep link: tdbshuttle://trips?routes=PMB-NLK&date=2026-12-27
        appRouter.router.go('tdbshuttle://trips?routes=PMB-NLK&date=2026-12-27');
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 260));
        await tester.pump();

        expect(bloc1.state.selectedRouteId, 'PMB-NLK');
        expect(bloc1.state.selectedDate, DateTime(2026, 12, 27));
        expect(find.textContaining('27 Dec 2026'), findsWidgets);
        expect(find.text('TDB-410 · PMB-NLK · Return Shuttle'), findsOneWidget);

        // System back button returns bloc1 to previous selection (NLK-PMB, 23 Dec 2026)!
        await tester.binding.handlePopRoute();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 260));
        await tester.pump();

        expect(bloc1.state.selectedRouteId, 'NLK-PMB');
        expect(bloc1.state.selectedDate, DateTime(2026, 12, 23));

        await tester.pumpWidget(const SizedBox.shrink());
        unawaited(bloc1.close());
      },
    );

    test(
      'selected route and date survive app being closed and reopened via SecureLocalStorage',
      () async {
        final storage = InMemorySecureLocalStorage();
        final api = MockApi(
          config: const MockNetworkConfig(maxDelayMs: 210, failureRate: 0),
          random: Random(8),
        );
        registerShuttleMockRoutes(api, clock: () => fixedNow);
        final repo = TripRepositoryImpl(TripMockDataSourceImpl(api));

        final firstSessionBloc = TripListBloc(
          getRoutes: GetRoutesUseCase(repo),
          getTrips: GetTripsUseCase(repo),
          storage: storage,
          initialDate: fixedNow,
        )..add(const TripListStarted());

        await firstSessionBloc.stream.firstWhere((s) => s.status.isSuccess);
        firstSessionBloc
          ..add(const TripRouteSelected('CNG-PMB'))
          ..add(TripDateSelected(DateTime(2026, 12, 27)));
        await firstSessionBloc.stream.firstWhere(
          (s) =>
              s.status.isSuccess &&
              s.selectedRouteId == 'CNG-PMB' &&
              s.selectedDate == DateTime(2026, 12, 27),
        );
        await firstSessionBloc.close();

        // Simulate cold reopen with preserved SecureLocalStorage:
        final reopenedBloc = TripListBloc(
          getRoutes: GetRoutesUseCase(repo),
          getTrips: GetTripsUseCase(repo),
          storage: storage,
          initialDate: fixedNow,
        )..add(const TripListStarted());

        final restoredState = await reopenedBloc.stream.firstWhere(
          (s) => s.status.isSuccess,
        );
        expect(restoredState.selectedRouteId, 'CNG-PMB');
        expect(restoredState.selectedDate, DateTime(2026, 12, 27));
        await reopenedBloc.close();
      },
    );

    test(
      'slow response for an earlier selection does NOT overwrite a newer selection',
      () async {
        final fakeRepo = _ControlledLatencyTripRepository();
        final bloc = TripListBloc(
          getRoutes: GetRoutesUseCase(fakeRepo),
          getTrips: GetTripsUseCase(fakeRepo),
          initialDate: DateTime(2026, 12, 27),
        )..add(const TripListStarted());

        // Let initial NLK-PMB request start and resolve.
        await Future<void>.delayed(Duration.zero);
        fakeRepo.completers['NLK-PMB:2026-12-27']!.complete(
          const Success<PaginatedResponse<Trip>>(
            PaginatedResponse<Trip>(
              items: <Trip>[],
              total: 0,
              page: 1,
              perPage: 5,
            ),
          ),
        );
        await Future<void>.delayed(Duration.zero);

        // 1. Pilgrim taps PMB-NLK (slow network call, stays pending).
        bloc.add(const TripRouteSelected('PMB-NLK'));
        await Future<void>.delayed(Duration.zero);
        final slowEarlierCompleter = fakeRepo.completers['PMB-NLK:2026-12-27']!;

        // 2. Pilgrim immediately switches to CNG-PMB before PMB-NLK responds!
        bloc.add(const TripRouteSelected('CNG-PMB'));
        await Future<void>.delayed(Duration.zero);
        final fastNewerCompleter = fakeRepo.completers['CNG-PMB:2026-12-27']!;

        final cngTrip = Trip(
          id: 'trip_cng_current',
          routeId: 'CNG-PMB',
          coachCode: 'TDB-301',
          departureTime: DateTime(2026, 12, 27, 14),
          totalSeats: 45,
          remainingSeats: 20,
        );
        final stalePmbTrip = Trip(
          id: 'trip_pmb_stale',
          routeId: 'PMB-NLK',
          coachCode: 'TDB-205',
          departureTime: DateTime(2026, 12, 27, 12),
          totalSeats: 40,
          remainingSeats: 9,
        );

        // Newer CNG-PMB response arrives FIRST:
        fastNewerCompleter.complete(
          Success<PaginatedResponse<Trip>>(
            PaginatedResponse<Trip>(
              items: <Trip>[cngTrip],
              total: 1,
              page: 1,
              perPage: 5,
            ),
          ),
        );
        await Future<void>.delayed(Duration.zero);

        expect(bloc.state.selectedRouteId, 'CNG-PMB');
        expect(bloc.state.trips, <Trip>[cngTrip]);

        // Slow earlier PMB-NLK response arrives LATER -> MUST be ignored!
        slowEarlierCompleter.complete(
          Success<PaginatedResponse<Trip>>(
            PaginatedResponse<Trip>(
              items: <Trip>[stalePmbTrip],
              total: 1,
              page: 1,
              perPage: 5,
            ),
          ),
        );
        await Future<void>.delayed(Duration.zero);

        expect(bloc.state.selectedRouteId, 'CNG-PMB');
        expect(bloc.state.trips, <Trip>[cngTrip]);

        await bloc.close();
      },
    );
  });
}
