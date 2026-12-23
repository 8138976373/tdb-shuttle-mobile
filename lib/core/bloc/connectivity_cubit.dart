import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tdb_shuttle_mobile/core/services/connectivity_service.dart';

class ConnectivityCubit extends Cubit<bool> {
  ConnectivityCubit(this._service) : super(true) {
    _init();
  }

  final ConnectivityService _service;
  StreamSubscription<bool>? _subscription;

  Future<void> _init() async {
    final connected = await _service.isConnected;
    if (!isClosed) {
      emit(connected);
    }
    _subscription = _service.onConnectivityChanged.listen((online) {
      if (!isClosed) {
        emit(online);
      }
    });
  }

  void setSimulatedOnline({required bool isOnline}) {
    emit(isOnline);
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
