import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:tdb_shuttle_mobile/core/constants/app_constants.dart';

class Debouncer {
  Debouncer({this.delay = AppConstants.searchDebounce});

  final Duration delay;
  Timer? _timer;

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  void dispose() => cancel();
}
