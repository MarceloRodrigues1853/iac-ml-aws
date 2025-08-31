output "data_bucket" { value = aws_s3_bucket.data.bucket }
output "artifacts_bucket" { value = aws_s3_bucket.artifacts.bucket }
output "ecr_repo_url" { value = aws_ecr_repository.inference.repository_url }
