import 'package:get_it/get_it.dart';
import 'package:tdb_shuttle_mobile/api/api.dart';
import 'package:tdb_shuttle_mobile/core/bloc/connectivity_cubit.dart';
import 'package:tdb_shuttle_mobile/core/bloc/locale_cubit.dart';
import 'package:tdb_shuttle_mobile/core/bloc/theme_cubit.dart';
import 'package:tdb_shuttle_mobile/core/network/dio_client.dart';
import 'package:tdb_shuttle_mobile/core/router/app_router.dart';
import 'package:tdb_shuttle_mobile/core/services/connectivity_service.dart';
import 'package:tdb_shuttle_mobile/core/storage/secure_local_storage.dart';
import 'package:tdb_shuttle_mobile/features/trips/data/datasources/trip_mock_data_source.dart';
import 'package:tdb_shuttle_mobile/features/trips/data/repositories/trip_repository_impl.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/repositories/trip_repository.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/usecases/cancel_booking_usecase.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/usecases/create_booking_usecase.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/usecases/get_bookings_usecase.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/usecases/get_routes_usecase.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/usecases/get_trips_usecase.dart';
import 'package:tdb_shuttle_mobile/features/trips/presentation/bloc/booking_cubit.dart';
import 'package:tdb_shuttle_mobile/features/trips/presentation/bloc/my_bookings_cubit.dart';
import 'package:tdb_shuttle_mobile/features/trips/presentation/bloc/trip_list_bloc.dart';

final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  final secureStorage = FlutterSecureLocalStorage();
  await secureStorage.init();

  sl
    ..registerSingleton<SecureLocalStorage>(secureStorage)
    ..registerLazySingleton<ConnectivityService>(ConnectivityService.new)
    ..registerLazySingleton<MockApi>(() {
      final api = MockApi(
        authTokenReader: () => sl<SecureLocalStorage>().readAccessToken(),
      );
      registerShuttleMockRoutes(api);
      return api;
    })
    ..registerLazySingleton<DioClient>(
      () => DioClient(secureStorage: sl<SecureLocalStorage>()),
    )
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
    // P1: Trips & Booking feature
    ..registerLazySingleton<TripMockDataSource>(
      () => TripMockDataSourceImpl(sl<MockApi>()),
    )
    ..registerLazySingleton<TripRepository>(
      () => TripRepositoryImpl(sl<TripMockDataSource>()),
    )
    ..registerLazySingleton<GetRoutesUseCase>(
      () => GetRoutesUseCase(sl<TripRepository>()),
    )
    ..registerLazySingleton<GetTripsUseCase>(
      () => GetTripsUseCase(sl<TripRepository>()),
    )
    ..registerLazySingleton<CreateBookingUseCase>(
      () => CreateBookingUseCase(sl<TripRepository>()),
    )
    ..registerLazySingleton<GetBookingsUseCase>(
      () => GetBookingsUseCase(sl<TripRepository>()),
    )
    ..registerLazySingleton<CancelBookingUseCase>(
      () => CancelBookingUseCase(sl<TripRepository>()),
    )
    ..registerFactory<TripListBloc>(
      () => TripListBloc(
        getRoutes: sl<GetRoutesUseCase>(),
        getTrips: sl<GetTripsUseCase>(),
        storage: sl<SecureLocalStorage>(),
      ),
    )
    ..registerFactory<BookingCubit>(
      () => BookingCubit(
        sl<CreateBookingUseCase>(),
        storage: sl<SecureLocalStorage>(),
      ),
    )
    ..registerFactoryParam<MyBookingsCubit, DateTime Function()?, void>(
      (clock, _) => MyBookingsCubit(
        sl<GetBookingsUseCase>(),
        sl<CancelBookingUseCase>(),
        clock: clock,
      ),
    );
}
