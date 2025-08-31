# Role para SageMaker
data "aws_iam_policy_document" "sagemaker_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals { type = "Service", identifiers = ["sagemaker.amazonaws.com"] }
  }
}

resource "aws_iam_role" "sagemaker" {
  name               = "${var.name}-sagemaker-role"
  assume_role_policy = data.aws_iam_policy_document.sagemaker_assume.json
  tags               = var.tags
}

data "aws_iam_policy_document" "sagemaker_access" {
  statement {
    actions = [
      "s3:GetObject","s3:PutObject","s3:ListBucket","s3:DeleteObject"
    ]
    resources = [
      "arn:aws:s3:::${var.data_bucket}",
      "arn:aws:s3:::${var.data_bucket}/*",
      "arn:aws:s3:::${var.artifacts_bucket}",
      "arn:aws:s3:::${var.artifacts_bucket}/*"
    ]
  }
  statement {
    actions   = ["ecr:GetAuthorizationToken","ecr:BatchCheckLayerAvailability","ecr:GetDownloadUrlForLayer","ecr:BatchGetImage"]
    resources = ["*"]
  }
  statement {
    actions   = ["logs:CreateLogGroup","logs:CreateLogStream","logs:PutLogEvents"]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "sagemaker_policy" {
  name   = "${var.name}-sagemaker-policy"
  policy = data.aws_iam_policy_document.sagemaker_access.json
}

resource "aws_iam_role_policy_attachment" "sagemaker_attach" {
  role       = aws_iam_role.sagemaker.name
  policy_arn = aws_iam_policy.sagemaker_policy.arn
}

# Role para GitHub Actions (OIDC) - opcional
data "aws_iam_openid_connect_provider" "github" {
  arn = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/token.actions.githubusercontent.com"
}

data "aws_caller_identity" "current" {}

locals {
  gh_enabled = var.github_org != null && var.github_repo != null
}

data "aws_iam_policy_document" "gha_assume" {
  count = local.gh_enabled ? 1 : 0
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [data.aws_iam_openid_connect_provider.github.arn]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:${var.github_org}/${var.github_repo}:*"]
    }
  }
}

resource "aws_iam_role" "gha_deploy" {
  count              = local.gh_enabled ? 1 : 0
  name               = "${var.name}-gha-terraform"
  assume_role_policy = data.aws_iam_policy_document.gha_assume[0].json
  tags               = var.tags
}

data "aws_iam_policy_document" "gha_permissions" {
  count = local.gh_enabled ? 1 : 0
  statement {
    actions   = ["sts:AssumeRole","iam:PassRole","s3:*","dynamodb:*","ec2:*","sagemaker:*","ecr:*","logs:*","cloudwatch:*"]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "gha_policy" {
  count  = local.gh_enabled ? 1 : 0
  name   = "${var.name}-gha-terraform-policy"
  policy = data.aws_iam_policy_document.gha_permissions[0].json
}

resource "aws_iam_role_policy_attachment" "gha_attach" {
  count      = local.gh_enabled ? 1 : 0
  role       = aws_iam_role.gha_deploy[0].name
  policy_arn = aws_iam_policy.gha_policy[0].arn
}
