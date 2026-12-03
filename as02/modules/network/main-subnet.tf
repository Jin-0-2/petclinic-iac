# 퍼블릭 서브넷_0
resource "aws_subnet" "public_0" {
  vpc_id                  = aws_vpc.this.id
  cidr_block              = local.subnet_public[0].cidr_block
  availability_zone       = local.subnet_public[0].availability_zone
  map_public_ip_on_launch = local.subnet_public[0].map_public_ip_on_launch

  tags = {
    Name = "${local.namespace}-subnet-${local.subnet_public[0].name}"
  }
}

# 라우팅 테이블_0 0.0.0.0/0 -> IGW
resource "aws_route_table" "public_0" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }

  tags = {
    Name = "${local.namespace}-rtb-${local.subnet_public[0].name}"
  }
}

# 퍼블릭 서브넷_0과 라우팅 테이블_0 연결
resource "aws_route_table_association" "subnet_0" {
  subnet_id      = aws_subnet.public_0.id
  route_table_id = aws_route_table.public_0.id
}

# 퍼블릭 서브넷_1
resource "aws_subnet" "public_1" {
  vpc_id                  = aws_vpc.this.id
  cidr_block              = local.subnet_public[1].cidr_block
  availability_zone       = local.subnet_public[1].availability_zone
  map_public_ip_on_launch = local.subnet_public[1].map_public_ip_on_launch

  tags = {
    Name = "${local.namespace}-subnet-${local.subnet_public[1].name}"
  }
}

# 라우팅 테이블_1 0.0.0.0/0 -> IGW
resource "aws_route_table" "public_1" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }

  tags = {
    Name = "${local.namespace}-rtb-${local.subnet_public[1].name}"
  }
}

# 퍼블릭 서브넷_1과 라우팅 테이블_1 연결
resource "aws_route_table_association" "subnet_1" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.public_1.id
}



# 프라이빗 서브넷_web_a
resource "aws_subnet" "private_web_a" {
  vpc_id                  = aws_vpc.this.id
  cidr_block              = local.subnet_private["private-web-a"].cidr_block
  availability_zone       = local.subnet_private["private-web-a"].availability_zone
  map_public_ip_on_launch = local.subnet_private["private-web-a"].map_public_ip_on_launch

  tags = {
    Name = "${local.namespace}-subnet-${local.subnet_private["private-web-a"].name}"
  }
}

# 라우팅 테이블_web_a 0.0.0.0/0 -> NATGW
resource "aws_route_table" "private_web_a" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.this.id
  }

  tags = {
    Name = "${local.namespace}-rtb-${local.subnet_private["private-web-a"].name}"
  }
}

# 프라이빗 서브넷_web_a과 라우팅 테이블_web_a 연결
resource "aws_route_table_association" "private_web_a" {
  subnet_id      = aws_subnet.private_web_a.id
  route_table_id = aws_route_table.private_web_a.id
}

# 프라이빗 서브넷_web_b
resource "aws_subnet" "private_web_b" {
  vpc_id                  = aws_vpc.this.id
  cidr_block              = local.subnet_private["private-web-b"].cidr_block
  availability_zone       = local.subnet_private["private-web-b"].availability_zone
  map_public_ip_on_launch = local.subnet_private["private-web-b"].map_public_ip_on_launch

  tags = {
    Name = "${local.namespace}-subnet-${local.subnet_private["private-web-b"].name}"
  }
}

# 라우팅 테이블_web_b 0.0.0.0/0 -> NATGW
resource "aws_route_table" "private_web_b" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.this.id
  }

  tags = {
    Name = "${local.namespace}-rtb-${local.subnet_private["private-web-b"].name}"
  }
}

# 프라이빗 서브넷_web_b과 라우팅 테이블_web_b 연결
resource "aws_route_table_association" "private_web_b" {
  subnet_id      = aws_subnet.private_web_b.id
  route_table_id = aws_route_table.private_web_b.id
}

# 프라이빗 서브넷_was_a
resource "aws_subnet" "private_was_a" {
  vpc_id                  = aws_vpc.this.id
  cidr_block              = local.subnet_private["private-was-a"].cidr_block
  availability_zone       = local.subnet_private["private-was-a"].availability_zone
  map_public_ip_on_launch = local.subnet_private["private-was-a"].map_public_ip_on_launch

  tags = {
    Name = "${local.namespace}-subnet-${local.subnet_private["private-was-a"].name}"
  }
}

# 라우팅 테이블_was_a 0.0.0.0/0 -> NATGW
resource "aws_route_table" "private_was_a" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.this.id
  }

  tags = {
    Name = "${local.namespace}-rtb-${local.subnet_private["private-was-a"].name}"
  }
}

# 프라이빗 서브넷_was_a과 라우팅 테이블_was_a 연결
resource "aws_route_table_association" "private_was_a" {
  subnet_id      = aws_subnet.private_was_a.id
  route_table_id = aws_route_table.private_was_a.id
}

# 프라이빗 서브넷_was_b
resource "aws_subnet" "private_was_b" {
  vpc_id                  = aws_vpc.this.id
  cidr_block              = local.subnet_private["private-was-b"].cidr_block
  availability_zone       = local.subnet_private["private-was-b"].availability_zone
  map_public_ip_on_launch = local.subnet_private["private-was-b"].map_public_ip_on_launch

  tags = {
    Name = "${local.namespace}-subnet-${local.subnet_private["private-was-b"].name}"
  }
}

# 라우팅 테이블_was_b 0.0.0.0/0 -> NATGW
resource "aws_route_table" "private_was_b" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.this.id
  }

  tags = {
    Name = "${local.namespace}-rtb-${local.subnet_private["private-was-b"].name}"
  }
}

# 프라이빗 서브넷_was_b과 라우팅 테이블_was_b 연결
resource "aws_route_table_association" "private_was_b" {
  subnet_id      = aws_subnet.private_was_b.id
  route_table_id = aws_route_table.private_was_b.id
}

# 프라이빗 서브넷_db_a
resource "aws_subnet" "private_db_a" {
  vpc_id                  = aws_vpc.this.id
  cidr_block              = local.subnet_private["private-db-a"].cidr_block
  availability_zone       = local.subnet_private["private-db-a"].availability_zone
  map_public_ip_on_launch = local.subnet_private["private-db-a"].map_public_ip_on_launch

  tags = {
    Name = "${local.namespace}-subnet-${local.subnet_private["private-db-a"].name}"
  }
}

# 라우팅 테이블_db_a natgw 연결 없음
resource "aws_route_table" "private_db_a" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "${local.namespace}-rtb-${local.subnet_private["private-db-a"].name}"
  }
}

# 프라이빗 서브넷_db_a과 라우팅 테이블_db_a 연결
resource "aws_route_table_association" "private_db_a" {
  subnet_id      = aws_subnet.private_db_a.id
  route_table_id = aws_route_table.private_db_a.id
}

# 프라이빗 서브넷_db_b
resource "aws_subnet" "private_db_b" {
  vpc_id                  = aws_vpc.this.id
  cidr_block              = local.subnet_private["private-db-b"].cidr_block
  availability_zone       = local.subnet_private["private-db-b"].availability_zone
  map_public_ip_on_launch = local.subnet_private["private-db-b"].map_public_ip_on_launch

  tags = {
    Name = "${local.namespace}-subnet-${local.subnet_private["private-db-b"].name}"
  }
}

# 라우팅 테이블_db_b natgw 연결 없음
resource "aws_route_table" "private_db_b" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "${local.namespace}-rtb-${local.subnet_private["private-db-b"].name}"
  }
}

# 프라이빗 서브넷_db_b과 라우팅 테이블_db_b 연결
resource "aws_route_table_association" "private_db_b" {
  subnet_id      = aws_subnet.private_db_b.id
  route_table_id = aws_route_table.private_db_b.id
}