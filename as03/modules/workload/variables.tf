variable "namespace" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "asg_vpc_zone_identifier" {
  type = list(string)
}

variable "asg_vpc_zone_identifier_was" {
  type = list(string)
}

variable "asg_target_group_arns" {
  type = list(string)
}

variable "asg_deploy_version" {
  type = string
}

variable "asg_deploy_version_was" {
  type = string
}

#
# env factor: 환경마다 다른 값 (루트에서 주입)
#
variable "asg_min_size" {
  type = number
}

variable "asg_max_size" {
  type = number
}

variable "asg_desired_capacity" {
  type = number
}

variable "lt_instance_type" {
  type = string
}

variable "asg_min_size_was" {
  type = number
}

variable "asg_max_size_was" {
  type = number
}

variable "asg_desired_capacity_was" {
  type = number
}

variable "lt_instance_type_was" {
  type = string
}

variable "lt_allow_access_security_group_ids" {
  type = list(string)
}

variable "db_access_sg_id" {
  type = string
}

variable "lt_user_data_db_host" {
  type = string
}

variable "lt_user_data_db_port" {
  type = string
}

variable "lt_user_data_db_name" {
  type = string
}

variable "lt_user_data_db_username" {
  type = string
}

variable "lt_user_data_db_password" {
  type      = string
  sensitive = true
}

# 테스트 계정 비밀번호. 빈 값이면 WAS가 테스트 계정을 만들지 않는다
variable "lt_user_data_seed_password" {
  type      = string
  sensitive = true
  default   = ""
}


# variable "iamrole_policy_arns" {
#   type = list(string)
# }