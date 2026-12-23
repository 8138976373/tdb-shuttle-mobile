import 'package:get_it/get_it.dart';
import 'package:tdb_shuttle_mobile/api/api.dart';
import 'package:tdb_shuttle_mobile/core/bloc/connectivity_cubit.dart';
import 'package:tdb_shuttle_mobile/core/bloc/locale_cubit.dart';
import 'package:tdb_shuttle_mobile/core/bloc/theme_cubit.dart';
import 'package:tdb_shuttle_mobile/core/network/dio_client.dart';
import 'package:tdb_shuttle_mobile/core/router/app_router.dart';
import 'package:tdb_shuttle_mobile/core/services/connectivity_service.dart';
import 'package:tdb_shuttle_mobile/core/storage/secure_local_storage.dart';
import 'package:tdb_shuttle_mobile/features/shell/data/datasources/system_mock_data_source.dart';
import 'package:tdb_shuttle_mobile/features/shell/data/repositories/system_repository_impl.dart';
import 'package:tdb_shuttle_mobile/features/shell/domain/repositories/system_repository.dart';
import 'package:tdb_shuttle_mobile/features/shell/domain/usecases/ping_mock_api_usecase.dart';
import 'package:tdb_shuttle_mobile/features/shell/presentation/bloc/shell_bloc.dart';

final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  final secureStorage = FlutterSecureLocalStorage();
  await secureStorage.init();

  sl
    // Secured Local Storage (Keychain on iOS/macOS, EncryptedSharedPreferences on Android)
    ..registerSingleton<SecureLocalStorage>(secureStorage)
    ..registerLazySingleton<ConnectivityService>(ConnectivityService.new)
    // In-memory Mock API (200–1500ms random latency + unreliable network)
    ..registerLazySingleton<MockApi>(
      () => MockApi(
        authTokenReader: () => sl<SecureLocalStorage>().readAccessToken(),
      ),
    )
    // Real HTTP Dio Client (ready when remote backend endpoints are added)
    ..registerLazySingleton<DioClient>(
      () => DioClient(secureStorage: sl<SecureLocalStorage>()),
    )
    // Global Cubits & Router
    ..registerLazySingleton<ThemeCubit>(
      () => ThemeCubit(sl<SecureLocalStorage>()),
    )
    ..registerLazySingleton<LocaleCubit>(
      () => LocaleCubit(sl<SecureLocalStorage>()),
    )
    ..registerLazySingleton<ConnectivityCubit>(
      () => ConnectivityCubit(sl<ConnectivityService>()),
    )
    ..registerLazySingleton<AppRouter>(AppRouter.new)
    // Starter Shell Feature (Clean Architecture reference slice)
    ..registerLazySingleton<SystemMockDataSource>(
      () => SystemMockDataSourceImpl(sl<MockApi>()),
    )
    ..registerLazySingleton<SystemRepository>(
      () => SystemRepositoryImpl(sl<SystemMockDataSource>()),
    )
    ..registerLazySingleton<PingMockApiUseCase>(
      () => PingMockApiUseCase(sl<SystemRepository>()),
    )
    ..registerFactory<ShellBloc>(
      () => ShellBloc(
        pingMockApi: sl<PingMockApiUseCase>(),
        mockApi: sl<MockApi>(),
      ),
    );
}
