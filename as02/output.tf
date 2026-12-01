output "instance" {
  value = {
    (local.instance.name) = {
      id        = aws_instance.app.id
      public_ip = aws_instance.app.public_ip
    }
  }
}

output "app_endpoint" {
  value = "http://${aws_instance.app.public_ip}:${local.instance.allow_access.port}"
}


/*
output "instance_web_a" {
  value = {
    (local.instance.web_a.name) = {
      id        = aws_instance.web_a.id
      public_ip = aws_instance.web_a.private_ip
    }
  }
}

output "instance_was_a" {
  value = {
    (local.instance.was_a.name) = {
      id        = aws_instance.was_a.id
      public_ip = aws_instance.was_a.private_ip
    }
  }
}

output "instance_test_web" {
  value = {
    (local.instance.test_web.name) = {
      id        = aws_instance.test_web.id
      public_ip = aws_instance.test_web.public_ip
    } 
  }
}

*/