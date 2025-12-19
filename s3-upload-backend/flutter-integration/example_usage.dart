import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'image_upload_service.dart';

/// Example usage of ImageUploadService
/// 
/// Add these dependencies to pubspec.yaml:
/// dependencies:
///   http: ^1.1.0
///   image_picker: ^1.0.4

class ExampleImageUpload {
  final ImagePicker _picker = ImagePicker();

  /// Pick and upload image from gallery
  Future<void> pickAndUploadImage() async {
    // Pick image
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1080,
      imageQuality: 85,
    );

    if (image == null) {
      print('No image selected');
      return;
    }

    // Upload
    final file = File(image.path);
    final result = await ImageUploadService.uploadImage(file);

    if (result.success) {
      print('Image uploaded successfully!');
      print('S3 Key: ${result.key}');
      
      // Get download URL if needed
      final downloadUrl = await ImageUploadService.getDownloadUrl(result.key!);
      print('Download URL: $downloadUrl');
    } else {
      print('Upload failed: ${result.message}');
    }
  }

  /// Take photo and upload
  Future<void> takePhotoAndUpload() async {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1920,
      maxHeight: 1080,
      imageQuality: 85,
    );

    if (photo == null) {
      print('No photo taken');
      return;
    }

    final file = File(photo.path);
    final result = await ImageUploadService.uploadImage(file);

    if (result.success) {
      print('Photo uploaded! Key: ${result.key}');
    } else {
      print('Upload failed: ${result.message}');
    }
  }
}
