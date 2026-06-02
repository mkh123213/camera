import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../audit_log/data/models/audit_log_model.dart';
import '../../../audit_log/data/repos/audit_log_repo.dart';
import '../../../projects/data/models/project_model.dart';
import '../../../projects/data/repos/project_repo.dart';
import '../../data/data_source/camera_server_data_source.dart';
import '../../data/models/camera_model.dart';
import '../../data/repos/camera_repo.dart';

class CamerasState extends Equatable {
  final List<CameraModel> cameras;
  final List<ProjectModel> projects;
  final bool isLoading;
  final bool isSaving;
  final bool serverConnected;
  final Map<String, CameraHealthResult> healthMap;
  final Set<String> recordingCameras;
  final Map<String, String> recordingIds;

  const CamerasState({
    this.cameras = const [],
    this.projects = const [],
    this.isLoading = false,
    this.isSaving = false,
    this.serverConnected = false,
    this.healthMap = const {},
    this.recordingCameras = const {},
    this.recordingIds = const {},
  });

  int get activeCount => cameras.where((c) => c.isActive).length;

  String projectName(String? projectId) =>
      projects.where((p) => p.id == projectId).firstOrNull?.name ?? '';

  bool isRecording(String cameraId) => recordingCameras.contains(cameraId);

  bool isOnline(String? serverCameraId) =>
      serverCameraId != null && (healthMap[serverCameraId]?.online ?? false);

  CamerasState copyWith({
    List<CameraModel>? cameras,
    List<ProjectModel>? projects,
    bool? isLoading,
    bool? isSaving,
    bool? serverConnected,
    Map<String, CameraHealthResult>? healthMap,
    Set<String>? recordingCameras,
    Map<String, String>? recordingIds,
  }) {
    return CamerasState(
      cameras: cameras ?? this.cameras,
      projects: projects ?? this.projects,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      serverConnected: serverConnected ?? this.serverConnected,
      healthMap: healthMap ?? this.healthMap,
      recordingCameras: recordingCameras ?? this.recordingCameras,
      recordingIds: recordingIds ?? this.recordingIds,
    );
  }

  @override
  List<Object?> get props => [
        cameras.length,
        projects.length,
        isLoading,
        isSaving,
        serverConnected,
        healthMap,
        recordingCameras,
        recordingIds,
      ];
}

class CamerasCubit extends Cubit<CamerasState> {
  final CameraRepo _cameraRepo;
  final ProjectRepo _projectRepo;
  final AuditLogRepo _auditLogRepo;

  CamerasCubit(this._cameraRepo, this._projectRepo, this._auditLogRepo)
      : super(const CamerasState());

  Future<void> load() async {
    emit(state.copyWith(isLoading: true));
    final results = await Future.wait([
      _cameraRepo.getAll(),
      _projectRepo.getAll(),
    ]);
    emit(state.copyWith(
      cameras: results[0] as List<CameraModel>,
      projects: results[1] as List<ProjectModel>,
      isLoading: false,
    ));
    checkServerStatus();
  }

  Future<void> checkServerStatus() async {
    try {
      await _cameraRepo.getServerStatus();
      emit(state.copyWith(serverConnected: true));
      await refreshHealth();
    } catch (_) {
      emit(state.copyWith(serverConnected: false));
    }
  }

  Future<void> refreshHealth() async {
    try {
      final results = await _cameraRepo.getAllHealth();
      final map = <String, CameraHealthResult>{};
      for (final r in results) {
        map[r.id] = r;
      }
      emit(state.copyWith(healthMap: map));
    } catch (_) {}
  }

  Future<void> checkHealth(String serverId) async {
    try {
      final result = await _cameraRepo.getHealth(serverId);
      final updated = Map<String, CameraHealthResult>.from(state.healthMap);
      updated[serverId] = result;
      emit(state.copyWith(healthMap: updated));
    } catch (_) {}
  }

  Future<void> startRecording(CameraModel camera) async {
    if (camera.serverCameraId == null) return;
    try {
      final recId = await _cameraRepo.startRecording(camera.serverCameraId!);
      final updatedRecording = Set<String>.from(state.recordingCameras)..add(camera.id);
      final updatedIds = Map<String, String>.from(state.recordingIds);
      if (recId != null) updatedIds[camera.id] = recId;
      emit(state.copyWith(recordingCameras: updatedRecording, recordingIds: updatedIds));
    } catch (_) {}
  }

  Future<void> stopRecording(CameraModel camera) async {
    if (camera.serverCameraId == null) return;
    try {
      await _cameraRepo.stopRecording(
        camera.serverCameraId!,
        recordingId: state.recordingIds[camera.id],
      );
      final updatedRecording = Set<String>.from(state.recordingCameras)..remove(camera.id);
      final updatedIds = Map<String, String>.from(state.recordingIds)..remove(camera.id);
      emit(state.copyWith(recordingCameras: updatedRecording, recordingIds: updatedIds));
    } catch (_) {}
  }

  Future<void> save(CameraModel camera, {String? userEmail, String? userName}) async {
    emit(state.copyWith(isSaving: true));
    if (camera.id.isEmpty) {
      await _cameraRepo.create(camera);
      await _auditLogRepo.create(AuditLogModel(
        id: '',
        actionType: 'camera_added',
        userEmail: userEmail,
        userName: userName,
        entityType: 'Camera',
        entityName: camera.name,
        details: 'Camera "${camera.name}" added',
      ));
    } else {
      await _cameraRepo.update(camera.id, camera.toJson());
    }
    await load();
  }

  Future<void> toggleActive(CameraModel camera) async {
    await _cameraRepo.update(camera.id, {'is_active': !camera.isActive});
    await load();
  }

  Future<void> delete(String id) async {
    final camera = state.cameras.where((c) => c.id == id).firstOrNull;
    await _cameraRepo.delete(id, serverCameraId: camera?.serverCameraId);
    await load();
  }
}
