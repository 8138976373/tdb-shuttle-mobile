import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tdb_shuttle_mobile/core/bloc/base_status.dart';
import 'package:tdb_shuttle_mobile/core/constants/storage_keys.dart';
import 'package:tdb_shuttle_mobile/core/router/deep_link_parser.dart';
import 'package:tdb_shuttle_mobile/core/storage/secure_local_storage.dart';
import 'package:tdb_shuttle_mobile/core/usecases/usecase.dart';
import 'package:tdb_shuttle_mobile/core/utils/date_time_util.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/trip.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/usecases/get_routes_usecase.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/usecases/get_trips_usecase.dart';

/// Immutable `(routeId, date)` snapshot used for selection back-navigation
/// and state restoration.
class TripSelection extends Equatable {
  const TripSelection({
    required this.routeId,
    required this.date,
  });

  final String routeId;
  final DateTime date;

  @override
  List<Object?> get props => <Object?>[routeId, date];
}

sealed class TripListEvent extends Equatable {
  const TripListEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

final class TripListStarted extends TripListEvent {
  const TripListStarted({this.deepLink});

  final TripDeepLinkTarget? deepLink;

  @override
  List<Object?> get props => <Object?>[deepLink];
}

final class TripDeepLinkOpened extends TripListEvent {
  const TripDeepLinkOpened(this.target);

  final TripDeepLinkTarget target;

  @override
  List<Object?> get props => <Object?>[target];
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

final class TripPreviousSelectionRequested extends TripListEvent {
  const TripPreviousSelectionRequested();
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
    this.selectionHistory = const <TripSelection>[],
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
  final List<TripSelection> selectionHistory;
  final int currentPage;
  final int totalTrips;
  final bool hasNextPage;
  final bool isLoadingMore;
  final String? loadMoreError;
  final String? errorMessage;

  bool get canGoBackSelection => selectionHistory.isNotEmpty;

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
    List<TripSelection>? selectionHistory,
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
      selectionHistory: selectionHistory ?? this.selectionHistory,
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
    selectionHistory,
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
    SecureLocalStorage? storage,
    DateTime? initialDate,
    this.perPage = 5,
  }) : _getRoutes = getRoutes,
       _getTrips = getTrips,
       _storage = storage,
       super(
         _buildInitialState(
           storage: storage,
           fallbackDate: initialDate ?? DateTime.now(),
         ),
       ) {
    on<TripListStarted>(_onStarted);
    on<TripDeepLinkOpened>(_onDeepLinkOpened);
    on<TripRouteSelected>(_onRouteSelected);
    on<TripDateSelected>(_onDateSelected);
    on<TripPreviousSelectionRequested>(_onPreviousSelectionRequested);
    on<TripListNextPageRequested>(_onNextPageRequested);
    on<TripListRetryRequested>(_onRetryRequested);
    on<TripUpdatedAfterBooking>(_onTripUpdatedAfterBooking);
  }

  final GetRoutesUseCase _getRoutes;
  final GetTripsUseCase _getTrips;
  final SecureLocalStorage? _storage;
  final int perPage;

  /// Monotonic request generation token ensuring slow responses for an earlier
  /// route/date selection never overwrite a newer selection ("latest-wins").
  int _activeRequestId = 0;

  static TripListState _buildInitialState({
    required SecureLocalStorage? storage,
    required DateTime fallbackDate,
  }) {
    final savedRoute = DeepLinkParser.normalizeRouteCode(
      storage?.getCachedString(StorageKeys.selectedRouteId),
    );
    final savedDate = DeepLinkParser.parseIsoDate(
      storage?.getCachedString(StorageKeys.selectedDateIso),
    );
    return TripListState(
      selectedRouteId: savedRoute,
      selectedDate: DateTimeUtil.dateOnly(savedDate ?? fallbackDate),
    );
  }

  Future<void> _onStarted(
    TripListStarted event,
    Emitter<TripListState> emit,
  ) async {
    final requestId = ++_activeRequestId;

    // Read persisted state from SecureLocalStorage if not already in sync cache.
    final persistedRoute = DeepLinkParser.normalizeRouteCode(
      await _storage?.readString(StorageKeys.selectedRouteId),
    );
    final persistedDate = DeepLinkParser.parseIsoDate(
      await _storage?.readString(StorageKeys.selectedDateIso),
    );

    if (requestId != _activeRequestId) {
      return;
    }

    final targetRouteId =
        event.deepLink?.routeId ?? state.selectedRouteId ?? persistedRoute;
    final targetDate = DateTimeUtil.dateOnly(
      event.deepLink?.date ?? persistedDate ?? state.selectedDate,
    );

    emit(
      state.copyWith(
        selectedRouteId: targetRouteId,
        selectedDate: targetDate,
        status: LoadStatus.loading,
        isLoadingMore: false,
        clearError: true,
        clearLoadMoreError: true,
      ),
    );

    final routesResult = await _getRoutes(const NoParams());
    if (requestId != _activeRequestId) {
      return;
    }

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
        final matchedRoute = _resolveValidRouteId(routes, targetRouteId);
        emit(
          state.copyWith(
            routes: routes,
            selectedRouteId: matchedRoute,
          ),
        );
        if (matchedRoute == null) {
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
        await _persistSelection(matchedRoute, targetDate);
        await _fetchFirstPage(
          emit,
          requestId: requestId,
          routeId: matchedRoute,
          date: targetDate,
        );
      },
    );
  }

  Future<void> _onDeepLinkOpened(
    TripDeepLinkOpened event,
    Emitter<TripListState> emit,
  ) async {
    if (!event.target.hasSelection) {
      return;
    }
    if (state.routes.isEmpty) {
      await _onStarted(TripListStarted(deepLink: event.target), emit);
      return;
    }

    final nextRouteId =
        _resolveValidRouteId(state.routes, event.target.routeId) ??
        state.selectedRouteId ??
        state.routes.first.id;
    final nextDate = DateTimeUtil.dateOnly(
      event.target.date ?? state.selectedDate,
    );

    await _switchToSelection(
      emit,
      nextRouteId: nextRouteId,
      nextDate: nextDate,
      pushCurrentToHistory: true,
    );
  }

  Future<void> _onRouteSelected(
    TripRouteSelected event,
    Emitter<TripListState> emit,
  ) async {
    final normalizedRoute =
        DeepLinkParser.normalizeRouteCode(event.routeId) ?? event.routeId;
    if (normalizedRoute == state.selectedRouteId && state.status.isSuccess) {
      return;
    }
    await _switchToSelection(
      emit,
      nextRouteId: normalizedRoute,
      nextDate: state.selectedDate,
      pushCurrentToHistory: true,
    );
  }

  Future<void> _onDateSelected(
    TripDateSelected event,
    Emitter<TripListState> emit,
  ) async {
    final normalizedDate = DateTimeUtil.dateOnly(event.date);
    final routeId = state.selectedRouteId;
    if (routeId == null) {
      await _onStarted(
        TripListStarted(deepLink: TripDeepLinkTarget(date: normalizedDate)),
        emit,
      );
      return;
    }
    if (DateTimeUtil.isSameDay(normalizedDate, state.selectedDate) &&
        state.status.isSuccess) {
      return;
    }
    await _switchToSelection(
      emit,
      nextRouteId: routeId,
      nextDate: normalizedDate,
      pushCurrentToHistory: true,
    );
  }

  Future<void> _onPreviousSelectionRequested(
    TripPreviousSelectionRequested event,
    Emitter<TripListState> emit,
  ) async {
    if (state.selectionHistory.isEmpty) {
      return;
    }
    final previous = state.selectionHistory.last;
    final remainingHistory = state.selectionHistory.sublist(
      0,
      state.selectionHistory.length - 1,
    );

    final requestId = ++_activeRequestId;
    emit(
      state.copyWith(
        selectedRouteId: previous.routeId,
        selectedDate: previous.date,
        selectionHistory: remainingHistory,
        status: LoadStatus.loading,
        trips: const <Trip>[],
        currentPage: 1,
        hasNextPage: false,
        isLoadingMore: false,
        clearError: true,
        clearLoadMoreError: true,
      ),
    );

    await _persistSelection(previous.routeId, previous.date);
    await _fetchFirstPage(
      emit,
      requestId: requestId,
      routeId: previous.routeId,
      date: previous.date,
    );
  }

  Future<void> _switchToSelection(
    Emitter<TripListState> emit, {
    required String nextRouteId,
    required DateTime nextDate,
    required bool pushCurrentToHistory,
  }) async {
    final currentRouteId = state.selectedRouteId;
    final currentDate = state.selectedDate;
    final changed =
        currentRouteId != nextRouteId ||
        !DateTimeUtil.isSameDay(currentDate, nextDate);

    var nextHistory = state.selectionHistory;
    if (pushCurrentToHistory && changed && currentRouteId != null) {
      nextHistory = <TripSelection>[
        ...state.selectionHistory,
        TripSelection(routeId: currentRouteId, date: currentDate),
      ];
    }

    final requestId = ++_activeRequestId;
    emit(
      state.copyWith(
        selectedRouteId: nextRouteId,
        selectedDate: nextDate,
        selectionHistory: nextHistory,
        status: LoadStatus.loading,
        trips: const <Trip>[],
        currentPage: 1,
        hasNextPage: false,
        isLoadingMore: false,
        clearError: true,
        clearLoadMoreError: true,
      ),
    );

    await _persistSelection(nextRouteId, nextDate);
    await _fetchFirstPage(
      emit,
      requestId: requestId,
      routeId: nextRouteId,
      date: nextDate,
    );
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

    final requestIdAtStart = _activeRequestId;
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

    if (requestIdAtStart != _activeRequestId) {
      return;
    }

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
    final requestId = ++_activeRequestId;
    emit(
      state.copyWith(
        status: LoadStatus.loading,
        clearError: true,
        clearLoadMoreError: true,
      ),
    );
    await _fetchFirstPage(
      emit,
      requestId: requestId,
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
    required int requestId,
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

    // Discard stale responses if the pilgrim already switched to another
    // route or date while this call was in-flight.
    if (requestId != _activeRequestId) {
      return;
    }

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

  String? _resolveValidRouteId(List<ShuttleRoute> routes, String? candidate) {
    if (routes.isEmpty) {
      return null;
    }
    if (candidate != null) {
      for (final route in routes) {
        if (route.id.toUpperCase() == candidate.toUpperCase()) {
          return route.id;
        }
      }
    }
    return routes.first.id;
  }

  Future<void> _persistSelection(String routeId, DateTime date) async {
    final storage = _storage;
    if (storage == null) {
      return;
    }
    final dateIso = DateFormat('yyyy-MM-dd').format(date);
    await storage.writeString(StorageKeys.selectedRouteId, routeId);
    await storage.writeString(StorageKeys.selectedDateIso, dateIso);
  }
}
