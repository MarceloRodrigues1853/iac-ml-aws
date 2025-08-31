variable "name" { type = string }
variable "data_bucket" { type = string }
variable "artifacts_bucket" { type = string }
variable "ecr_repo_arn" { type = string }
variable "github_org" { type = string, default = null }
variable "github_repo" { type = string, default = null }
variable "tags" { type = map(string), default = {} }
