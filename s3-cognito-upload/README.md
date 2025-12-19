# S3 + Cognito Image Upload (No Lambda)

Simple Flutter to S3 upload using Cognito Identity Pool for authentication.

## Architecture

```
Flutter App → Cognito (get temp credentials) → S3 (upload directly)
```

No Lambda, no API Gateway - just S3 and Cognito!

## DevOps Steps

### 1. Deploy Infrastructure

```powershell
cd terraform
terraform init
terraform apply
```

### 2. Get Configuration

After deployment, note these outputs:
- `cognito_identity_pool_id`
- `s3_bucket_name`
- `aws_region`

### 3. Share with Flutter Developer

Give them:
1. The three values above
2. Files in `flutter-integration/` folder

## Flutter Developer Steps

### Option A: Using Amplify (Recommended - Easier)

1. Add dependencies to `pubspec.yaml`:
```yaml
dependencies:
  amplify_flutter: ^1.6.0
  amplify_auth_cognito: ^1.6.0
  amplify_storage_s3: ^1.6.0
  image_picker: ^1.0.4
```

2. Copy `amplify_s3_service.dart` to your project

3. Update the config in the file:
   - Replace `YOUR_IDENTITY_POOL_ID`
   - Replace `YOUR_BUCKET_NAME`

4. Initialize in `main.dart`:
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AmplifyS3Service.initialize();
  runApp(MyApp());
}
```

5. Upload images:
```dart
final result = await AmplifyS3Service.uploadImage(imageFile);
if (result.success) {
  print('URL: ${result.url}');
}
```

### Option B: Using AWS SDK directly

Use `s3_upload_service.dart` instead - requires more setup but gives more control.

## Cleanup

```powershell
cd terraform
terraform destroy
```
