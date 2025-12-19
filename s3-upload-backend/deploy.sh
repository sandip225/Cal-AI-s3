#!/bin/bash

# Deployment script for S3 Image Upload Backend

set -e

echo "=== S3 Image Upload Backend Deployment ==="

# Check prerequisites
command -v terraform >/dev/null 2>&1 || { echo "Terraform is required but not installed. Aborting." >&2; exit 1; }
command -v aws >/dev/null 2>&1 || { echo "AWS CLI is required but not installed. Aborting." >&2; exit 1; }
command -v npm >/dev/null 2>&1 || { echo "npm is required but not installed. Aborting." >&2; exit 1; }

# Check AWS credentials
echo "Checking AWS credentials..."
aws sts get-caller-identity > /dev/null || { echo "AWS credentials not configured. Run 'aws configure' first." >&2; exit 1; }

# Install Lambda dependencies
echo "Installing Lambda dependencies..."
cd lambda
npm install --production
cd ..

# Deploy with Terraform
echo "Deploying infrastructure..."
cd terraform
terraform init
terraform apply -auto-approve

# Get outputs
echo ""
echo "=== Deployment Complete ==="
echo ""
terraform output

echo ""
echo "Share the api_endpoint with your Flutter developer!"
