output "vpc" {
  value = {
    id = aws_vpc.this.id
  }
}

output "subnet" {
  value = {
    (local.public_subnet[0].name) = {
      id = aws_subnet.public_0.id
    }

    (local.public_subnet[1].name) = {
      id = aws_subnet.public_1.id
    }

    (local.private_subnet[0].name) = {
      id = aws_subnet.private_web_a.id
    }

    (local.private_subnet[1].name) = {
      id = aws_subnet.private_web_b.id
    }

    (local.private_subnet[2].name) = {
      id = aws_subnet.private_was_a.id
    }

    (local.private_subnet[3].name) = {
      id = aws_subnet.private_was_b.id
    }

    (local.private_subnet[4].name) = {
      id = aws_subnet.private_db_a.id
    }

    (local.private_subnet[5].name) = {
      id = aws_subnet.private_db_b.id
    }
  }
}