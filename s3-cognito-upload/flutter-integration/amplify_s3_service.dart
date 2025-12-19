import 'dart:io';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:amplify_auth_cognito/amplify_auth_cognito.dart';
import 'package:amplify_storage_s3/amplify_storage_s3.dart';

/// S3 Upload Service using AWS Amplify (Recommended - Easier to use)
/// 
/// This is the simpler approach using AWS Amplify SDK
class AmplifyS3Service {
  static bool _isConfigured = false;

  /// Initialize Amplify - Call this once in main.dart
  static Future<void> initialize() async {
    if (_isConfigured) return;

    try {
      // TODO: Replace with your values from Terraform output
      const amplifyConfig = '''{
        "auth": {
          "plugins": {
            "awsCognitoAuthPlugin": {
              "IdentityManager": {
                "Default": {}
              },
              "CredentialsProvider": {
                "CognitoIdentity": {
                  "Default": {
                    "PoolId": "YOUR_IDENTITY_POOL_ID",
                    "Region": "ap-south-1"
                  }
                }
              }
            }
          }
        },
        "storage": {
          "plugins": {
            "awsS3StoragePlugin": {
              "bucket": "YOUR_BUCKET_NAME",
              "region": "ap-south-1"
            }
          }
        }
      }''';

      await Amplify.addPlugins([
        AmplifyAuthCognito(),
        AmplifyStorageS3(),
      ]);
      
      await Amplify.configure(amplifyConfig);
      _isConfigured = true;
      print('Amplify configured successfully');
    } catch (e) {
      print('Amplify configuration error: $e');
      rethrow;
    }
  }

  /// Upload an image file to S3
  static Future<UploadResult> uploadImage(File imageFile) async {
    try {
      if (!_isConfigured) {
        await initialize();
      }

      // Generate unique key
      final fileName = imageFile.path.split('/').last;
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = fileName.split('.').last;
      final key = 'uploads/$timestamp.$extension';

      // Upload using Amplify
      final result = await Amplify.Storage.uploadFile(
        localFile: AWSFile.fromPath(imageFile.path),
        key: key,
        options: StorageUploadFileOptions(
          accessLevel: StorageAccessLevel.guest,
        ),
      ).result;

      // Get the URL
      final urlResult = await Amplify.Storage.getUrl(
        key: result.uploadedItem.key,
        options: StorageGetUrlOptions(
          accessLevel: StorageAccessLevel.guest,
        ),
      ).result;

      return UploadResult(
        success: true,
        key: result.uploadedItem.key,
        url: urlResult.url.toString(),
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
  static Future<bool> deleteImage(String key) async {
    try {
      await Amplify.Storage.remove(
        key: key,
        options: StorageRemoveOptions(
          accessLevel: StorageAccessLevel.guest,
        ),
      ).result;
      return true;
    } catch (e) {
      print('Delete failed: $e');
      return false;
    }
  }

  /// List all uploaded images
  static Future<List<String>> listImages() async {
    try {
      final result = await Amplify.Storage.list(
        path: 'uploads/',
        options: StorageListOptions(
          accessLevel: StorageAccessLevel.guest,
        ),
      ).result;

      return result.items.map((item) => item.key).toList();
    } catch (e) {
      print('List failed: $e');
      return [];
    }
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
