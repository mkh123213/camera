import '../data_source/audit_log_remote_data_source.dart';
import '../models/audit_log_model.dart';

class AuditLogRepo {
  final AuditLogRemoteDataSource _dataSource;

  AuditLogRepo(this._dataSource);

  Future<List<AuditLogModel>> getAll({int limit = 200}) =>
      _dataSource.getAll(limit: limit);

  Future<void> create(AuditLogModel log) => _dataSource.create(log);
}
