#!/usr/bin/env bash
set -euo pipefail

PROFILE=${1:-default}
REGION=${2:-us-east-1}
BUCKET=${3:-iac-ml-state-123456}
TABLE=${4:-tf-locks-ml}

echo "Criando S3 bucket: $BUCKET ($REGION)"
aws --profile "$PROFILE" --region "$REGION" s3api create-bucket \
  --bucket "$BUCKET" \
  $( [ "$REGION" != "us-east-1" ] && echo --create-bucket-configuration LocationConstraint="$REGION" )

aws --profile "$PROFILE" --region "$REGION" s3api put-bucket-versioning \
  --bucket "$BUCKET" --versioning-configuration Status=Enabled

aws --profile "$PROFILE" --region "$REGION" s3api put-bucket-encryption \
  --bucket "$BUCKET" --server-side-encryption-configuration '{
    "Rules": [{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]
  }'

echo "Criando DynamoDB table: $TABLE"
aws --profile "$PROFILE" --region "$REGION" dynamodb create-table \
  --table-name "$TABLE" \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST

echo "Pronto. Configure envs/*/backend.hcl com:"
echo "bucket = \"$BUCKET\""
echo "dynamodb_table = \"$TABLE\""
echo "region = \"$REGION\""
