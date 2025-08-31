terraform {
  backend "s3" {}
}

locals {
  tags = {
    env         = var.env
    owner       = "data-platform"
    cost_center = "ml"
    system      = var.name
  }
}

module "network" {
  source               = "../../modules/network"
  name                 = "${var.name}-${var.env}"
  cidr_block           = var.cidr_block
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  enable_nat           = var.enable_nat
  tags                 = local.tags
}

module "storage" {
  source = "../../modules/storage"
  name   = var.name
  env    = var.env
  tags   = local.tags
}

# Descobrir ARN do ECR
data "aws_ecr_repository" "inference" {
  name = "${var.name}-${var.env}-inference"
  depends_on = [module.storage]
}

module "iam" {
  source          = "../../modules/iam"
  name            = "${var.name}-${var.env}"
  data_bucket     = module.storage.data_bucket
  artifacts_bucket= module.storage.artifacts_bucket
  ecr_repo_arn    = data.aws_ecr_repository.inference.arn
  github_org      = var.github_org
  github_repo     = var.github_repo
  tags            = local.tags
}

# Security group para SageMaker + subnets
resource "aws_security_group" "sm" {
  name        = "${var.name}-${var.env}-sm-sg"
  description = "SageMaker SG"
  vpc_id      = module.network.vpc_id
  egress { from_port = 0, to_port = 0, protocol = "-1", cidr_blocks = ["0.0.0.0/0"] }
  tags = local.tags
}

module "sagemaker" {
  source            = "../../modules/sagemaker"
  name              = "${var.name}-${var.env}"
  enable_notebook   = true
  instance_type     = "ml.t3.medium"
  volume_size_gb    = 20
  role_arn          = module.iam.sagemaker_role_arn
  subnet_id         = module.network.public_subnet_ids[0]
  security_group_id = aws_security_group.sm.id
  tags              = local.tags
}

output "vpc_id" { value = module.network.vpc_id }
output "data_bucket" { value = module.storage.data_bucket }
output "artifacts_bucket" { value = module.storage.artifacts_bucket }
output "ecr_repo_url" { value = module.storage.ecr_repo_url }
output "sagemaker_notebook" { value = module.sagemaker.notebook_name }
output "gha_role_arn" { value = module.iam.gha_role_arn }
