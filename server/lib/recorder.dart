import 'dart:io';

class RecordingSession {
  final String id;
  final String name;
  final String filePath;
  final Process process;
  final DateTime startedAt;

  RecordingSession({
    required this.id,
    required this.name,
    required this.filePath,
    required this.process,
    required this.startedAt,
  });
}

class RecordingInfo {
  final String name;
  final String path;
  final int size;
  final String duration;

  RecordingInfo({
    required this.name,
    required this.path,
    required this.size,
    required this.duration,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'path': path,
        'size': size,
        'duration': duration,
      };
}

class Recorder {
  final String recordingsDir;
  final _active = <String, RecordingSession>{};
  int _counter = 0;

  Recorder(this.recordingsDir);

  Future<String> start(String cameraUrl, String name) async {
    final hasFfmpeg = await _checkFfmpeg();
    if (!hasFfmpeg) {
      throw Exception('FFmpeg not found. Install it: https://ffmpeg.org/download.html');
    }

    final id = '${name}_${_counter++}';
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;
    final fileName = '${name}_$timestamp.mp4';
    final filePath = '$recordingsDir/$fileName';

    final streamUrl = cameraUrl.contains('/video')
        ? cameraUrl
        : '${cameraUrl.endsWith('/') ? cameraUrl : '$cameraUrl/'}video';

    final process = await Process.start('ffmpeg', [
      '-i', streamUrl,
      '-c:v', 'libx264',
      '-preset', 'ultrafast',
      '-tune', 'zerolatency',
      '-movflags', '+faststart',
      '-y',
      filePath,
    ]);

    process.stderr.listen((data) {
      // FFmpeg outputs progress to stderr
    });

    _active[id] = RecordingSession(
      id: id,
      name: name,
      filePath: filePath,
      process: process,
      startedAt: DateTime.now(),
    );

    print('Recording started: $id -> $filePath');
    return id;
  }

  Future<void> stop(String id) async {
    final session = _active[id];
    if (session == null) return;

    // Send 'q' to FFmpeg stdin for graceful stop (finalizes MP4)
    session.process.stdin.writeln('q');
    await session.process.stdin.flush();
    await session.process.stdin.close();

    // Wait for FFmpeg to finish writing
    final exitCode = await session.process.exitCode.timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        session.process.kill();
        return -1;
      },
    );

    _active.remove(id);
    print('Recording stopped: $id (exit: $exitCode) -> ${session.filePath}');
  }

  Future<void> stopAll() async {
    final ids = _active.keys.toList();
    for (final id in ids) {
      await stop(id);
    }
    print('All recordings stopped');
  }

  int get activeCount => _active.length;

  Map<String, RecordingSession> get activeSessions => Map.unmodifiable(_active);

  List<RecordingInfo> listRecordings() {
    final dir = Directory(recordingsDir);
    if (!dir.existsSync()) return [];

    return dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.mp4'))
        .map((f) {
      final name = f.uri.pathSegments.last;
      return RecordingInfo(
        name: name,
        path: f.path,
        size: f.lengthSync(),
        duration: _active.values
                .where((s) => s.filePath == f.path)
                .map((s) =>
                    DateTime.now().difference(s.startedAt).toString().split('.').first)
                .firstOrNull ??
            'completed',
      );
    }).toList();
  }

  Future<bool> _checkFfmpeg() async {
    try {
      final result = await Process.run('ffmpeg', ['-version']);
      return result.exitCode == 0;
    } catch (_) {
      return false;
    }
  }
}
