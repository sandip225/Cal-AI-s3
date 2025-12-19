# Outputs - Share these with the Flutter developer

output "api_endpoint" {
  description = "API Gateway endpoint URL for Flutter app"
  value       = "${aws_api_gateway_stage.api_stage.invoke_url}/upload"
}

output "s3_bucket_name" {
  description = "S3 bucket name for images"
  value       = aws_s3_bucket.images.id
}

output "s3_bucket_arn" {
  description = "S3 bucket ARN"
  value       = aws_s3_bucket.images.arn
}

output "aws_region" {
  description = "AWS Region"
  value       = var.aws_region
}
