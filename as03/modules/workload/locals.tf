locals {
  namespace = var.namespace

  vpc_id = var.vpc_id

  iamrole = {
    name = "instance"

    assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json
    policy_arns        = [data.aws_iam_policy.ssm_instance_core.arn]
  }

  asg = {
    web = {
      name = "web"

      min_size         = var.asg_min_size
      max_size         = var.asg_max_size
      desired_capacity = var.asg_desired_capacity

      vpc_zone_identifier = var.asg_vpc_zone_identifier
      target_group_arns   = [var.asg_target_group_arns[0]]

      health_check_type         = "ELB"
      health_check_grace_period = 400

      instance_refresh = {
        strategy = "Rolling"

        preferences = {
          min_healthy_percentage = 100
          max_healthy_percentage = 200
          instance_warmup        = 60
        }
      }

      deploy_version = var.asg_deploy_version
    }

    was = {
      name = "was"

      min_size         = var.asg_min_size_was
      max_size         = var.asg_max_size_was
      desired_capacity = var.asg_desired_capacity_was

      vpc_zone_identifier = var.asg_vpc_zone_identifier_was
      target_group_arns   = [var.asg_target_group_arns[1]]

      health_check_type         = "ELB"
      health_check_grace_period = 400

      instance_refresh = {
        strategy = "Rolling"

        preferences = {
          min_healthy_percentage = 100
          max_healthy_percentage = 200
          instance_warmup        = 60
        }
      }

      deploy_version = var.asg_deploy_version_was
    }

  }

  lt = {
    web = {
      name = "web"

      image_id      = data.aws_ami.ubuntu.id
      instance_type = var.lt_instance_type

      user_data = base64encode(templatefile("${path.module}/templates/web_user_data.sh.tpl", {
        web_repo_url = "https://github.com/Jin-0-2/aws2-web.git"
      }))
    }

    was = {
      name = "was"

      image_id      = data.aws_ami.ubuntu.id
      instance_type = var.lt_instance_type_was

      user_data = base64encode(templatefile("${path.module}/templates/was_user_data.sh.tpl", {
        was_repo_url  = "https://github.com/ayeong-kim/was_2.git"
        was_port      = 8080 # 대상 그룹·보안 그룹 포트와 같아야 한다 (WAS 기본값은 8000)
        db_host       = var.lt_user_data_db_host
        db_port       = var.lt_user_data_db_port
        db_name       = var.lt_user_data_db_name
        db_user       = var.lt_user_data_db_username
        db_password   = var.lt_user_data_db_password
        seed_password = var.lt_user_data_seed_password
        cookie_secure = "false" # HTTP 서비스라 false. HTTPS로 바꾸면 "true"
      }))
    }

  }

  # 인스턴스 보안 그룹 허용 규칙
  #   lt 안에 두지 않는다. lt에는 DB 주소가 들어간 user_data가 있어서,
  #   보안 그룹이 lt를 참조하면 DB SG가 WAS SG를 참조할 때 순환 참조가 생긴다
  sg = {
    web = {
      name = "web"

      allow_access = {
        port               = 80
        security_group_ids = var.lt_allow_access_security_group_ids
      }
    }

    was = {
      name = "was"

      allow_access = {
        port               = 8080
        security_group_ids = var.lt_allow_access_security_group_ids
      }

      db_access_sg_id = var.db_access_sg_id
    }
  }
}