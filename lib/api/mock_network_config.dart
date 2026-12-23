class MockNetworkConfig {
  const MockNetworkConfig({
    this.minDelayMs = 200,
    this.maxDelayMs = 1500,
    this.failureRate = 0.15,
    this.isOffline = false,
  }) : assert(minDelayMs >= 0, 'minDelayMs must be non-negative'),
       assert(maxDelayMs >= minDelayMs, 'maxDelayMs must be >= minDelayMs'),
       assert(
         failureRate >= 0.0 && failureRate <= 1.0,
         'failureRate must be between 0.0 and 1.0',
       );

  /// Minimum simulated network latency in milliseconds (default: 200ms).
  final int minDelayMs;

  /// Maximum simulated network latency in milliseconds (default: 1500ms).
  final int maxDelayMs;

  /// Probability (0.0 to 1.0) that a request fails with a transient network
  /// or 5xx error to simulate an unreliable mobile network.
  final double failureRate;

  /// When true, every request fails with an offline network error after delay.
  final bool isOffline;

  MockNetworkConfig copyWith({
    int? minDelayMs,
    int? maxDelayMs,
    double? failureRate,
    bool? isOffline,
  }) {
    return MockNetworkConfig(
      minDelayMs: minDelayMs ?? this.minDelayMs,
      maxDelayMs: maxDelayMs ?? this.maxDelayMs,
      failureRate: failureRate ?? this.failureRate,
      isOffline: isOffline ?? this.isOffline,
    );
  }
}
