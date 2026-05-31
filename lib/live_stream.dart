// أضف هذا لـ lib/screens/live_stream.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:typed_data';

class LiveStreamScreen extends StatefulWidget {
  final String cameraUrl;

  const LiveStreamScreen({required this.cameraUrl});

  @override
  State<LiveStreamScreen> createState() => _LiveStreamScreenState();
}

class _LiveStreamScreenState extends State<LiveStreamScreen> {
  late Stream<Uint8List> _liveStream;

  @override
  void initState() {
    super.initState();
    _liveStream = _getLiveStream();
  }

  Stream<Uint8List> _getLiveStream() async* {
    while (true) {
      try {
        final response = await http
            .get(Uri.parse('${widget.cameraUrl}/shot.jpg'))
            .timeout(Duration(seconds: 3));

        if (response.statusCode == 200) {
          yield response.bodyBytes;
        }
      } catch (e) {
        print('Error: $e');
      }

      // تحديث الصورة كل 333 ميلي ثانية (3 صور بالثانية)
      await Future.delayed(Duration(milliseconds: 333));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('🎥 بث مباشر')),
      body: StreamBuilder<Uint8List>(
        stream: _liveStream,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return Image.memory(snapshot.data!, fit: BoxFit.cover);
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, size: 48, color: Colors.red),
                  SizedBox(height: 16),
                  Text('خطأ في الاتصال'),
                ],
              ),
            );
          }

          return Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
