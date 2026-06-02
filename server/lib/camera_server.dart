import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';

import 'auth_middleware.dart';
import 'camera_proxy.dart';
import 'camera_registry.dart';
import 'health_checker.dart';
import 'recorder.dart';

class CameraServer {
  final int port;
  final String apiKey;
  final String recordingsDir;
  late final CameraProxy _proxy;
  late final HealthChecker _healthChecker;
  late final Recorder _recorder;
  late final CameraRegistry _registry;
  Timer? _healthTimer;

  CameraServer({
    required this.port,
    required this.apiKey,
    required this.recordingsDir,
  }) {
    _proxy = CameraProxy();
    _healthChecker = HealthChecker();
    _recorder = Recorder(recordingsDir);
    _registry = CameraRegistry('$recordingsDir/cameras.json');
  }

  Future<void> start() async {
    final router = Router()
      ..get('/api/cameras', _listCamerasHandler)
      ..post('/api/cameras', _addCameraHandler)
      ..delete('/api/cameras/<id>', _removeCameraHandler)
      ..get('/api/cameras/<id>/snapshot', _snapshotByIdHandler)
      ..get('/api/cameras/<id>/stream', _streamByIdHandler)
      ..get('/api/cameras/<id>/health', _healthByIdHandler)
      ..post('/api/cameras/<id>/record/start', _recordStartHandler)
      ..post('/api/cameras/<id>/record/stop', _recordStopHandler)
      ..get('/api/proxy/snapshot', _snapshotByUrlHandler)
      ..get('/api/proxy/stream', _streamByUrlHandler)
      ..get('/api/health/all', _healthAllHandler)
      ..get('/api/recordings', _listRecordingsHandler)
      ..get('/api/status', _statusHandler);

    final handler = const Pipeline()
        .addMiddleware(_corsMiddleware())
        .addMiddleware(logRequests())
        .addMiddleware(apiKeyAuth(apiKey))
        .addHandler(router.call);

    final server = await io.serve(handler, InternetAddress.anyIPv4, port);
    _startHealthMonitor();

    print('===========================================');
    print(' BuildTrack Camera Server');
    print(' http://${server.address.host}:${server.port}');
    print(' API Key: $apiKey');
    print(' Cameras: ${_registry.all.length} registered');
    print('===========================================');
  }

  // --- Camera Registry ---

  Response _listCamerasHandler(Request request) {
    return _json({'cameras': _registry.all.map((c) => c.toJson()).toList()});
  }

  Future<Response> _addCameraHandler(Request request) async {
    final body = jsonDecode(await request.readAsString()) as Map<String, dynamic>;
    final name = body['name'] as String?;
    final localUrl = body['local_url'] as String?;
    if (name == null || localUrl == null) {
      return Response(400, body: '{"error":"name and local_url required"}');
    }
    final id = _registry.add(name, localUrl, body['department'] as String?);
    return _json({'id': id, 'message': 'Camera registered'});
  }

  Response _removeCameraHandler(Request request, String id) {
    _registry.remove(id);
    return _json({'message': 'Camera removed'});
  }

  // --- Stream Relay by ID ---

  Future<Response> _snapshotByIdHandler(Request request, String id) async {
    final cam = _registry.get(id);
    if (cam == null) return _notFound();
    return _proxy.proxySnapshot(cam.localUrl);
  }

  Future<Response> _streamByIdHandler(Request request, String id) async {
    final cam = _registry.get(id);
    if (cam == null) return _notFound();
    return _proxy.proxyStream(cam.localUrl);
  }

  Future<Response> _healthByIdHandler(Request request, String id) async {
    final cam = _registry.get(id);
    if (cam == null) return _notFound();
    final r = await _healthChecker.check(cam.localUrl);
    r.online ? _registry.markOnline(id) : _registry.markOffline(id);
    return _json({'id': id, 'name': cam.name, 'online': r.online, 'latency_ms': r.latencyMs});
  }

  // --- Direct Proxy by URL ---

  Future<Response> _snapshotByUrlHandler(Request request) async {
    final url = request.url.queryParameters['url'];
    if (url == null) return Response(400, body: '{"error":"Missing url"}');
    return _proxy.proxySnapshot(url);
  }

  Future<Response> _streamByUrlHandler(Request request) async {
    final url = request.url.queryParameters['url'];
    if (url == null) return Response(400, body: '{"error":"Missing url"}');
    return _proxy.proxyStream(url);
  }

  // --- Recording ---

  Future<Response> _recordStartHandler(Request request, String id) async {
    final cam = _registry.get(id);
    if (cam == null) return _notFound();
    try {
      final recId = await _recorder.start(cam.localUrl, cam.name);
      return _json({'recording': true, 'recording_id': recId});
    } catch (e) {
      return Response(500, body: jsonEncode({'error': '$e'}),
          headers: {'Content-Type': 'application/json'});
    }
  }

  Future<Response> _recordStopHandler(Request request, String id) async {
    final recId = request.url.queryParameters['recording_id'];
    if (recId != null) {
      await _recorder.stop(recId);
    } else {
      await _recorder.stopAll();
    }
    return _json({'recording': false});
  }

  Future<Response> _listRecordingsHandler(Request request) async {
    return _json({'recordings': _recorder.listRecordings().map((r) => r.toJson()).toList()});
  }

  // --- Health Monitor ---

  Future<Response> _healthAllHandler(Request request) async {
    final results = <Map<String, dynamic>>[];
    for (final cam in _registry.all) {
      final r = await _healthChecker.check(cam.localUrl);
      r.online ? _registry.markOnline(cam.id) : _registry.markOffline(cam.id);
      results.add({'id': cam.id, 'name': cam.name, 'online': r.online, 'latency_ms': r.latencyMs});
    }
    return _json({'cameras': results});
  }

  void _startHealthMonitor() {
    _healthTimer = Timer.periodic(const Duration(seconds: 30), (_) async {
      for (final cam in _registry.all) {
        final r = await _healthChecker.check(cam.localUrl);
        r.online ? _registry.markOnline(cam.id) : _registry.markOffline(cam.id);
      }
    });
  }

  // --- Status ---

  Response _statusHandler(Request request) {
    return _json({
      'status': 'running',
      'cameras_total': _registry.all.length,
      'cameras_online': _registry.all.where((c) => c.isOnline).length,
      'active_recordings': _recorder.activeCount,
    });
  }

  // --- Helpers ---

  Response _json(Object data) => Response.ok(
        jsonEncode(data),
        headers: {'Content-Type': 'application/json'},
      );

  Response _notFound() => Response(404,
      body: '{"error":"Camera not found"}',
      headers: {'Content-Type': 'application/json'});

  Middleware _corsMiddleware() {
    return (Handler handler) {
      return (Request request) async {
        if (request.method == 'OPTIONS') return Response.ok('', headers: _corsHeaders);
        final response = await handler(request);
        return response.change(headers: _corsHeaders);
      };
    };
  }

  static const _corsHeaders = {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, DELETE, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type, X-Api-Key',
  };
}
