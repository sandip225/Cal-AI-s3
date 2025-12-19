import 'dart:io';
import 'package:aws_s3_api/s3-2006-03-01.dart';
import 'package:aws_cognito_identity_api/cognito-identity-2014-06-30.dart';
import 'package:aws_signature_v4/aws_signature_v4.dart';

/// S3 Upload Service using Cognito Identity Pool
/// 
/// This service allows Flutter apps to upload directly to S3
/// without a backend server, using Cognito for temporary credentials.
class S3UploadService {
  // TODO: Replace with your values from Terraform output
  static const String _region = 'ap-south-1';
  static const String _identityPoolId = 'YOUR_IDENTITY_POOL_ID';
  static const String _bucketName = 'YOUR_BUCKET_NAME';

  S3? _s3Client;
  AwsClientCredentials? _credentials;
  DateTime? _credentialsExpiry;

  /// Get or refresh AWS credentials from Cognito
  Future<AwsClientCredentials> _getCredentials() async {
    // Return cached credentials if still valid
    if (_credentials != null && 
        _credentialsExpiry != null && 
        DateTime.now().isBefore(_credentialsExpiry!.subtract(Duration(minutes: 5)))) {
      return _credentials!;
    }

    // Get new credentials from Cognito
    final cognitoIdentity = CognitoIdentity(region: _region);
    
    // Get identity ID
    final identityResponse = await cognitoIdentity.getId(
      identityPoolId: _identityPoolId,
    );
    
    final identityId = identityResponse.identityId;
    if (identityId == null) {
      throw Exception('Failed to get Cognito identity');
    }

    // Get credentials for identity
    final credentialsResponse = await cognitoIdentity.getCredentialsForIdentity(
      identityId: identityId,
    );

    final creds = credentialsResponse.credentials;
    if (creds == null) {
      throw Exception('Failed to get credentials');
    }

    _credentials = AwsClientCredentials(
      accessKey: creds.accessKeyId!,
      secretKey: creds.secretKey!,
      sessionToken: creds.sessionToken,
    );
    _credentialsExpiry = creds.expiration;

    return _credentials!;
  }

  /// Get S3 client with current credentials
  Future<S3> _getS3Client() async {
    final credentials = await _getCredentials();
    _s3Client = S3(region: _region, credentials: credentials);
    return _s3Client!;
  }

  /// Upload an image file to S3
  Future<UploadResult> uploadImage(File imageFile) async {
    try {
      final s3 = await _getS3Client();
      
      // Generate unique key
      final fileName = imageFile.path.split('/').last;
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = fileName.split('.').last;
      final key = 'uploads/$timestamp-${_generateId()}.$extension';

      // Read file
      final bytes = await imageFile.readAsBytes();
      
      // Upload to S3
      await s3.putObject(
        bucket: _bucketName,
        key: key,
        body: bytes,
        contentType: _getContentType(fileName),
      );

      // Generate public URL
      final url = 'https://$_bucketName.s3.$_region.amazonaws.com/$key';

      return UploadResult(
        success: true,
        key: key,
        url: url,
        message: 'Upload successful',
      );

    } catch (e) {
      return UploadResult(
        success: false,
        key: null,
        url: null,
        message: 'Upload failed: $e',
      );
    }
  }

  /// Delete an image from S3
  Future<bool> deleteImage(String key) async {
    try {
      final s3 = await _getS3Client();
      await s3.deleteObject(bucket: _bucketName, key: key);
      return true;
    } catch (e) {
      print('Delete failed: $e');
      return false;
    }
  }

  /// List all uploaded images
  Future<List<String>> listImages() async {
    try {
      final s3 = await _getS3Client();
      final response = await s3.listObjectsV2(
        bucket: _bucketName,
        prefix: 'uploads/',
      );
      
      return response.contents
          ?.map((obj) => obj.key ?? '')
          .where((key) => key.isNotEmpty)
          .toList() ?? [];
    } catch (e) {
      print('List failed: $e');
      return [];
    }
  }

  String _getContentType(String fileName) {
    final ext = fileName.split('.').last.toLowerCase();
    switch (ext) {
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
        return 'application/octet-stream';
    }
  }

  String _generateId() {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    return List.generate(10, (i) => chars[(DateTime.now().microsecond + i) % chars.length]).join();
  }
}

class UploadResult {
  final bool success;
  final String? key;
  final String? url;
  final String message;

  UploadResult({
    required this.success,
    required this.key,
    required this.url,
    required this.message,
  });
}
