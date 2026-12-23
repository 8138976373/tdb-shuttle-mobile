import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';

abstract final class LoggerService {
  static void info(String message, {String tag = 'TDB'}) {
    if (!kReleaseMode) {
      dev.log(message, name: tag);
    }
  }

  static void warning(String message, {String tag = 'TDB'}) {
    if (!kReleaseMode) {
      dev.log('WARN: $message', name: tag);
    }
  }

  static void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String tag = 'TDB',
  }) {
    if (!kReleaseMode) {
      dev.log(message, name: tag, error: error, stackTrace: stackTrace);
    }
  }
}
