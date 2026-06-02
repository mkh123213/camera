import 'package:http/http.dart' as http;

class HealthResult {
  final bool online;
  final int latencyMs;
  final DateTime timestamp;

  HealthResult({
    required this.online,
    required this.latencyMs,
    required this.timestamp,
  });
}

class HealthChecker {
  final _client = http.Client();

  Future<HealthResult> check(String cameraUrl) async {
    final stopwatch = Stopwatch()..start();
    try {
      final snapshotUrl = cameraUrl.endsWith('/')
          ? '${cameraUrl}shot.jpg'
          : '$cameraUrl/shot.jpg';

      final response = await _client
          .head(Uri.parse(snapshotUrl))
          .timeout(const Duration(seconds: 5));

      stopwatch.stop();
      return HealthResult(
        online: response.statusCode == 200,
        latencyMs: stopwatch.elapsedMilliseconds,
        timestamp: DateTime.now(),
      );
    } catch (_) {
      stopwatch.stop();
      return HealthResult(
        online: false,
        latencyMs: stopwatch.elapsedMilliseconds,
        timestamp: DateTime.now(),
      );
    }
  }
}
