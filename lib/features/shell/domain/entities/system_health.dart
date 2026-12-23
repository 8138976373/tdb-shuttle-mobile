import 'package:equatable/equatable.dart';

class SystemHealth extends Equatable {
  const SystemHealth({
    required this.status,
    required this.latencyMs,
    required this.timestamp,
  });

  final String status;
  final int latencyMs;
  final DateTime timestamp;

  @override
  List<Object?> get props => <Object?>[status, latencyMs, timestamp];
}
