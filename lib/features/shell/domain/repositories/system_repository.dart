import 'package:tdb_shuttle_mobile/core/errors/result.dart';
import 'package:tdb_shuttle_mobile/features/shell/domain/entities/system_health.dart';

abstract interface class SystemRepository {
  Future<Result<SystemHealth>> ping();
}
