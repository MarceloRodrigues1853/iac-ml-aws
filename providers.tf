provider "aws" {
  region = var.region
}

variable "region" {
  description = "AWS region para o ambiente"
  type        = string
}
