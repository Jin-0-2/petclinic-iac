resource "aws_db_subnet_group" "this" {
  name       = "${local.namespace}-dbsubnet-${local.db.name}"
  subnet_ids = local.db.subnet_ids

  tags = {
    Name = "${local.namespace}-dbsubnet-${local.db.name}"
  }
}

resource "aws_security_group" "db_app" {
  name = "${local.namespace}-sg-db-${local.db.name}"

  vpc_id = local.vpc_id

  # WAS 보안 그룹이 붙은 인스턴스에서 오는 DB 포트만 허용
  ingress {
    from_port       = local.db.port
    to_port         = local.db.port
    protocol        = "tcp"
    security_groups = local.db.allow_access.security_group_ids
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.namespace}-sg-db-${local.db.name}"
  }
}

resource "aws_db_instance" "this" {
  identifier = "${local.namespace}-db-${local.db.name}"

  engine            = local.db.engine
  engine_version    = local.db.engine_version
  instance_class    = local.db.instance_class
  allocated_storage = local.db.allocated_storage
  storage_type      = local.db.storage_type

  db_name  = local.db.db_name
  username = local.db.username
  password = local.db.password
  port     = local.db.port

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.db_app.id]
  publicly_accessible    = local.db.publicly_accessible

  # 실습용: 삭제 시 최종 스냅샷을 생성하지 않고, 자동 백업을 사용하지 않는다
  skip_final_snapshot     = true
  backup_retention_period = 0
  deletion_protection     = false

  tags = {
    Name = "${local.namespace}-db-${local.db.name}"
  }
}
