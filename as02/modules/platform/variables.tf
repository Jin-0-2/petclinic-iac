variable "namespace" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "lb_subnets" {
  type = list(string)
}

variable "db_subnet_ids" {
  type = list(string)
}

variable "db_allow_access_security_group_ids" {
  type = list(string)
}

variable "db_password" {
  type = string
}