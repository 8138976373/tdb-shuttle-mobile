import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tdb_shuttle_mobile/core/services/logger_service.dart';

class AppBlocObserver extends BlocObserver {
  const AppBlocObserver();

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    LoggerService.info('${bloc.runtimeType} event: $event', tag: 'BLoC');
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    LoggerService.error(
      '${bloc.runtimeType} error',
      error: error,
      stackTrace: stackTrace,
      tag: 'BLoC',
    );
    super.onError(bloc, error, stackTrace);
  }
}
