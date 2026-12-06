variable "env" {
  type = string

  validation {
    condition     = contains(["dev", "prod"], var.env)
    error_message = "env는 dev 또는 prod만 가능합니다."
  }
}

# tfvars에 넣지 않는다 (Git에 올라감). TF_VAR_infra_db_password 환경변수로 주입
variable "infra_db_password" {
  type      = string
  sensitive = true

  validation {
    condition     = length(var.infra_db_password) >= 8
    error_message = "db_password는 8자 이상이어야 합니다."
  }
}

# WAS 테스트 계정(desk1, vet1 ...) 비밀번호. 빈 값이면 테스트 계정을 만들지 않는다
variable "infra_was_seed_password" {
  type      = string
  sensitive = true
  default   = ""
}

#
# db
#
variable "infra_db_instance_class" {
  type = string
}

#
# asg web
#
variable "infra_asg_web_deploy_version" {
  type = string
}

variable "infra_asg_web_instance_type" {
  type = string
}

variable "infra_asg_web_min_size" {
  type = number
}

variable "infra_asg_web_max_size" {
  type = number
}

variable "infra_asg_web_desired_capacity" {
  type = number
}

#
# asg was
#
variable "infra_asg_was_deploy_version" {
  type = string
}

variable "infra_asg_was_instance_type" {
  type = string
}

variable "infra_asg_was_min_size" {
  type = number
}

variable "infra_asg_was_max_size" {
  type = number
}

variable "infra_asg_was_desired_capacity" {
  type = number
}
