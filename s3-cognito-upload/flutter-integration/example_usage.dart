import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'amplify_s3_service.dart';

/// Example Flutter app using Amplify S3 Service
/// 
/// pubspec.yaml dependencies:
/// ```yaml
/// dependencies:
///   flutter:
///     sdk: flutter
///   amplify_flutter: ^1.6.0
///   amplify_auth_cognito: ^1.6.0
///   amplify_storage_s3: ^1.6.0
///   image_picker: ^1.0.4
/// ```

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Amplify
  await AmplifyS3Service.initialize();
  
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'S3 Image Upload',
      home: ImageUploadScreen(),
    );
  }
}

class ImageUploadScreen extends StatefulWidget {
  @override
  _ImageUploadScreenState createState() => _ImageUploadScreenState();
}

class _ImageUploadScreenState extends State<ImageUploadScreen> {
  final ImagePicker _picker = ImagePicker();
  String? _uploadedUrl;
  bool _isUploading = false;

  Future<void> _pickAndUpload() async {
    // Pick image
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1080,
      imageQuality: 85,
    );

    if (image == null) return;

    setState(() => _isUploading = true);

    // Upload
    final result = await AmplifyS3Service.uploadImage(File(image.path));

    setState(() {
      _isUploading = false;
      if (result.success) {
        _uploadedUrl = result.url;
      }
    });

    // Show result
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('S3 Image Upload')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isUploading)
              CircularProgressIndicator()
            else if (_uploadedUrl != null)
              Column(
                children: [
                  Image.network(_uploadedUrl!, height: 200),
                  SizedBox(height: 16),
                  Text('Uploaded successfully!'),
                ],
              )
            else
              Text('No image uploaded'),
            
            SizedBox(height: 32),
            
            ElevatedButton(
              onPressed: _isUploading ? null : _pickAndUpload,
              child: Text('Pick & Upload Image'),
            ),
          ],
        ),
      ),
    );
  }
}
