# S3 Image Upload Backend for Flutter

Complete infrastructure for uploading images from Flutter app to AWS S3.

## Architecture

```
Flutter App → API Gateway → Lambda → S3 (Pre-signed URL)
     ↓
  Upload directly to S3 using pre-signed URL
```

## Prerequisites

- AWS CLI configured with appropriate credentials
- Terraform >= 1.0
- Node.js >= 18 (for Lambda)

## Deployment Steps

### 1. Install Lambda Dependencies

```bash
cd lambda
npm install
cd ..
```

### 2. Deploy Infrastructure

```bash
cd terraform

# Initialize Terraform
terraform init

# Preview changes
terraform plan

# Deploy
terraform apply
```

### 3. Get API Endpoint

After deployment, Terraform will output:
- `api_endpoint` - Share this with Flutter developer
- `s3_bucket_name` - S3 bucket where images are stored

### 4. Share with Flutter Developer

Give the Flutter developer:
1. The `api_endpoint` URL
2. Files in `flutter-integration/` folder

## Flutter Integration

The Flutter developer needs to:

1. Add dependencies to `pubspec.yaml`:
```yaml
dependencies:
  http: ^1.1.0
  image_picker: ^1.0.4
```

2. Copy `flutter-integration/image_upload_service.dart` to their project

3. Update `_apiEndpoint` with the API Gateway URL

4. Use the service:
```dart
final result = await ImageUploadService.uploadImage(imageFile);
if (result.success) {
  print('Uploaded: ${result.key}');
}
```

## API Reference

### POST /upload

Request body:
```json
{
  "fileName": "photo.jpg",
  "contentType": "image/jpeg",
  "action": "upload"
}
```

Response:
```json
{
  "uploadUrl": "https://s3.amazonaws.com/...",
  "key": "uploads/1234567890-abc123.jpg",
  "expiresIn": 3600
}
```

### Get Download URL

Request body:
```json
{
  "fileName": "photo.jpg",
  "contentType": "image/jpeg",
  "action": "download",
  "key": "uploads/1234567890-abc123.jpg"
}
```

## Security Considerations

For production:

1. **Add API Authentication** - Use API Key or Cognito
2. **Restrict CORS** - Update allowed origins in S3 and API Gateway
3. **Add Rate Limiting** - Configure API Gateway throttling
4. **Enable CloudWatch Alarms** - Monitor for errors and unusual activity

## Cleanup

```bash
cd terraform
terraform destroy
```
