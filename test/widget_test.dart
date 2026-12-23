import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/api/api.dart';
import 'package:tdb_shuttle_mobile/core/core.dart';
import 'package:tdb_shuttle_mobile/features/shell/data/datasources/system_mock_data_source.dart';
import 'package:tdb_shuttle_mobile/features/shell/data/repositories/system_repository_impl.dart';
import 'package:tdb_shuttle_mobile/features/shell/domain/usecases/ping_mock_api_usecase.dart';
import 'package:tdb_shuttle_mobile/features/shell/presentation/bloc/shell_bloc.dart';
import 'package:tdb_shuttle_mobile/features/shell/presentation/screens/shell_home_screen.dart';
import 'package:tdb_shuttle_mobile/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('ShellHomeScreen renders core components and MockApi ping', (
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
    final useCase = PingMockApiUseCase(
      SystemRepositoryImpl(SystemMockDataSourceImpl(mockApi)),
    );

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<ThemeCubit>(create: (_) => ThemeCubit(secureStorage)),
          BlocProvider<LocaleCubit>(create: (_) => LocaleCubit(secureStorage)),
          BlocProvider<ShellBloc>(
            create: (_) =>
                ShellBloc(pingMockApi: useCase, mockApi: mockApi)
                  ..add(const ShellPingRequested()),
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
          home: const ShellHomeScreen(),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('TDB Shuttle'), findsWidgets);
    expect(find.text('In-Memory Mock Network'), findsOneWidget);
  });
}
