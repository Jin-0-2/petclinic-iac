output "vpc" {
  value = {
    id = aws_vpc.this.id
  }
}

output "subnets" {
  value = {
    (local.subnet_public[0].name) = {
      id         = aws_subnet.public_0.id
      cidr_block = aws_subnet.public_0.cidr_block
    }

    (local.subnet_public[1].name) = {
      id         = aws_subnet.public_1.id
      cidr_block = aws_subnet.public_1.cidr_block
    }
    
    (local.subnet_private[0].name) = {
      id         = aws_subnet.private_web_a.id
      cidr_block = aws_subnet.private_web_a.cidr_block
    }

    (local.subnet_private[1].name) = {
      id         = aws_subnet.private_web_b.id
      cidr_block = aws_subnet.private_web_b.cidr_block
    }

    (local.subnet_private[2].name) = {
      id         = aws_subnet.private_was_a.id
      cidr_block = aws_subnet.private_was_a.cidr_block
    }

    (local.subnet_private[3].name) = {
      id         = aws_subnet.private_was_b.id
      cidr_block = aws_subnet.private_was_b.cidr_block
    }

    (local.subnet_private[4].name) = {
      id         = aws_subnet.private_db_a.id
      cidr_block = aws_subnet.private_db_a.cidr_block
    }

    (local.subnet_private[5].name) = {
      id         = aws_subnet.private_db_b.id
      cidr_block = aws_subnet.private_db_b.cidr_block
    }
  }
}