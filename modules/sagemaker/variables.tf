variable "name" { type = string }
variable "enable_notebook" { type = bool, default = true }
variable "instance_type" { type = string, default = "ml.t3.medium" }
variable "volume_size_gb" { type = number, default = 20 }
variable "role_arn" { type = string }
variable "subnet_id" { type = string }
variable "security_group_id" { type = string }
variable "tags" { type = map(string), default = {} }
