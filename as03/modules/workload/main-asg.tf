resource "aws_autoscaling_group" "this" {
  name = "${local.namespace}-asg-${local.asg.web.name}"

  min_size         = local.asg.web.min_size
  max_size         = local.asg.web.max_size
  desired_capacity = local.asg.web.desired_capacity
  # 인스턴스를 띄울 서브넷 목록
  vpc_zone_identifier = local.asg.web.vpc_zone_identifier

  target_group_arns = local.asg.web.target_group_arns

  health_check_type         = local.asg.web.health_check_type
  health_check_grace_period = local.asg.web.health_check_grace_period

  launch_template {
    id      = aws_launch_template.this.id
    version = "$Latest"
  }

  instance_refresh {
    strategy = local.asg.web.instance_refresh.strategy

    preferences {
      min_healthy_percentage = local.asg.web.instance_refresh.preferences.min_healthy_percentage
      max_healthy_percentage = local.asg.web.instance_refresh.preferences.max_healthy_percentage
      instance_warmup        = local.asg.web.instance_refresh.preferences.instance_warmup
    }
    triggers = ["tag"]
  }

  tag {
    key                 = "DeployVersion"
    value               = "${local.namespace}-asg-${local.asg.web.deploy_version}"
    propagate_at_launch = true
  }
}

resource "aws_launch_template" "this" {
  name = "${local.namespace}-lt-${local.lt.web.name}"

  image_id               = local.lt.web.image_id
  instance_type          = local.lt.web.instance_type
  vpc_security_group_ids = [aws_security_group.instance_app.id]
  update_default_version = true

  iam_instance_profile {
    name = aws_iam_instance_profile.this.name
  }

  user_data = local.lt.web.user_data

  tag_specifications {
    resource_type = "instance"
    tags          = { Name = "${local.namespace}-instance-${local.lt.web.name}" }
  }

  tags = {
    Name = "${local.namespace}-lt-${local.lt.web.name}"
  }
}

resource "aws_security_group" "instance_app" {
  name   = "${local.namespace}-sg-instance-${local.sg.web.name}"
  vpc_id = local.vpc_id

  ingress {
    from_port       = local.sg.web.allow_access.port
    to_port         = local.sg.web.allow_access.port
    protocol        = "tcp"
    security_groups = local.sg.web.allow_access.security_group_ids
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.namespace}-sg-instance-${local.sg.web.name}"
  }
}

#
# was
#   web 리소스는 이름(this)을 그대로 둔다. 바꾸면 기존 web 리소스가 삭제 후 재생성된다
#
resource "aws_autoscaling_group" "was" {
  name = "${local.namespace}-asg-${local.asg.was.name}"

  min_size         = local.asg.was.min_size
  max_size         = local.asg.was.max_size
  desired_capacity = local.asg.was.desired_capacity
  # 인스턴스를 띄울 서브넷 목록
  vpc_zone_identifier = local.asg.was.vpc_zone_identifier

  target_group_arns = local.asg.was.target_group_arns

  health_check_type         = local.asg.was.health_check_type
  health_check_grace_period = local.asg.was.health_check_grace_period

  launch_template {
    id      = aws_launch_template.was.id
    version = "$Latest"
  }

  instance_refresh {
    strategy = local.asg.was.instance_refresh.strategy

    preferences {
      min_healthy_percentage = local.asg.was.instance_refresh.preferences.min_healthy_percentage
      max_healthy_percentage = local.asg.was.instance_refresh.preferences.max_healthy_percentage
      instance_warmup        = local.asg.was.instance_refresh.preferences.instance_warmup
    }
    triggers = ["tag"]
  }

  tag {
    key                 = "DeployVersion"
    value               = "${local.namespace}-asg-${local.asg.was.deploy_version}"
    propagate_at_launch = true
  }
}

resource "aws_launch_template" "was" {
  name = "${local.namespace}-lt-${local.lt.was.name}"

  image_id               = local.lt.was.image_id
  instance_type          = local.lt.was.instance_type
  vpc_security_group_ids = [aws_security_group.instance_was.id, local.sg.was.db_access_sg_id]
  update_default_version = true

  iam_instance_profile {
    name = aws_iam_instance_profile.this.name
  }

  user_data = local.lt.was.user_data

  tag_specifications {
    resource_type = "instance"
    tags          = { Name = "${local.namespace}-instance-${local.lt.was.name}" }
  }

  tags = {
    Name = "${local.namespace}-lt-${local.lt.was.name}"
  }
}

resource "aws_security_group" "instance_was" {
  name   = "${local.namespace}-sg-instance-${local.sg.was.name}"
  vpc_id = local.vpc_id

  # ALB에서 오는 WAS 포트만 허용
  ingress {
    from_port       = local.sg.was.allow_access.port
    to_port         = local.sg.was.allow_access.port
    protocol        = "tcp"
    security_groups = local.sg.was.allow_access.security_group_ids
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.namespace}-sg-instance-${local.sg.was.name}"
  }
}