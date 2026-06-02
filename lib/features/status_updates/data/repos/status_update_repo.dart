import '../data_source/status_update_remote_data_source.dart';
import '../models/status_update_model.dart';

class StatusUpdateRepo {
  final StatusUpdateRemoteDataSource _dataSource;

  StatusUpdateRepo(this._dataSource);

  Future<List<StatusUpdateModel>> getAll({int limit = 200}) =>
      _dataSource.getAll(limit: limit);

  Future<List<StatusUpdateModel>> getByApartmentId(
    String apartmentId, {
    String? approvalStatus,
  }) =>
      _dataSource.getByApartmentId(apartmentId,
          approvalStatus: approvalStatus);

  Future<List<StatusUpdateModel>> getRecent({int limit = 10}) =>
      _dataSource.getRecent(limit: limit);

  Future<String> create(StatusUpdateModel update) =>
      _dataSource.create(update);

  Future<void> update(String id, Map<String, dynamic> data) =>
      _dataSource.update(id, data);
}
