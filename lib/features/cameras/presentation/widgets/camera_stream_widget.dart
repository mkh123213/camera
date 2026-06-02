import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/server_config.dart';

class CameraStreamWidget extends StatefulWidget {
  final String cameraUrl;
  final String? serverCameraId;
  final bool isActive;

  const CameraStreamWidget({
    super.key,
    required this.cameraUrl,
    this.serverCameraId,
    this.isActive = true,
  });

  @override
  State<CameraStreamWidget> createState() => _CameraStreamWidgetState();
}

class _CameraStreamWidgetState extends State<CameraStreamWidget> {
  Uint8List? _currentFrame;
  bool _hasError = false;
  bool _isConnecting = true;
  HttpClient? _client;
  StreamSubscription? _subscription;

  String get _streamUrl {
    if (widget.serverCameraId != null) {
      return '${ServerConfig.cameraServerUrl}/api/cameras/${widget.serverCameraId}/stream?api_key=${ServerConfig.apiKey}';
    }
    final base = widget.cameraUrl;
    if (base.contains('/video')) return base;
    return '${base.endsWith('/') ? base : '$base/'}video';
  }

  @override
  void initState() {
    super.initState();
    if (widget.isActive) _connect();
  }

  @override
  void didUpdateWidget(CameraStreamWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.cameraUrl != oldWidget.cameraUrl ||
        widget.serverCameraId != oldWidget.serverCameraId ||
        widget.isActive != oldWidget.isActive) {
      _disconnect();
      if (widget.isActive) _connect();
    }
  }

  @override
  void dispose() {
    _disconnect();
    super.dispose();
  }

  void _connect() {
    _client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    setState(() { _isConnecting = true; _hasError = false; });
    _startMjpegStream();
  }

  void _disconnect() {
    _subscription?.cancel();
    _subscription = null;
    _client?.close(force: true);
    _client = null;
  }

  Future<void> _startMjpegStream() async {
    try {
      final request = await _client!.getUrl(Uri.parse(_streamUrl));
      request.headers.set('X-Api-Key', ServerConfig.apiKey);
      final response = await request.close();

      if (response.statusCode != 200) {
        if (mounted) setState(() { _hasError = true; _isConnecting = false; });
        _retryAfterDelay();
        return;
      }

      if (mounted) setState(() => _isConnecting = false);

      final buffer = BytesBuilder(copy: false);
      bool foundStart = false;

      _subscription = response.listen(
        (chunk) {
          for (int i = 0; i < chunk.length; i++) {
            if (i < chunk.length - 1 && chunk[i] == 0xFF && chunk[i + 1] == 0xD8) {
              buffer.clear();
              foundStart = true;
            }
            if (foundStart) buffer.addByte(chunk[i]);
            if (foundStart && i > 0 && chunk[i - 1] == 0xFF && chunk[i] == 0xD9) {
              final frame = buffer.takeBytes();
              if (mounted) setState(() => _currentFrame = Uint8List.fromList(frame));
              foundStart = false;
            }
          }
        },
        onError: (_) {
          if (mounted) setState(() => _hasError = true);
          _retryAfterDelay();
        },
        onDone: () {
          if (mounted && widget.isActive) _retryAfterDelay();
        },
        cancelOnError: true,
      );
    } catch (_) {
      if (mounted) setState(() { _hasError = true; _isConnecting = false; });
      _retryAfterDelay();
    }
  }

  void _retryAfterDelay() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && widget.isActive) {
        _disconnect();
        _connect();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isActive) return _statusView(context, Icons.videocam_off, 'camera_offline'.tr(), Colors.grey);
    if (_isConnecting) return _loadingView(context);
    if (_hasError && _currentFrame == null) {
      return _statusView(context, Icons.signal_wifi_off, 'camera_offline'.tr(), Colors.orange);
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        if (_currentFrame != null)
          Image.memory(_currentFrame!, fit: BoxFit.cover, gaplessPlayback: true),
        Positioned(
          top: 8, left: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _hasError ? Colors.orange : Colors.red,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 6, height: 6,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                const SizedBox(width: 4),
                Text(_hasError ? 'RECONNECTING' : 'live'.tr(),
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _loadingView(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))),
    );
  }

  Widget _statusView(BuildContext context, IconData icon, String label, Color color) {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
