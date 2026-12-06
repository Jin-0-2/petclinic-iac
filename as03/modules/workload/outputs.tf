output "iam_instance_profile" {
  value = aws_iam_instance_profile.this.name
}

output "asg" {
  value = {
    (local.asg.web.name) = {
      id             = aws_autoscaling_group.this.id
      arn            = aws_autoscaling_group.this.arn
      deploy_version = local.asg.web.deploy_version
    }
    (local.asg.was.name) = {
      id             = aws_autoscaling_group.was.id
      arn            = aws_autoscaling_group.was.arn
      deploy_version = local.asg.was.deploy_version
    }
  }
}

output "security_group_id" {
  value = {
    (local.sg.web.name) = aws_security_group.instance_app.id
    (local.sg.was.name) = aws_security_group.instance_was.id
  }
}

output "lt" {
  value = {
    (local.lt.web.name) = {
      id  = aws_launch_template.this.id
      arn = aws_launch_template.this.arn
    }
    (local.lt.was.name) = {
      id  = aws_launch_template.was.id
      arn = aws_launch_template.was.arn
    }
  }
}