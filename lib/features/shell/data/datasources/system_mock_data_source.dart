import 'package:tdb_shuttle_mobile/api/api.dart';
import 'package:tdb_shuttle_mobile/features/shell/domain/entities/system_health.dart';

abstract interface class SystemMockDataSource {
  Future<SystemHealth> ping();
}

class SystemMockDataSourceImpl implements SystemMockDataSource {
  const SystemMockDataSourceImpl(this._mockApi);

  final MockApi _mockApi;

  @override
  Future<SystemHealth> ping() async {
    final response = await _mockApi.ping();
    final data = response.data;
    return SystemHealth(
      status: data['status']?.toString() ?? 'healthy',
      latencyMs: response.latencyMs,
      timestamp:
          DateTime.tryParse(data['timestamp']?.toString() ?? '') ??
          DateTime.now().toUtc(),
    );
  }
}
