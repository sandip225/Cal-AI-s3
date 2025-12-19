import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

/// Service class for uploading images to S3 via pre-signed URLs
/// 
/// Share this file with the Flutter developer
class ImageUploadService {
  // TODO: Replace with your API Gateway endpoint from Terraform output
  static const String _apiEndpoint = 'YOUR_API_GATEWAY_ENDPOINT/upload';

  /// Upload an image file to S3
  /// 
  /// Returns the S3 key of the uploaded file on success
  static Future<UploadResult> uploadImage(File imageFile) async {
    try {
      // Get file info
      final fileName = imageFile.path.split('/').last;
      final contentType = _getContentType(fileName);

      // Step 1: Get pre-signed URL from your API
      final presignedResponse = await http.post(
        Uri.parse(_apiEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'fileName': fileName,
          'contentType': contentType,
          'action': 'upload',
        }),
      );

      if (presignedResponse.statusCode != 200) {
        throw Exception('Failed to get upload URL: ${presignedResponse.body}');
      }

      final presignedData = jsonDecode(presignedResponse.body);
      final uploadUrl = presignedData['uploadUrl'];
      final key = presignedData['key'];

      // Step 2: Upload file directly to S3
      final fileBytes = await imageFile.readAsBytes();
      
      final uploadResponse = await http.put(
        Uri.parse(uploadUrl),
        headers: {
          'Content-Type': contentType,
          'Content-Length': fileBytes.length.toString(),
        },
        body: fileBytes,
      );

      if (uploadResponse.statusCode != 200) {
        throw Exception('Failed to upload to S3: ${uploadResponse.statusCode}');
      }

      return UploadResult(
        success: true,
        key: key,
        message: 'Upload successful',
      );

    } catch (e) {
      return UploadResult(
        success: false,
        key: null,
        message: 'Upload failed: $e',
      );
    }
  }

  /// Get download URL for an uploaded image
  static Future<String?> getDownloadUrl(String key) async {
    try {
      final response = await http.post(
        Uri.parse(_apiEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'fileName': key,
          'contentType': 'image/jpeg',
          'action': 'download',
          'key': key,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['downloadUrl'];
      }
      return null;
    } catch (e) {
      print('Error getting download URL: $e');
      return null;
    }
  }

  /// Determine content type from file extension
  static String _getContentType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }
}

/// Result class for upload operations
class UploadResult {
  final bool success;
  final String? key;
  final String message;

  UploadResult({
    required this.success,
    required this.key,
    required this.message,
  });
}
