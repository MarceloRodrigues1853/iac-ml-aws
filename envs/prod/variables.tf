variable "region" { type = string }
variable "name" { type = string }
variable "env" { type = string }
variable "cidr_block" { type = string }
variable "public_subnet_cidrs" { type = list(string) }
variable "private_subnet_cidrs" { type = list(string) }
variable "enable_nat" { type = bool }
variable "github_org" { type = string, default = null }
variable "github_repo" { type = string, default = null }
