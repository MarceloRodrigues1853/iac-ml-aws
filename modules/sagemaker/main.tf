resource "aws_security_group" "sm" {
  name        = "${var.name}-sm-sg"
  description = "SageMaker notebook security group"
  vpc_id      = data.aws_vpc.selected.id
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = var.tags
}

data "aws_vpc" "selected" {
  id = split("/", var.subnet_id)[1] != "" ? null : null
}

# Notebook opcional
resource "aws_sagemaker_notebook_instance" "ni" {
  count                = var.enable_notebook ? 1 : 0
  name                 = "${var.name}-notebook"
  instance_type        = var.instance_type
  role_arn             = var.role_arn
  subnet_id            = var.subnet_id
  security_groups      = [var.security_group_id]
  volume_size          = var.volume_size_gb
  direct_internet_access = "Enabled"
  tags                 = var.tags
}
