output "sagemaker_role_arn" { value = aws_iam_role.sagemaker.arn }
output "gha_role_arn" { value = try(aws_iam_role.gha_deploy[0].arn, null) }
