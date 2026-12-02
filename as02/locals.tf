locals {
  org       = "Jin-0-2"
  project   = "petclinic"
  namespace = local.project

  vpc_id = data.aws_vpc.default.id

  # IAM에 사용할 값
  iamrole = {
    name = "instance"

    # 신뢰 정책 (trust policy)
    assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

    # 권한 정책 (permission policy)
    policy_arn = data.aws_iam_policy.ssm_instance_core.arn
  }

  # 인스턴스에 사용할 값
  instance = {
    app = {
      name = "app"

      ami                         = data.aws_ami.ubuntu.id
      instance_type               = var.instance_type
      associate_public_ip_address = true

      subnet_id = data.aws_subnets.default.ids[0]

      user_data_base64 = base64encode(templatefile("templates/web_user_data.sh.tpl", {
        backend_host = aws_instance.was.private_ip
        backend_port = local.instance.was.allow_access.port
        web_repo_url = "https://github.com/Jin-0-2/aws2-web"
      }))

      allow_access = {
        port        = var.app_service_port
        cidr_blocks = var.app_cidr_blocks
      }
    }

    was = {
      name = "was"

      ami                         = data.aws_ami.ubuntu.id
      instance_type               = var.instance_type
      associate_public_ip_address = true

      subnet_id = data.aws_subnets.default.ids[0]

      user_data_base64 = base64encode(templatefile("templates/was_user_data.sh.tpl", {
        was_repo_url = "https://github.com/ayeong-kim/was_2.git"
        was_port      = local.instance.was.allow_access.port
        db_host       = "127.0.0.1"
        db_port       = 3306
        db_name       = "petclinic"
        db_user       = "petclinic_app"
        db_password   = var.db_password
        seed_password = ""
        cookie_secure = "false"
      }))

      allow_access = {
        port        = 8000
        cidr_blocks = ["0.0.0.0/0"]
      }
    }
  }

  /*
  # subnet
  subnet = {
    public_a = {
      name = "public_a"

      cidr_block              = "10.0.1.0/24"
      availability_zone       = "ap-northeast-2a"
      map_public_ip_on_launch = true
    }

    public_c = {
      name = "public_c"

      cidr_block              = "10.0.2.0/24"
      availability_zone       = "ap-northeast-2c"
      map_public_ip_on_launch = true
    }

    web_a = {
      name = "web_a"

      cidr_block        = "10.0.11.0/24"
      availability_zone = "ap-northeast-2a"
    }

    web_c = {
      name = "web_c"

      cidr_block        = "10.0.12.0/24"
      availability_zone = "ap-northeast-2c"
    }

    was_a = {
      name = "was_a"

      cidr_block        = "10.0.21.0/24"
      availability_zone = "ap-northeast-2a"
    }

    was_c = {
      name = "was_c"

      cidr_block        = "10.0.22.0/24"
      availability_zone = "ap-northeast-2c"
    }

    db_a = {
      name = "db_a"

      cidr_block        = "10.0.31.0/24"
      availability_zone = "ap-northeast-2a"
    }

    db_c = {
      name = "db_c"

      cidr_block        = "10.0.32.0/24"
      availability_zone = "ap-northeast-2c"
    }
  }

  # igw
  igw = {
    name = "main"
  }

  # nat
  nat = {
    name              = "main"
    availability_mode = "regional"
  }

  # routing tables
  routing_tables = {
    public = {
      name       = "public"
      cidr_block = "0.0.0.0/0"
    }

    private_a = {
      name       = "private_a"
      cidr_block = "0.0.0.0/0"
    }

    private_c = {
      name       = "private_c"
      cidr_block = "0.0.0.0/0"
    }

    db = {
      name       = "db"
      cidr_block = ""
    }
  }

  # security groups
  security_groups = {
    alb_ext = {
      name        = "alb-ext"
      description = "external alb: http from internet"

      port = 80
    }

    web = {
      name        = "web"
      description = "web: http from external alb"

      port = 80
    }

    alb_int = {
      name        = "alb-int"
      description = "internal alb: 8000 from web"

      port = 8000
    }

    was = {
      name        = "was"
      description = "was: 8000 from internal alb"

      port = 8000
    }

    db = {
      name        = "db"
      description = "external db: mysql from was"

      port = 3306
    }

    test_web = {
      name        = "test-web"
      description = "test-web: http from internet"

      port = 80
    }
  }


  # IAM에 사용할 값
  iamrole = {
    ec2 = {
      name = "ec2"

      # 신뢰 정책 (trust policy)
      assume_role_policy = data.aws_iam_policy_document.ec2_assume.json

      # 권한 정책 (permission policy)
      policy_arn = data.aws_iam_policy.ssm_core.arn
    }
    name = "instance"

    # 신뢰 정책 (trust policy)
    assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

    # 권한 정책 (permission policy)
    policy_arn = data.aws_iam_policy.ssm_instance_core.arn
  }

  # 인스턴스에 사용할 값
  instance = {
    web_a = {
      name = "web_a"

      ami           = data.aws_ami.ubuntu.id
      instance_type = var.instance_type
      # associate_public_ip_address = true

      metadata_options = {
        http_tokens                 = "required"
        http_put_response_hop_limit = 1
      }

      root_block_device = {
        volume_type = "gp3"
        volume_size = 8
        encrypted   = true
      }

      allow_access = {
        port        = var.web_service_port
      }
    }

    was_a = {
      name = "was_a"

      ami           = data.aws_ami.ubuntu.id
      instance_type = var.instance_type
      # associate_public_ip_address = false

      metadata_options = {
        http_tokens                 = "required"
        http_put_response_hop_limit = 1
      }

      root_block_device = {
        volume_type = "gp3"
        volume_size = 8
        encrypted   = true
      }

      allow_access = {
        port        = var.was_service_port
      }
    }

    test_web ={
      name = "test_web"

      ami           = data.aws_ami.ubuntu.id
      instance_type = var.instance_type
      associate_public_ip_address = true

      metadata_options = {
        http_tokens                 = "required"
        http_put_response_hop_limit = 1
      }

      root_block_device = {
        volume_type = "gp3"
        volume_size = 8
        encrypted   = true
      }

      allow_access = {
        port        = var.web_service_port
        cidr_blocks = var.cidr_blocks
      }
    }
  }

#   # load balancer에 사용할 값
#   alb = {
#     external = {
#       name = "ext"
#       load_balancer_type = var.loadbalancer_type

#       listener = {
#         port     = var.ext_alb_service_port
#         protocol = var.ext_alb_service_protocol

#         default_action = {
#           type = local.alb.external.listener.default_action.type
#         }
#       }
#     }
#   }

#   target_group = {
#     web = {
#       name     = "web"
#       protocol = var.tg_web_protocol

#       port = local.instance.web_a.allow_access.port

#       health_check = {
#         path                = var.ext_alb_health_check_path
#         matcher             = var.ext_alb_health_check_matcher
#         interval            = 15
#         timeout             = 5
#         healthy_threshold   = 2
#         unhealthy_threshold = 2
#       }
#     }

#     was = {
#       name     = "was"
#       protocol = var.tg_was_protocol

#       port = local.instance.was_a.allow_access.port

#       health_check = {
#         path                = var.int_alb_health_check_path
#         matcher             = var.int_alb_health_check_matcher
#         interval            = 15
#         timeout             = 5
#         healthy_threshold   = 2
#         unhealthy_threshold = 2
#       }
#     }
#   }
*/
}