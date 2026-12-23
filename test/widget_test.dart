import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/api/api.dart';
import 'package:tdb_shuttle_mobile/core/core.dart';
import 'package:tdb_shuttle_mobile/features/trips/data/datasources/trip_mock_data_source.dart';
import 'package:tdb_shuttle_mobile/features/trips/data/repositories/trip_repository_impl.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/usecases/get_routes_usecase.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/usecases/get_trips_usecase.dart';
import 'package:tdb_shuttle_mobile/features/trips/presentation/bloc/trip_list_bloc.dart';
import 'package:tdb_shuttle_mobile/features/trips/presentation/screens/trips_screen.dart';
import 'package:tdb_shuttle_mobile/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('TripsScreen boots with travel UI header and route trips', (
    tester,
  ) async {
    final secureStorage = InMemorySecureLocalStorage();
    final mockApi = MockApi(
      config: const MockNetworkConfig(
        maxDelayMs: 220,
        failureRate: 0,
      ),
      random: Random(1),
      authTokenReader: secureStorage.readAccessToken,
    );
    registerShuttleMockRoutes(mockApi);
    final repo = TripRepositoryImpl(TripMockDataSourceImpl(mockApi));

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<ThemeCubit>(create: (_) => ThemeCubit(secureStorage)),
          BlocProvider<LocaleCubit>(create: (_) => LocaleCubit(secureStorage)),
          BlocProvider<TripListBloc>(
            create: (_) => TripListBloc(
              getRoutes: GetRoutesUseCase(repo),
              getTrips: GetTripsUseCase(repo),
            )..add(const TripListStarted()),
          ),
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
          home: const TripsScreen(),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 260));
    await tester.pump(const Duration(milliseconds: 260));
    await tester.pump();

    expect(find.text('Fixed-schedule pilgrim shuttles · TDB'), findsOneWidget);
    expect(find.text('Nilakkal → Pamba'), findsWidgets);
  });
}
