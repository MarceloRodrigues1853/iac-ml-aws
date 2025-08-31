variable "name" { type = string }
variable "cidr_block" { type = string }
variable "az_count" { type = number, default = 2 }
variable "public_subnet_cidrs" { type = list(string) }
variable "private_subnet_cidrs" { type = list(string) }
variable "enable_nat" { type = bool, default = false }
variable "tags" { type = map(string), default = {} }
