# 신뢰 정책
resource "aws_iam_role" "instance" {
  name = "${local.namespace}-iamrole-${local.iamrole.name}"

  assume_role_policy = local.iamrole.assume_role_policy

  tags = {
    Name = "${local.namespace}-iamrole-${local.iamrole.name}"
  }
}

# IAM Role
resource "aws_iam_role_policy_attachment" "instance" {
  role = aws_iam_role.instance.name
  # 권한 정책
  policy_arn = local.iamrole.policy_arn
}

# IAM profile
resource "aws_iam_instance_profile" "instance" {
  name = "${local.namespace}-iamrole-${local.iamrole.name}"
  role = aws_iam_role.instance.name

  tags = {
    Name = "${local.namespace}-iamrole-${local.iamrole.name}"
  }
}

# 보안 그룹
resource "aws_security_group" "instance" {
  name = "${local.namespace}-sg-${local.iamrole.name}"

  vpc_id = local.vpc_id

  ingress {
    from_port   = local.instance.allow_access.port
    to_port     = local.instance.allow_access.port
    protocol    = "tcp"
    cidr_blocks = local.instance.allow_access.cidr_blocks
  }

  # 아웃 바운드는 고정이라 local로 안뺌
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.namespace}-sg-${local.iamrole.name}"
  }
}

# 인스턴스 만들기
resource "aws_instance" "app" {
  ami           = local.instance.ami
  instance_type = var.instance_type

  # Public IP 제공
  associate_public_ip_address = local.instance.associate_public_ip_address

  # Subnet ID 지정
  subnet_id = local.instance.subnet_id

  user_data_base64 = local.instance.user_data_base64
  user_data_replace_on_change = true

  vpc_security_group_ids = [aws_security_group.instance.id]
  iam_instance_profile   = aws_iam_instance_profile.instance.name

  # 명시적으로 의존 관계 선언
  depends_on = [aws_iam_role_policy_attachment.instance]

  # 태그
  tags = {
    Name = "${local.namespace}-instance-${local.instance.app.name}"
  }
}

resource "aws_instance" "was" {
  ami           = local.instance.ami
  instance_type = var.instance_type

  # Public IP 제공
  associate_public_ip_address = local.instance.associate_public_ip_address

  # Subnet ID 지정
  subnet_id = local.instance.subnet_id

  user_data_base64 = local.instance.user_data_base64
  user_data_replace_on_change = true

  vpc_security_group_ids = [aws_security_group.instance.id]
  iam_instance_profile   = aws_iam_instance_profile.instance.name

  # 명시적으로 의존 관계 선언
  depends_on = [aws_iam_role_policy_attachment.instance]

  # 태그
  tags = {
    Name = "${local.namespace}-instance-${local.instance.was.name}"
  }
}

/*
# ==================== VPC ====================
resource "aws_vpc" "this" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${local.namespace}-vpc-${local.vpc.name}"
  }
}

# ==================== 서브넷 ====================
resource "aws_subnet" "public_a" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = local.subnet.public_a.cidr_block
  availability_zone = local.subnet.public_a.availability_zone
  # 공인 IP 허용
  map_public_ip_on_launch = local.subnet.public_a.map_public_ip_on_launch

  tags = {
    Name = "${local.namespace}-vpc-${local.subnet.public_a.name}"
  }
}

resource "aws_subnet" "public_c" {
  vpc_id                  = aws_vpc.this.id
  cidr_block              = local.subnet.public_c.cidr_block
  availability_zone       = local.subnet.public_c.availability_zone
  map_public_ip_on_launch = local.subnet.public_c.map_public_ip_on_launch

  tags = {
    Name = "${local.namespace}-vpc-${local.subnet.public_c.name}"
  }
}

resource "aws_subnet" "web_a" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = local.subnet.web_a.cidr_block
  availability_zone = local.subnet.web_a.availability_zone

  tags = {
    Name = "${local.namespace}-vpc-${local.subnet.web_a.name}"
  }
}

resource "aws_subnet" "web_c" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = local.subnet.web_c.cidr_block
  availability_zone = local.subnet.web_c.availability_zone

  tags = {
    Name = "${local.namespace}-vpc-${local.subnet.web_c.name}"
  }
}

resource "aws_subnet" "was_a" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = local.subnet.was_a.cidr_block
  availability_zone = local.subnet.was_a.availability_zone

  tags = {
    Name = "${local.namespace}-vpc-${local.subnet.was_a.name}"
  }
}

resource "aws_subnet" "was_c" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = local.subnet.was_c.cidr_block
  availability_zone = local.subnet.was_c.availability_zone

  tags = {
    Name = "${local.namespace}-vpc-${local.subnet.was_c.name}"
  }
}

resource "aws_subnet" "db_a" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = local.subnet.db_a.cidr_block
  availability_zone = local.subnet.db_a.availability_zone

  tags = {
    Name = "${local.namespace}-vpc-${local.subnet.db_a.name}"
  }
}

resource "aws_subnet" "db_c" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = local.subnet.db_c.cidr_block
  availability_zone = local.subnet.db_c.availability_zone

  tags = {
    Name = "${local.namespace}-vpc-${local.subnet.db_c.name}"
  }
}

# ==================== IGW · 리전 NAT ====================




# ==================== 라우팅 테이블 ====================
# local 경로는 자동 생성
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = local.routing_tables.public.cidr_block
    gateway_id = aws_internet_gateway.this.id
  }

  tags = {
    Name = "${local.namespace}-vpc-${local.routing_tables.public.name}"
  }
}

resource "aws_route_table" "private_a" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block     = local.routing_tables.private_a.cidr_block
    nat_gateway_id = aws_nat_gateway.this.id
  }

  tags = {
    Name = "${local.namespace}-vpc-${local.routing_tables.private_a.name}"
  }
}

resource "aws_route_table" "private_c" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block     = local.routing_tables.private_c.cidr_block
    nat_gateway_id = aws_nat_gateway.this.id
  }

  tags = {
    Name = "${local.namespace}-vpc-${local.routing_tables.private_c.name}"
  }
}

resource "aws_route_table" "db" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "${local.namespace}-vpc-${local.routing_tables.db.name}"
  }
}

# ==================== 서브넷 ↔ 라우팅 테이블 연결 ====================
# public 서브넷 -> public
resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_c" {
  subnet_id      = aws_subnet.public_c.id
  route_table_id = aws_route_table.public.id
}

# web_a, was_a -> private_a
resource "aws_route_table_association" "web_a" {
  subnet_id      = aws_subnet.web_a.id
  route_table_id = aws_route_table.private_a.id
}

resource "aws_route_table_association" "was_a" {
  subnet_id      = aws_subnet.was_a.id
  route_table_id = aws_route_table.private_a.id
}

# web_c, was_c -> private_c
resource "aws_route_table_association" "web_c" {
  subnet_id      = aws_subnet.web_c.id
  route_table_id = aws_route_table.private_c.id
}

resource "aws_route_table_association" "was_c" {
  subnet_id      = aws_subnet.was_c.id
  route_table_id = aws_route_table.private_c.id
}

# db_a, db_c -> db
resource "aws_route_table_association" "db_a" {
  subnet_id      = aws_subnet.db_a.id
  route_table_id = aws_route_table.db.id
}

resource "aws_route_table_association" "db_c" {
  subnet_id      = aws_subnet.db_c.id
  route_table_id = aws_route_table.db.id
}

# ==================== 보안 그룹 (직전 계층만 허용) ====================

# 외부 ALB : 인터넷 → 80
resource "aws_security_group" "alb_ext" {
  name        = "${local.namespace}-sg-${local.security_groups.alb_ext.name}"
  description = local.security_groups.alb_ext.description
  vpc_id      = aws_vpc.this.id

  ingress {
    description = "HTTP from internet"
    from_port   = local.security_groups.alb_ext.port
    to_port     = local.security_groups.alb_ext.port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.namespace}-sg-${local.security_groups.alb_ext.name}"
  }
}

# WEB : 외부 ALB → 80
resource "aws_security_group" "web" {
  name        = "${local.namespace}-sg-${local.security_groups.web.name}"
  description = local.security_groups.web.description
  vpc_id      = aws_vpc.this.id

  ingress {
    description     = local.security_groups.web.description
    from_port       = local.instance.web_a.allow_access.port
    to_port         = local.instance.web_a.allow_access.port
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_ext.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.namespace}-sg-${local.security_groups.web.name}"
  }
}

# 내부 ALB : WEB → 8000
resource "aws_security_group" "alb_int" {
  name        = "${local.namespace}-sg-${local.security_groups.alb_int.name}"
  description = local.security_groups.alb_int.description
  vpc_id      = aws_vpc.this.id

  ingress {
    description     = local.security_groups.alb_int.description
    from_port       = local.security_groups.alb_int.port
    to_port         = local.security_groups.alb_int.port
    protocol        = "tcp"
    security_groups = [aws_security_group.web.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.namespace}-sg-${local.security_groups.alb_int.name}"
  }
}

# WAS : 내부 ALB → 8000
resource "aws_security_group" "was" {
  name        = "${local.namespace}-sg-${local.security_groups.was.name}"
  description = local.security_groups.was.description
  vpc_id      = aws_vpc.this.id

  ingress {
    description     = local.security_groups.was.description
    from_port       = local.instance.was_a.allow_access.port
    to_port         = local.instance.was_a.allow_access.port
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_int.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.namespace}-sg-${local.security_groups.was.name}"
  }
}

# DB : WAS → 3306
resource "aws_security_group" "db" {
  name        = "${local.namespace}-sg-${local.security_groups.db.name}"
  description = local.security_groups.db.description
  vpc_id      = aws_vpc.this.id

  ingress {
    description     = local.security_groups.db.description
    from_port       = local.security_groups.db.port
    to_port         = local.security_groups.db.port
    protocol        = "tcp"
    security_groups = [aws_security_group.was.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.namespace}-sg-${local.security_groups.db.name}"
  }
}


# ==================== IAM (SSM) ====================
resource "aws_iam_role" "ec2" {
  name               = "${local.namespace}-iamrole-${local.iamrole.ec2.name}"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume.json

  tags = {
    Name = "${local.namespace}-iamrole-${local.iamrole.ec2.name}"
  }
}

resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.ec2.name
  policy_arn = data.aws_iam_policy.ssm_core.arn
}

resource "aws_iam_instance_profile" "ec2" {
  name = "${local.namespace}-iamprofile-${local.iamrole.ec2.name}"
  role = aws_iam_role.ec2.name

  tags = {
    Name = "${local.namespace}-iamprofile-${local.iamrole.ec2.name}"
  }
}

# ==================== EC2 ====================
resource "aws_instance" "web_a" {
  ami                    = local.instance.web_a.ami
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.web_a.id
  vpc_security_group_ids = [aws_security_group.web.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2.name

  metadata_options {
    http_tokens                 = local.instance.web_a.metadata_options.http_tokens
    http_put_response_hop_limit = local.instance.web_a.metadata_options.http_put_response_hop_limit
  }

  root_block_device {
    volume_type = local.instance.web_a.root_block_device.volume_type
    volume_size = local.instance.web_a.root_block_device.volume_size
    encrypted   = local.instance.web_a.root_block_device.encrypted
  }

  tags = {
    Name = "${local.namespace}-ec2-${local.instance.web_a.name}"
  }

  depends_on = [
    aws_iam_role_policy_attachment.ssm,
    aws_route_table_association.web_a, # NAT 경로가 붙은 뒤 생성 → SSM 등록 안정
  ]
}

resource "aws_instance" "was_a" {
  ami                    = local.instance.was_a.ami
  instance_type          = local.instance.was_a.instance_type
  subnet_id              = aws_subnet.was_a.id
  vpc_security_group_ids = [aws_security_group.was.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2.name

  metadata_options {
    http_tokens                 = local.instance.was_a.metadata_options.http_tokens
    http_put_response_hop_limit = local.instance.was_a.metadata_options.http_put_response_hop_limit
  }

  root_block_device {
    volume_type = local.instance.was_a.root_block_device.volume_type
    volume_size = local.instance.was_a.root_block_device.volume_size
    encrypted   = local.instance.was_a.root_block_device.encrypted
  }

  tags = {
    Name = "${local.namespace}-ec2-${local.instance.was_a.name}"
  }

  depends_on = [
    aws_iam_role_policy_attachment.ssm,
    aws_route_table_association.was_a,
  ]
}

# ==================== 테스트용 (① 단계 확인) ====================

# 테스트 SG : 인터넷 → 80 (22번 없음)
resource "aws_security_group" "test_web" {
  name        = "${local.namespace}-sg-${local.security_groups.test_web.name}"
  description = local.security_groups.test_web.description
  vpc_id      = aws_vpc.this.id

  ingress {
    description = "HTTP from internet"
    from_port   = local.security_groups.test_web.port
    to_port     = local.security_groups.test_web.port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.namespace}-sg-${local.security_groups.test_web.name}"
  }
}

# 테스트 EC2 : 퍼블릭 서브넷 → 공인 IP 자동 할당
resource "aws_instance" "test_web" {
  ami                    = local.instance.test_web.ami
  instance_type          = local.instance.test_web.instance_type
  subnet_id              = aws_subnet.public_a.id
  vpc_security_group_ids = [aws_security_group.test_web.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2.name
  associate_public_ip_address = local.instance.test_web.associate_public_ip_address

  metadata_options {
    http_tokens                 = local.instance.test_web.metadata_options.http_tokens
    http_put_response_hop_limit = local.instance.test_web.metadata_options.http_put_response_hop_limit
  }

  root_block_device {
    volume_type = local.instance.test_web.root_block_device.volume_type
    volume_size = local.instance.test_web.root_block_device.volume_size
    encrypted   = local.instance.test_web.root_block_device.encrypted
  }

  depends_on = [
    aws_iam_role_policy_attachment.ssm,
    aws_route_table_association.public_a,
  ]

  tags = {
    Name = "${local.namespace}-ec2-${local.instance.test_web.name}"
  }
}

# # ==================== 외부 ALB ====================
# resource "aws_lb" "ext" {
#   name               = "${local.namespace}-alb-${local.alb.external.name}"
#   internal           = false              # 인터넷 경계
#   load_balancer_type = local.alb.external.load_balancer_type
#   security_groups    = [aws_security_group.alb_ext.id]
#   subnets            = [aws_subnet.public_a.id, aws_subnet.public_c.id]

#   tags = {
#     Name = "${local.namespace}-alb-${local.alb.external.name}"
#   }
# }

# # target group - web
# resource "aws_lb_target_group" "web" {
#   name     = "${local.namespace}-tg-${local.target_group.web.name}"
#   port     = local.instance.web_a.allow_access.port
#   protocol = local.target_group.web.protocol
#   vpc_id   = aws_vpc.this.id

#   health_check {
#     path                = local.target_group.web.health_check.path
#     matcher             = local.target_group.web.health_check.matcher
#     interval            = local.target_group.web.health_check.interval
#     timeout             = local.target_group.web.health_check.timeout
#     healthy_threshold   = local.target_group.web.health_check.healthy_threshold
#     unhealthy_threshold = local.target_group.web.health_check.unhealthy_threshold
#   }

#   tags = {
#     Name = "${local.namespace}-tg-${local.target_group.web.name}"
#   }
# }

# # 대상 등록 (콘솔의 "대상 등록" → 별도 리소스)
# resource "aws_lb_target_group_attachment" "web_a" {
#   target_group_arn = aws_lb_target_group.web.arn
#   target_id        = aws_instance.web_a.id
#   port             = local.target_group.web.port
# }

# # 리스너 (콘솔에서는 ALB 화면에서 같이 만들었지만 → 별도 리소스)
# resource "aws_lb_listener" "http" {
#   load_balancer_arn = aws_lb.ext.arn
#   port              = local.alb.external.listener.port
#   protocol          = local.alb.external.listener.protocol

#   default_action {
#     type             = local.alb.external.listener.default_action.type
#     target_group_arn = aws_lb_target_group.web.arn
#   }
# }
*/
