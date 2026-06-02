// lib/screens/test_camera.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:typed_data';

class TestCameraScreen extends StatefulWidget {
  @override
  State<TestCameraScreen> createState() => _TestCameraScreenState();
}

class _TestCameraScreenState extends State<TestCameraScreen> {
  // ⚠️ غير هذا العنوان بالـ IP الذي ظهر لك
  static const String CAMERA_URL = "http://199.188.10.194:8080";

  Uint8List? _image;
  bool _isLoading = false;

  Future<void> _getSnapshot() async {
    setState(() => _isLoading = true);

    try {
      final response = await http
          .get(Uri.parse('$CAMERA_URL/shot.jpg'))
          .timeout(Duration(seconds: 5));

      if (response.statusCode == 200) {
        setState(() {
          _image = response.bodyBytes;
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✓ تم الحصول على الصورة!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('✗ خطأ: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('اختبار الكاميرا 📱'),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // معلومات الاتصال
            Padding(
              padding: EdgeInsets.all(16),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue),
                ),
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '📡 عنوان الكاميرا:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      CAMERA_URL,
                      style: TextStyle(
                        color: Colors.blue,
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text('✓ متصل', style: TextStyle(color: Colors.green)),
                  ],
                ),
              ),
            ),

            // عرض الصورة
            if (_image != null)
              Padding(
                padding: EdgeInsets.all(16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(_image!),
                ),
              )
            else
              Padding(
                padding: EdgeInsets.all(16),
                child: Container(
                  height: 300,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image, size: 48, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('لم تُؤخذ صورة بعد'),
                      ],
                    ),
                  ),
                ),
              ),

            // الزر
            Padding(
              padding: EdgeInsets.all(16),
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _getSnapshot,
                icon: Icon(Icons.camera),
                label: Text(_isLoading ? 'جاري...' : 'التقط صورة من الكاميرا'),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
