import 'dart:math';

import 'package:tdb_shuttle_mobile/api/mock_api_exception.dart';
import 'package:tdb_shuttle_mobile/api/mock_network_config.dart';

/// Simulates real-world network latency (200–1500ms by default) and
/// transient mobile network failures.
class MockNetworkSimulator {
  MockNetworkSimulator({
    this.config = const MockNetworkConfig(),
    Random? random,
  }) : _random = random ?? Random();

  MockNetworkConfig config;
  final Random _random;
  MockApiException Function(int latencyMs)? nextForcedFailure;

  /// Computes a random delay in `[minDelayMs, maxDelayMs]` (default 200–1500ms),
  /// awaits it, and throws a [MockApiException] when offline or when a random
  /// transient failure triggers.
  ///
  /// Returns the actual elapsed simulated latency in milliseconds.
  Future<int> simulateLatencyAndReliability({
    bool canFailRandomly = true,
  }) async {
    final span = config.maxDelayMs - config.minDelayMs;
    final delayMs =
        config.minDelayMs + (span > 0 ? _random.nextInt(span + 1) : 0);

    await Future<void>.delayed(Duration(milliseconds: delayMs));

    if (config.isOffline) {
      throw MockApiException.offline(latencyMs: delayMs);
    }

    final forced = nextForcedFailure;
    if (forced != null) {
      nextForcedFailure = null;
      throw forced(delayMs);
    }

    if (canFailRandomly &&
        config.failureRate > 0 &&
        _random.nextDouble() < config.failureRate) {
      throw _pickRandomTransientFailure(delayMs);
    }

    return delayMs;
  }

  MockApiException _pickRandomTransientFailure(int latencyMs) {
    final bucket = _random.nextInt(4);
    return switch (bucket) {
      0 => MockApiException.timeout(latencyMs: latencyMs),
      1 => MockApiException.connectionReset(latencyMs: latencyMs),
      2 => MockApiException.serviceUnavailable(latencyMs: latencyMs),
      _ => MockApiException.serverError(latencyMs: latencyMs),
    };
  }
}
