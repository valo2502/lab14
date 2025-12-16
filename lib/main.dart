import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Needed for MethodChannel
import 'package:image_picker/image_picker.dart'; // Camera package

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Native Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Channel name must match the one in Native code
  static const platform = MethodChannel('com.example.app/date');

  String _nativeDate = 'Date not yet received';
  File? _image;
  final ImagePicker _picker = ImagePicker();

  // Function to call Native Code
  Future<void> _getDateFromNative() async {
    String dateResult;
    try {
      // Invoke the "getDate" method
      final String result = await platform.invokeMethod('getDate');
      dateResult = 'Native Date: $result';
    } on PlatformException catch (e) {
      dateResult = "Failed to get date: '${e.message}'.";
    }

    setState(() {
      _nativeDate = dateResult;
    });
  }

  // Function to take photo
  Future<void> _takePhoto() async {
    try {
      final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
      if (photo != null) {
        setState(() {
          _image = File(photo.path);
        });
      }
    } catch (e) {
      debugPrint('Camera error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter Native & Camera')),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 20),

              // --- Native Code Section ---
              Text(
                _nativeDate,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _getDateFromNative,
                child: const Text('Get Date (Native Code)'),
              ),

              const Divider(height: 40, thickness: 2),

              // --- Camera Section ---
              if (_image != null)
                Container(
                  height: 300,
                  width: 300,
                  decoration: BoxDecoration(border: Border.all(color: Colors.grey)),
                  child: Image.file(_image!, fit: BoxFit.cover),
                )
              else
                Container(
                  height: 300,
                  width: 300,
                  color: Colors.grey[200],
                  child: const Center(child: Text('Photo placeholder')),
                ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: _takePhoto,
                icon: const Icon(Icons.camera_alt),
                label: const Text('Take Photo'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}