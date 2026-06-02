import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:shelf/shelf.dart';

class CameraProxy {
  final _client = http.Client();

  Future<Response> proxySnapshot(String cameraUrl) async {
    try {
      final snapshotUrl = _buildSnapshotUrl(cameraUrl);
      final response = await _client
          .get(Uri.parse(snapshotUrl))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        return Response(502,
            body: '{"error": "Camera returned ${response.statusCode}"}');
      }

      return Response.ok(
        response.bodyBytes,
        headers: {
          'Content-Type': response.headers['content-type'] ?? 'image/jpeg',
          'Cache-Control': 'no-cache, no-store',
        },
      );
    } catch (e) {
      return Response(502, body: '{"error": "Cannot reach camera: $e"}');
    }
  }

  Future<Response> proxyStream(String cameraUrl) async {
    try {
      final streamUrl = _buildStreamUrl(cameraUrl);
      final request = http.Request('GET', Uri.parse(streamUrl));
      final streamed =
          await _client.send(request).timeout(const Duration(seconds: 10));

      if (streamed.statusCode != 200) {
        return Response(502,
            body: '{"error": "Camera returned ${streamed.statusCode}"}');
      }

      return Response.ok(
        streamed.stream,
        headers: {
          'Content-Type': streamed.headers['content-type'] ??
              'multipart/x-mixed-replace; boundary=--BoundaryString',
          'Cache-Control': 'no-cache',
          'Connection': 'keep-alive',
        },
      );
    } catch (e) {
      return Response(502, body: '{"error": "Cannot reach camera: $e"}');
    }
  }

  Future<Uint8List?> fetchSnapshot(String cameraUrl) async {
    try {
      final snapshotUrl = _buildSnapshotUrl(cameraUrl);
      final response = await _client
          .get(Uri.parse(snapshotUrl))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) return response.bodyBytes;
      return null;
    } catch (_) {
      return null;
    }
  }

  String _buildSnapshotUrl(String baseUrl) {
    final uri = Uri.parse(baseUrl);
    if (uri.path.contains('shot.jpg')) return baseUrl;
    final base = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
    return '${base}shot.jpg';
  }

  String _buildStreamUrl(String baseUrl) {
    final uri = Uri.parse(baseUrl);
    if (uri.path.contains('video')) return baseUrl;
    final base = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
    return '${base}video';
  }
}
