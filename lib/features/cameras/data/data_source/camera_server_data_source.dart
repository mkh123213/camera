import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/constants/server_config.dart';

class CameraHealthResult {
  final String id;
  final String name;
  final bool online;
  final int latencyMs;

  const CameraHealthResult({
    required this.id,
    required this.name,
    required this.online,
    required this.latencyMs,
  });

  factory CameraHealthResult.fromJson(Map<String, dynamic> json) {
    return CameraHealthResult(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      online: json['online'] as bool? ?? false,
      latencyMs: json['latency_ms'] as int? ?? 0,
    );
  }
}

class ServerStatus {
  final String status;
  final int camerasTotal;
  final int camerasOnline;
  final int activeRecordings;

  const ServerStatus({
    required this.status,
    required this.camerasTotal,
    required this.camerasOnline,
    required this.activeRecordings,
  });

  factory ServerStatus.fromJson(Map<String, dynamic> json) {
    return ServerStatus(
      status: json['status'] as String? ?? 'unknown',
      camerasTotal: json['cameras_total'] as int? ?? 0,
      camerasOnline: json['cameras_online'] as int? ?? 0,
      activeRecordings: json['active_recordings'] as int? ?? 0,
    );
  }
}

class CameraServerDataSource {
  final http.Client _client;

  CameraServerDataSource(this._client);

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'X-Api-Key': ServerConfig.apiKey,
      };

  Uri _uri(String path) => Uri.parse('${ServerConfig.cameraServerUrl}$path');

  Future<ServerStatus> getStatus() async {
    final response = await _client.get(_uri('/api/status'), headers: _headers);
    _assertOk(response);
    return ServerStatus.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<String> registerCamera(String name, String streamUrl, {String? department}) async {
    final response = await _client.post(
      _uri('/api/cameras'),
      headers: _headers,
      body: jsonEncode({
        'name': name,
        'streamUrl': streamUrl,
        ?'department': department,
      }),
    );
    _assertOk(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['id'] as String;
  }

  Future<void> removeCamera(String serverId) async {
    final response = await _client.delete(
      _uri('/api/cameras/$serverId'),
      headers: _headers,
    );
    _assertOk(response);
  }

  Future<CameraHealthResult> getHealth(String serverId) async {
    final response = await _client.get(
      _uri('/api/cameras/$serverId/health'),
      headers: _headers,
    );
    _assertOk(response);
    return CameraHealthResult.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<String?> startRecording(String serverId) async {
    final response = await _client.post(
      _uri('/api/cameras/$serverId/record/start'),
      headers: _headers,
    );
    _assertOk(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['recording_id'] as String?;
  }

  Future<void> stopRecording(String serverId, {String? recordingId}) async {
    var path = '/api/cameras/$serverId/record/stop';
    if (recordingId != null) path += '?recording_id=$recordingId';
    final response = await _client.post(_uri(path), headers: _headers);
    _assertOk(response);
  }

  Future<List<CameraHealthResult>> getAllHealth() async {
    final response = await _client.get(_uri('/api/health/all'), headers: _headers);
    _assertOk(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final cameras = data['cameras'] as List<dynamic>? ?? [];
    return cameras
        .map((c) => CameraHealthResult.fromJson(c as Map<String, dynamic>))
        .toList();
  }

  void _assertOk(http.Response response) {
    if (response.statusCode >= 400) {
      throw ServerException(response.statusCode, response.body);
    }
  }
}

class ServerException implements Exception {
  final int statusCode;
  final String body;

  const ServerException(this.statusCode, this.body);

  @override
  String toString() => 'ServerException($statusCode): $body';
}
