# Outputs - Share these with the Flutter developer

output "s3_bucket_name" {
  description = "S3 bucket name for images"
  value       = aws_s3_bucket.images.id
}

output "cognito_identity_pool_id" {
  description = "Cognito Identity Pool ID for Flutter app"
  value       = aws_cognito_identity_pool.main.id
}

output "aws_region" {
  description = "AWS Region"
  value       = var.aws_region
}

# Generate config for Flutter
output "flutter_config" {
  description = "Configuration for Flutter app"
  value = <<-EOT
    
    ========== FLUTTER CONFIGURATION ==========
    
    Add these values to your Flutter app:
    
    AWS Region: ${var.aws_region}
    Identity Pool ID: ${aws_cognito_identity_pool.main.id}
    S3 Bucket: ${aws_s3_bucket.images.id}
    
    ===========================================
  EOT
}
