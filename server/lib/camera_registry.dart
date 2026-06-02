import 'dart:convert';
import 'dart:io';

class RegisteredCamera {
  final String id;
  String name;
  String localUrl;
  String? department;
  bool isOnline;
  DateTime lastSeen;

  RegisteredCamera({
    required this.id,
    required this.name,
    required this.localUrl,
    this.department,
    this.isOnline = false,
    DateTime? lastSeen,
  }) : lastSeen = lastSeen ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'local_url': localUrl,
        'department': department,
        'is_online': isOnline,
        'last_seen': lastSeen.toIso8601String(),
      };

  factory RegisteredCamera.fromJson(Map<String, dynamic> json) =>
      RegisteredCamera(
        id: json['id'] as String,
        name: json['name'] as String,
        localUrl: json['local_url'] as String,
        department: json['department'] as String?,
        isOnline: json['is_online'] as bool? ?? false,
        lastSeen: json['last_seen'] != null
            ? DateTime.parse(json['last_seen'] as String)
            : null,
      );
}

class CameraRegistry {
  final String _filePath;
  final Map<String, RegisteredCamera> _cameras = {};

  CameraRegistry(this._filePath) {
    _load();
  }

  List<RegisteredCamera> get all => _cameras.values.toList();

  RegisteredCamera? get(String id) => _cameras[id];

  String add(String name, String localUrl, String? department) {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    _cameras[id] = RegisteredCamera(
      id: id,
      name: name,
      localUrl: localUrl,
      department: department,
    );
    _save();
    return id;
  }

  void update(String id, {String? name, String? localUrl, String? department}) {
    final cam = _cameras[id];
    if (cam == null) return;
    if (name != null) cam.name = name;
    if (localUrl != null) cam.localUrl = localUrl;
    if (department != null) cam.department = department;
    _save();
  }

  void remove(String id) {
    _cameras.remove(id);
    _save();
  }

  void markOnline(String id) {
    final cam = _cameras[id];
    if (cam == null) return;
    cam.isOnline = true;
    cam.lastSeen = DateTime.now();
  }

  void markOffline(String id) {
    _cameras[id]?.isOnline = false;
  }

  void _load() {
    final file = File(_filePath);
    if (!file.existsSync()) return;
    try {
      final list = jsonDecode(file.readAsStringSync()) as List;
      for (final item in list) {
        final cam = RegisteredCamera.fromJson(item as Map<String, dynamic>);
        _cameras[cam.id] = cam;
      }
    } catch (_) {}
  }

  void _save() {
    final file = File(_filePath);
    file.writeAsStringSync(
      const JsonEncoder.withIndent('  ')
          .convert(_cameras.values.map((c) => c.toJson()).toList()),
    );
  }
}
