import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tdb_shuttle_mobile/core/bloc/base_status.dart';
import 'package:tdb_shuttle_mobile/core/usecases/usecase.dart';
import 'package:tdb_shuttle_mobile/core/utils/date_time_util.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/trip.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/usecases/get_routes_usecase.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/usecases/get_trips_usecase.dart';

sealed class TripListEvent extends Equatable {
  const TripListEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

final class TripListStarted extends TripListEvent {
  const TripListStarted();
}

final class TripRouteSelected extends TripListEvent {
  const TripRouteSelected(this.routeId);
  final String routeId;

  @override
  List<Object?> get props => <Object?>[routeId];
}

final class TripDateSelected extends TripListEvent {
  const TripDateSelected(this.date);
  final DateTime date;

  @override
  List<Object?> get props => <Object?>[date];
}

final class TripListNextPageRequested extends TripListEvent {
  const TripListNextPageRequested();
}

final class TripListRetryRequested extends TripListEvent {
  const TripListRetryRequested();
}

final class TripUpdatedAfterBooking extends TripListEvent {
  const TripUpdatedAfterBooking(this.updatedTrip);
  final Trip updatedTrip;

  @override
  List<Object?> get props => <Object?>[updatedTrip];
}

class TripListState extends Equatable {
  const TripListState({
    required this.selectedDate,
    this.status = LoadStatus.initial,
    this.routes = const <ShuttleRoute>[],
    this.selectedRouteId,
    this.trips = const <Trip>[],
    this.currentPage = 1,
    this.totalTrips = 0,
    this.hasNextPage = false,
    this.isLoadingMore = false,
    this.loadMoreError,
    this.errorMessage,
  });

  final LoadStatus status;
  final List<ShuttleRoute> routes;
  final String? selectedRouteId;
  final DateTime selectedDate;
  final List<Trip> trips;
  final int currentPage;
  final int totalTrips;
  final bool hasNextPage;
  final bool isLoadingMore;
  final String? loadMoreError;
  final String? errorMessage;

  ShuttleRoute? get selectedRoute {
    for (final route in routes) {
      if (route.id == selectedRouteId) {
        return route;
      }
    }
    return routes.isEmpty ? null : routes.first;
  }

  TripListState copyWith({
    LoadStatus? status,
    List<ShuttleRoute>? routes,
    String? selectedRouteId,
    DateTime? selectedDate,
    List<Trip>? trips,
    int? currentPage,
    int? totalTrips,
    bool? hasNextPage,
    bool? isLoadingMore,
    String? loadMoreError,
    bool clearLoadMoreError = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TripListState(
      status: status ?? this.status,
      routes: routes ?? this.routes,
      selectedRouteId: selectedRouteId ?? this.selectedRouteId,
      selectedDate: selectedDate ?? this.selectedDate,
      trips: trips ?? this.trips,
      currentPage: currentPage ?? this.currentPage,
      totalTrips: totalTrips ?? this.totalTrips,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: clearLoadMoreError
          ? null
          : (loadMoreError ?? this.loadMoreError),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    routes,
    selectedRouteId,
    selectedDate,
    trips,
    currentPage,
    totalTrips,
    hasNextPage,
    isLoadingMore,
    loadMoreError,
    errorMessage,
  ];
}

class TripListBloc extends Bloc<TripListEvent, TripListState> {
  TripListBloc({
    required GetRoutesUseCase getRoutes,
    required GetTripsUseCase getTrips,
    DateTime? initialDate,
    this.perPage = 5,
  }) : _getRoutes = getRoutes,
       _getTrips = getTrips,
       super(
         TripListState(
           selectedDate: DateTimeUtil.dateOnly(initialDate ?? DateTime.now()),
         ),
       ) {
    on<TripListStarted>(_onStarted);
    on<TripRouteSelected>(_onRouteSelected);
    on<TripDateSelected>(_onDateSelected);
    on<TripListNextPageRequested>(_onNextPageRequested);
    on<TripListRetryRequested>(_onRetryRequested);
    on<TripUpdatedAfterBooking>(_onTripUpdatedAfterBooking);
  }

  final GetRoutesUseCase _getRoutes;
  final GetTripsUseCase _getTrips;
  final int perPage;

  Future<void> _onStarted(
    TripListStarted event,
    Emitter<TripListState> emit,
  ) async {
    emit(
      state.copyWith(
        status: LoadStatus.loading,
        isLoadingMore: false,
        clearError: true,
        clearLoadMoreError: true,
      ),
    );
    final routesResult = await _getRoutes(const NoParams());

    await routesResult.when(
      onFailure: (failure) async {
        emit(
          state.copyWith(
            status: LoadStatus.failure,
            errorMessage: failure.message,
          ),
        );
      },
      onSuccess: (routes) async {
        final chosenRouteId =
            state.selectedRouteId ??
            (routes.isNotEmpty ? routes.first.id : null);
        emit(
          state.copyWith(
            routes: routes,
            selectedRouteId: chosenRouteId,
          ),
        );
        if (chosenRouteId == null) {
          emit(
            state.copyWith(
              status: LoadStatus.success,
              trips: const <Trip>[],
              totalTrips: 0,
              hasNextPage: false,
            ),
          );
          return;
        }
        await _fetchFirstPage(
          emit,
          routeId: chosenRouteId,
          date: state.selectedDate,
        );
      },
    );
  }

  Future<void> _onRouteSelected(
    TripRouteSelected event,
    Emitter<TripListState> emit,
  ) async {
    if (event.routeId == state.selectedRouteId && state.status.isSuccess) {
      return;
    }
    emit(
      state.copyWith(
        selectedRouteId: event.routeId,
        status: LoadStatus.loading,
        currentPage: 1,
        hasNextPage: false,
        isLoadingMore: false,
        clearError: true,
        clearLoadMoreError: true,
      ),
    );
    await _fetchFirstPage(
      emit,
      routeId: event.routeId,
      date: state.selectedDate,
    );
  }

  Future<void> _onDateSelected(
    TripDateSelected event,
    Emitter<TripListState> emit,
  ) async {
    final normalized = DateTimeUtil.dateOnly(event.date);
    final routeId = state.selectedRouteId;
    emit(
      state.copyWith(
        selectedDate: normalized,
        status: LoadStatus.loading,
        currentPage: 1,
        hasNextPage: false,
        isLoadingMore: false,
        clearError: true,
        clearLoadMoreError: true,
      ),
    );
    if (routeId == null) {
      add(const TripListStarted());
      return;
    }
    await _fetchFirstPage(emit, routeId: routeId, date: normalized);
  }

  Future<void> _onNextPageRequested(
    TripListNextPageRequested event,
    Emitter<TripListState> emit,
  ) async {
    final routeId = state.selectedRouteId;
    if (routeId == null ||
        !state.status.isSuccess ||
        !state.hasNextPage ||
        state.isLoadingMore) {
      return;
    }

    final nextPage = state.currentPage + 1;
    emit(state.copyWith(isLoadingMore: true, clearLoadMoreError: true));

    final result = await _getTrips(
      GetTripsParams(
        routeId: routeId,
        date: state.selectedDate,
        page: nextPage,
        perPage: perPage,
      ),
    );

    result.when(
      onSuccess: (pageData) {
        final existingIds = state.trips.map((t) => t.id).toSet();
        final merged = <Trip>[
          ...state.trips,
          ...pageData.items.where((t) => !existingIds.contains(t.id)),
        ];
        emit(
          state.copyWith(
            trips: merged,
            currentPage: pageData.page,
            totalTrips: pageData.total,
            hasNextPage: pageData.hasNextPage,
            isLoadingMore: false,
            clearLoadMoreError: true,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          state.copyWith(
            isLoadingMore: false,
            loadMoreError: failure.message,
          ),
        );
      },
    );
  }

  Future<void> _onRetryRequested(
    TripListRetryRequested event,
    Emitter<TripListState> emit,
  ) async {
    if (state.routes.isEmpty || state.selectedRouteId == null) {
      await _onStarted(const TripListStarted(), emit);
      return;
    }
    emit(
      state.copyWith(
        status: LoadStatus.loading,
        clearError: true,
        clearLoadMoreError: true,
      ),
    );
    await _fetchFirstPage(
      emit,
      routeId: state.selectedRouteId!,
      date: state.selectedDate,
    );
  }

  void _onTripUpdatedAfterBooking(
    TripUpdatedAfterBooking event,
    Emitter<TripListState> emit,
  ) {
    final updatedList = state.trips
        .map((t) => t.id == event.updatedTrip.id ? event.updatedTrip : t)
        .toList();
    emit(state.copyWith(trips: updatedList));
  }

  Future<void> _fetchFirstPage(
    Emitter<TripListState> emit, {
    required String routeId,
    required DateTime date,
  }) async {
    final result = await _getTrips(
      GetTripsParams(
        routeId: routeId,
        date: date,
        perPage: perPage,
      ),
    );
    result.when(
      onSuccess: (pageData) {
        emit(
          state.copyWith(
            status: LoadStatus.success,
            trips: pageData.items,
            currentPage: pageData.page,
            totalTrips: pageData.total,
            hasNextPage: pageData.hasNextPage,
            isLoadingMore: false,
            clearError: true,
            clearLoadMoreError: true,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          state.copyWith(
            status: LoadStatus.failure,
            isLoadingMore: false,
            errorMessage: failure.message,
          ),
        );
      },
    );
  }
}
