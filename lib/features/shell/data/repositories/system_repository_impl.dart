import 'package:tdb_shuttle_mobile/core/errors/result.dart';
import 'package:tdb_shuttle_mobile/core/network/base_repository.dart';
import 'package:tdb_shuttle_mobile/features/shell/data/datasources/system_mock_data_source.dart';
import 'package:tdb_shuttle_mobile/features/shell/domain/entities/system_health.dart';
import 'package:tdb_shuttle_mobile/features/shell/domain/repositories/system_repository.dart';

class SystemRepositoryImpl extends BaseRepository implements SystemRepository {
  const SystemRepositoryImpl(this._dataSource);

  final SystemMockDataSource _dataSource;

  @override
  Future<Result<SystemHealth>> ping() => guard(_dataSource.ping);
}
