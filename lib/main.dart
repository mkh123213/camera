import 'package:camera/live_stream.dart';
import 'package:camera/test_camera_screen.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: LiveStreamScreen(cameraUrl: "http://199.188.10.194:8080"),
    );
  }
}
