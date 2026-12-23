import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tdb_shuttle_mobile/api/api.dart';
import 'package:tdb_shuttle_mobile/core/bloc/base_status.dart';
import 'package:tdb_shuttle_mobile/core/usecases/usecase.dart';
import 'package:tdb_shuttle_mobile/features/shell/domain/entities/system_health.dart';
import 'package:tdb_shuttle_mobile/features/shell/domain/usecases/ping_mock_api_usecase.dart';

sealed class ShellEvent extends Equatable {
  const ShellEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

final class ShellPingRequested extends ShellEvent {
  const ShellPingRequested();
}

final class ShellOfflineToggled extends ShellEvent {
  const ShellOfflineToggled({required this.isOffline});
  final bool isOffline;

  @override
  List<Object?> get props => <Object?>[isOffline];
}

class ShellState extends Equatable {
  const ShellState({
    this.status = LoadStatus.initial,
    this.health,
    this.errorMessage,
    this.isSimulatedOffline = false,
    this.totalRequests = 0,
    this.failedRequests = 0,
  });

  final LoadStatus status;
  final SystemHealth? health;
  final String? errorMessage;
  final bool isSimulatedOffline;
  final int totalRequests;
  final int failedRequests;

  ShellState copyWith({
    LoadStatus? status,
    SystemHealth? health,
    String? errorMessage,
    bool clearError = false,
    bool? isSimulatedOffline,
    int? totalRequests,
    int? failedRequests,
  }) {
    return ShellState(
      status: status ?? this.status,
      health: health ?? this.health,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isSimulatedOffline: isSimulatedOffline ?? this.isSimulatedOffline,
      totalRequests: totalRequests ?? this.totalRequests,
      failedRequests: failedRequests ?? this.failedRequests,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    health,
    errorMessage,
    isSimulatedOffline,
    totalRequests,
    failedRequests,
  ];
}

class ShellBloc extends Bloc<ShellEvent, ShellState> {
  ShellBloc({
    required PingMockApiUseCase pingMockApi,
    required MockApi mockApi,
  }) : _pingMockApi = pingMockApi,
       _mockApi = mockApi,
       super(ShellState(isSimulatedOffline: mockApi.config.isOffline)) {
    on<ShellPingRequested>(_onPingRequested);
    on<ShellOfflineToggled>(_onOfflineToggled);
  }

  final PingMockApiUseCase _pingMockApi;
  final MockApi _mockApi;

  Future<void> _onPingRequested(
    ShellPingRequested event,
    Emitter<ShellState> emit,
  ) async {
    emit(state.copyWith(status: LoadStatus.loading, clearError: true));
    final result = await _pingMockApi(const NoParams());
    result.when(
      onSuccess: (health) {
        emit(
          state.copyWith(
            status: LoadStatus.success,
            health: health,
            clearError: true,
            totalRequests: _mockApi.totalRequests,
            failedRequests: _mockApi.failedRequests,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          state.copyWith(
            status: LoadStatus.failure,
            errorMessage: failure.message,
            totalRequests: _mockApi.totalRequests,
            failedRequests: _mockApi.failedRequests,
          ),
        );
      },
    );
  }

  void _onOfflineToggled(
    ShellOfflineToggled event,
    Emitter<ShellState> emit,
  ) {
    _mockApi.setOffline(isOffline: event.isOffline);
    emit(state.copyWith(isSimulatedOffline: event.isOffline));
  }
}
