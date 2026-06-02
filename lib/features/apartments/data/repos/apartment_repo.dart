import '../data_source/apartment_remote_data_source.dart';
import '../models/apartment_model.dart';

class ApartmentRepo {
  final ApartmentRemoteDataSource _dataSource;

  ApartmentRepo(this._dataSource);

  Future<List<ApartmentModel>> getAll() => _dataSource.getAll();

  Future<List<ApartmentModel>> getByProjectId(String projectId) =>
      _dataSource.getByProjectId(projectId);

  Future<List<ApartmentModel>> getByOwnerEmail(String email) =>
      _dataSource.getByOwnerEmail(email);

  Future<ApartmentModel?> getById(String id) => _dataSource.getById(id);

  Future<String> create(ApartmentModel apartment) =>
      _dataSource.create(apartment);

  Future<void> update(String id, Map<String, dynamic> data) =>
      _dataSource.update(id, data);

  Future<void> delete(String id) => _dataSource.delete(id);
}
