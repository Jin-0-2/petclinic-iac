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
  vpc_id                  = aws_vpc.this.id
  cidr_block              = local.subnet.public_a.cidr_block
  availability_zone       = local.subnet.public_a.availability_zone
  # 공인 IP 허용
  map_public_ip_on_launch = local.subnet.public_a.map_public_ip_on_launch

  tags = {
    Name = "${local.namespace}-vpc-${local.subnet.public_a.name}"
  }
}

resource "aws_subnet" "public_c" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = local.subnet.public_c.cidr_block
  availability_zone       = local.subnet.public_c.availability_zone
  map_public_ip_on_launch = local.subnet.public_c.map_public_ip_on_launch

  tags = {
    Name = "${local.namespace}-vpc-${local.subnet.public_c.name}"
  }
}

resource "aws_subnet" "web_a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = local.subnet.web_a.cidr_block
  availability_zone = local.subnet.web_a.availability_zone

  tags = {
    Name = "${local.namespace}-vpc-${local.subnet.web_a.name}"
  }
}

resource "aws_subnet" "web_c" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = local.subnet.web_c.cidr_block
  availability_zone = local.subnet.web_c.availability_zone

  tags = {
    Name = "${local.namespace}-vpc-${local.subnet.web_c.name}"
  }
}

resource "aws_subnet" "was_a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = local.subnet.was_a.cidr_block
  availability_zone = local.subnet.was_a.availability_zone

  tags = {
    Name = "${local.namespace}-vpc-${local.subnet.was_a.name}"
  }
}

resource "aws_subnet" "was_c" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = local.subnet.was_c.cidr_block
  availability_zone = local.subnet.was_c.availability_zone

  tags = {
    Name = "${local.namespace}-vpc-${local.subnet.was_c.name}"
  }
}

resource "aws_subnet" "db_a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = local.subnet.db_a.cidr_block
  availability_zone = local.subnet.db_a.cidr_bavailability_zonelock

  tags = {
    Name = "${local.namespace}-vpc-${local.subnet.db_a.name}"
  }
}

resource "aws_subnet" "db_c" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = local.subnet.db_c.cidr_block
  availability_zone = local.subnet.db_c.availability_zone

  tags = {
    Name = "${local.namespace}-vpc-${local.subnet.db_c.name}"
  }
}

# ==================== IGW · 리전 NAT ====================
resource "aws_internet_gateway" "this" {
  # 자동 attach
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${local.namespace}-vpc-${local.igw.name}"
  }
}

resource "aws_nat_gateway" "this" {
  vpc_id            = aws_vpc.main.id
  availability_mode = local.nat.availability_mode

  tags = {
    Name = "${local.namespace}-vpc-${local.nat.name}"
  }

  depends_on = [aws_internet_gateway.this]
}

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
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = local.routing_tables.priavate_a.cidr_block
    nat_gateway_id = aws_nat_gateway.main.id
  }

  tags = {
    Name = "${local.namespace}-vpc-${local.routing_tables.private_a.name}"
  }
}

resource "aws_route_table" "private_c" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = local.routing_tables.priavate_c.cidr_block
    nat_gateway_id = aws_nat_gateway.main.id
  }

  tags = {
    Name = "${local.namespace}-vpc-${local.routing_tables.private_c.name}"
  }
}

resource "aws_route_table" "db" {
  vpc_id = aws_vpc.main.id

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

# 신뢰 정책
resource "aws_iam_role" "this" {
  name = "${local.namespace}-iamrole-${local.iamrole.name}"

  assume_role_policy = local.iamrole.assume_role_policy

  tags = {
    Name = "${local.namespace}-iamrole-${local.iamrole.name}"
  }
}

# IAM Role
resource "aws_iam_role_policy_attachment" "this" {
  role = aws_iam_role.this.name
  # 권한 정책
  policy_arn = local.iamrole.policy_arn
}

# IAM profile
resource "aws_iam_instance_profile" "this" {
  name = "${local.namespace}-iamrole-${local.iamrole.name}"
  role = aws_iam_role.this.name

  tags = {
    Name = "${local.namespace}-iamrole-${local.iamrole.name}"
  }
}

# 보안 그룹
resource "aws_security_group" "this" {
  name = "${local.namespace}-sg-${local.iamrole.name}-${local.instance.name}"

  # vpc_id = local.vpc_id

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
    Name = "${local.namespace}-sg-${local.iamrole.name}-${local.instance.name}"
  }
}

# 인스턴스 만들기
resource "aws_instance" "this" {
  ami           = local.instance.ami
  instance_type = var.instance_type

  # Public IP 제공
  associate_public_ip_address = local.instance.associate_public_ip_address

  # Subnet ID 지정
  subnet_id = local.instance.subnet_id

  vpc_security_group_ids = [aws_security_group.this.id]
  iam_instance_profile   = aws_iam_instance_profile.this.name

  # 명시적으로 의존 관계 선언
  depends_on = [aws_iam_role_policy_attachment.this]

  # 태그
  tags = {
    Name = "${local.namespace}-instance-${local.instance.name}"
  }
}