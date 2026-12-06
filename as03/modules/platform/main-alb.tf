resource "aws_lb" "this" {
  name = "${local.namespace}-lb-${local.lb.name}"

  internal           = local.lb.internal
  load_balancer_type = local.lb.load_balancer_type

  subnets         = local.lb.subnets
  security_groups = [aws_security_group.lb_app.id]

  tags = {
    Name = "${local.namespace}-lb-${local.lb.name}"
  }
}

resource "aws_lb_listener" "this" {
  port     = local.lb.listener.port
  protocol = local.lb.listener.protocol

  load_balancer_arn = aws_lb.this.arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this.arn
  }
}

# API 문서(/api/docs 등)는 외부에 노출하지 않는다 (예전 WEB 프록시의 ProxyPass ... ! 역할)
# 우선순위 숫자가 작을수록 먼저 평가되므로 아래 was 규칙보다 앞에 둔다
resource "aws_lb_listener_rule" "was_docs_block" {
  listener_arn = aws_lb_listener.this.arn
  priority     = 5

  condition {
    path_pattern {
      values = ["/api/docs*", "/api/redoc*", "/api/openapi.json"]
    }
  }

  action {
    type = "fixed-response"

    fixed_response {
      content_type = "text/plain"
      message_body = "Not Found"
      status_code  = "404"
    }
  }
}

# /api/* → WAS. 앞의 /api 를 떼고 보낸다 (/api/login → /login)
resource "aws_lb_listener_rule" "was" {
  listener_arn = aws_lb_listener.this.arn # 기존 리스너 그대로 사용
  priority     = 10

  condition {
    path_pattern {
      regex_values = ["^/api/.*"]
    }
  }

  transform {
    type = "url-rewrite"

    url_rewrite_config {
      rewrite {
        regex   = "^/api/(.*)$"
        replace = "/$1"
      }
    }
  }

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.was.arn
  }
}


# web
resource "aws_lb_target_group" "this" {
  name = "${local.namespace}-tg-${local.lb.name}-${local.lb.target_group.web.name}"

  vpc_id      = local.vpc_id
  port        = local.lb.target_group.web.port
  protocol    = local.lb.target_group.web.protocol
  target_type = local.lb.target_group.web.target_type

  health_check {
    enabled             = local.lb.target_group.web.health_check.enabled
    port                = local.lb.target_group.web.health_check.port
    protocol            = local.lb.target_group.web.health_check.protocol
    path                = local.lb.target_group.web.health_check.path
    healthy_threshold   = local.lb.target_group.web.health_check.healthy_threshold
    unhealthy_threshold = local.lb.target_group.web.health_check.unhealthy_threshold
    timeout             = local.lb.target_group.web.health_check.timeout
    interval            = local.lb.target_group.web.health_check.interval
  }

  tags = {
    Name = "${local.namespace}-tg-${local.lb.name}-${local.lb.target_group.web.name}"
  }
}

# was
resource "aws_lb_target_group" "was" {
  name = "${local.namespace}-tg-${local.lb.name}-${local.lb.target_group.was.name}"

  vpc_id      = local.vpc_id
  port        = local.lb.target_group.was.port
  protocol    = local.lb.target_group.was.protocol
  target_type = local.lb.target_group.was.target_type

  health_check {
    enabled             = local.lb.target_group.was.health_check.enabled
    port                = local.lb.target_group.was.health_check.port
    protocol            = local.lb.target_group.was.health_check.protocol
    path                = local.lb.target_group.was.health_check.path
    healthy_threshold   = local.lb.target_group.was.health_check.healthy_threshold
    unhealthy_threshold = local.lb.target_group.was.health_check.unhealthy_threshold
    timeout             = local.lb.target_group.was.health_check.timeout
    interval            = local.lb.target_group.was.health_check.interval
  }

  tags = {
    Name = "${local.namespace}-tg-${local.lb.name}-${local.lb.target_group.was.name}"
  }
}


# lb 보안 그룹
resource "aws_security_group" "lb_app" {
  name   = "${local.namespace}-sg-lb-${local.lb.name}"
  vpc_id = local.vpc_id

  ingress {
    to_port     = local.lb.listener.port
    from_port   = local.lb.listener.port
    cidr_blocks = local.lb.listener.cidr_blocks
    protocol    = "tcp"
  }

  egress {
    to_port     = 0
    from_port   = 0
    cidr_blocks = ["0.0.0.0/0"]
    protocol    = "-1"
  }

  tags = {
    Name = "${local.namespace}-sg-lb-${local.lb.name}"
  }
}