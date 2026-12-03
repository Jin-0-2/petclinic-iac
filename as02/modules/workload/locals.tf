locals {
  namespace = var.namespace

  vpc_id = var.vpc_id

  iamrole = {
    name = "instance"

    assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json
    policy_arns        = [data.aws_iam_policy.ssm_instance_core.arn]
  }

  asg = {
    name = "web"

    min_size         = 1
    max_size         = 2
    desired_capacity = 1

    vpc_zone_identifier = var.asg_vpc_zone_identifier
    target_group_arns   = var.asg_target_group_arns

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

  lt = {
    name = "web"

    image_id      = data.aws_ami.ubuntu.id
    instance_type = "t3.small"

    user_data = base64encode(templatefile("${path.module}/templates/web_user_data.sh.tpl", {
        web_repo_url = "https://github.com/Jin-0-2/aws2-web.git"
        backend_host = ""
        backend_port = ""
    }))

    allow_access = {
      port               = 80
      security_group_ids = var.lt_allow_access_security_group_ids
    }
  }
}