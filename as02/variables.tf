variable "instance_type" {
  type    = string
  default = "t3.small"

  validation {
    condition     = contains(["t3.micro", "t3.small"], var.instance_type)
    error_message = "instance type은 t3.micro, t3.small 중에 하나여야 합니다."
  }
}

variable "app_service_port" {
  type    = number
  default = 80

  validation {
    condition     = 0 < var.app_service_port && var.app_service_port < 65535
    error_message = "port는 0에서 65535 사이의 정수여야 합니다."
  }
}

variable "app_cidr_blocks" {
  type    = list(string)
  default = ["0.0.0.0/0"]

  validation {
    condition     = length(var.app_cidr_blocks) > 0
    error_message = "cidr blocks은 최소 1개 이상 cidr를 포함해야 합니다."
  }
}

# was db_password 출력 안하기
variable "db_password" {
  type      = string
  sensitive = true   # plan/apply 출력에 값이 안 보임
}

/*
variable "web_service_port" {
  type    = number
  default = 80

  validation {
    condition     = 0 < var.web_service_port && var.web_service_port < 65535
    error_message = "web service port는 0에서 65535 사이의 정수여야 합니다."
  }
}

variable "was_service_port" {
  type    = number
  default = 8080

  validation {
    condition     = 0 < var.was_service_port && var.was_service_port < 65535
    error_message = "was service port는 0에서 65535 사이의 정수여야 합니다."
  }
}

variable "cidr_blocks" {
  type    = list(string)
  default = ["0.0.0.0/0"]

  validation {
    condition     = length(var.cidr_blocks) > 0
    error_message = "cidr blocks은 최소 1개 이상 cidr를 포함해야 합니다."
  }
}

# variable "loadbalancer_type" {
#   type    = string
#   default = "application"

#   validation {
#     condition     = contains(["application", "network"], var.loadbalancer_type)
#     error_message = "loadbalancer type은 application, network 중에 하나여야 합니다."
#   }
# }

# variable "ext_alb_service_port" {
#   type    = number
#   default = 80

#   validation {
#     condition     = 0 < var.ext_alb_service_port && var.ext_alb_service_port < 65535
#     error_message = "alb service port는 0에서 65535 사이의 정수여야 합니다."
#   }
# }

# variable "ext_alb_health_check_path" {
#   type    = string
#   default = "/" 

#   validation {
#     condition     = var.alb_internal == true || var.alb_internal == false
#     error_message = "alb internal은 true 또는 false여야 합니다."
#   }
# }

# variable "ext_alb_health_check_matcher" {
#   type    = string
#   default = "200"

#   validation {
#     condition     = ""
#     error_message = ""
#   }
# }

# variable "ext_alb_service_protocol" {
#   type    = string
#   default = "http"

#   validation {
#     condition     = ""
#     error_message = ""
#   }
# }

# variable "ext_alb_action_type" {
#   type    = string
#   default = "forward"

#   validation {
#     condition     = contains(["forward", "redirect", "fixed-response"], var.ext_alb_action_type)
#     error_message = "alb action type은 forward, redirect, fixed-response 중에 하나여야 합니다."
#   }
# }

# # 타겟 그룹 - web
# variable "tg_web_protocol" {
#   type = string
#   default = "HTTP"
# }


# ##
# variable "int_alb_health_check_path" {
#   type    = string
#   default = "/" 

#   validation {
#     condition     = ""
#     error_message = ""
#   }
# }

# variable "int_alb_health_check_matcher" {
#   type    = string
#   default = "200"

#   validation {
#     condition     = ""
#     error_message = ""
#   }
# }

# # 타겟 그룹 - was
# variable "tg_was_protocol" {
#   type = string
#   default = "HTTP"
# }

*/