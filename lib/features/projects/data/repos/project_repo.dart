import '../data_source/project_remote_data_source.dart';
import '../models/project_model.dart';

class ProjectRepo {
  final ProjectRemoteDataSource _dataSource;

  ProjectRepo(this._dataSource);

  Future<List<ProjectModel>> getAll() => _dataSource.getAll();

  Future<ProjectModel?> getById(String id) => _dataSource.getById(id);

  Future<String> create(ProjectModel project) => _dataSource.create(project);

  Future<void> update(String id, Map<String, dynamic> data) =>
      _dataSource.update(id, data);

  Future<void> delete(String id) => _dataSource.delete(id);
}
