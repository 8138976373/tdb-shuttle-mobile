import 'package:tdb_shuttle_mobile/core/errors/result.dart';
import 'package:tdb_shuttle_mobile/core/usecases/usecase.dart';
import 'package:tdb_shuttle_mobile/features/shell/domain/entities/system_health.dart';
import 'package:tdb_shuttle_mobile/features/shell/domain/repositories/system_repository.dart';

class PingMockApiUseCase implements UseCase<SystemHealth, NoParams> {
  const PingMockApiUseCase(this._repository);

  final SystemRepository _repository;

  @override
  Future<Result<SystemHealth>> call(NoParams params) => _repository.ping();
}
