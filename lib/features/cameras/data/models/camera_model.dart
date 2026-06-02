import 'package:cloud_firestore/cloud_firestore.dart';

class CameraModel {
  final String id;
  final String name;
  final String? projectId;
  final String? location;
  final String? embedUrl;
  final String cameraType;
  final bool isActive;
  final DateTime? createdDate;
  final String? serverCameraId;

  const CameraModel({
    required this.id,
    required this.name,
    this.projectId,
    this.location,
    this.embedUrl,
    this.cameraType = 'embed',
    this.isActive = true,
    this.createdDate,
    this.serverCameraId,
  });

  factory CameraModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return CameraModel(
      id: doc.id,
      name: data['name'] as String? ?? '',
      projectId: data['project_id'] as String?,
      location: data['location'] as String?,
      embedUrl: data['embed_url'] as String?,
      cameraType: data['camera_type'] as String? ?? 'embed',
      isActive: data['is_active'] as bool? ?? true,
      createdDate: (data['created_date'] as Timestamp?)?.toDate(),
      serverCameraId: data['server_camera_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'project_id': projectId,
        'location': location,
        'embed_url': embedUrl,
        'camera_type': cameraType,
        'is_active': isActive,
        'server_camera_id': serverCameraId,
      };
}
