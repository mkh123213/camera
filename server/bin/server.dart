import 'dart:io';

import 'package:args/args.dart';

import '../lib/camera_server.dart';

void main(List<String> args) async {
  final parser = ArgParser()
    ..addOption('port', abbr: 'p', defaultsTo: '3000')
    ..addOption('api-key', abbr: 'k', defaultsTo: 'buildtrack-secret-key')
    ..addOption('recordings-dir', defaultsTo: 'recordings');

  final result = parser.parse(args);
  final port = int.parse(result['port'] as String);
  final apiKey = result['api-key'] as String;
  final recordingsDir = result['recordings-dir'] as String;

  final dir = Directory(recordingsDir);
  if (!dir.existsSync()) dir.createSync(recursive: true);

  final server = CameraServer(
    port: port,
    apiKey: apiKey,
    recordingsDir: recordingsDir,
  );
  await server.start();
}
