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

# env factor: 환경마다 다른 값 (루트에서 주입)
variable "db_instance_class" {
  type = string
}
