import '../data_source/camera_remote_data_source.dart';
import '../data_source/camera_server_data_source.dart';
import '../models/camera_model.dart';

class CameraRepo {
  final CameraRemoteDataSource _dataSource;
  final CameraServerDataSource _serverDataSource;

  CameraRepo(this._dataSource, this._serverDataSource);

  Future<List<CameraModel>> getAll() => _dataSource.getAll();

  Future<String> create(CameraModel camera) async {
    final firestoreId = await _dataSource.create(camera);
    if (camera.embedUrl != null && camera.embedUrl!.isNotEmpty) {
      try {
        final serverId = await _serverDataSource.registerCamera(
          camera.name,
          camera.embedUrl!,
        );
        await _dataSource.update(firestoreId, {'server_camera_id': serverId});
      } catch (_) {
        // Server sync is best-effort — camera metadata is still saved
      }
    }
    return firestoreId;
  }

  Future<void> update(String id, Map<String, dynamic> data) =>
      _dataSource.update(id, data);

  Future<void> delete(String id, {String? serverCameraId}) async {
    if (serverCameraId != null) {
      try {
        await _serverDataSource.removeCamera(serverCameraId);
      } catch (_) {}
    }
    await _dataSource.delete(id);
  }

  Future<ServerStatus> getServerStatus() => _serverDataSource.getStatus();

  Future<CameraHealthResult> getHealth(String serverId) =>
      _serverDataSource.getHealth(serverId);

  Future<List<CameraHealthResult>> getAllHealth() =>
      _serverDataSource.getAllHealth();

  Future<String?> startRecording(String serverId) =>
      _serverDataSource.startRecording(serverId);

  Future<void> stopRecording(String serverId, {String? recordingId}) =>
      _serverDataSource.stopRecording(serverId, recordingId: recordingId);
}
