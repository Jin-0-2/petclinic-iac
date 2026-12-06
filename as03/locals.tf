locals {
  org         = "Jin-0-2"
  project     = "petclinic"
  environment = var.env
  namespace   = "${local.project}-${local.environment}"


  # env factor: 환경마다 달라지는 값. tfvars → variable → 여기서 모아 모듈에 주입한다
  infra = {
    db = {
      password       = var.infra_db_password
      instance_class = var.infra_db_instance_class
    }
    asg_web = {
      deploy_version   = var.infra_asg_web_deploy_version
      instance_type    = var.infra_asg_web_instance_type
      min_size         = var.infra_asg_web_min_size
      max_size         = var.infra_asg_web_max_size
      desired_capacity = var.infra_asg_web_desired_capacity
    }
    asg_was = {
      deploy_version   = var.infra_asg_was_deploy_version
      instance_type    = var.infra_asg_was_instance_type
      min_size         = var.infra_asg_was_min_size
      max_size         = var.infra_asg_was_max_size
      desired_capacity = var.infra_asg_was_desired_capacity
    }
  }
  default_tags = {
    Organization = local.org
    Project      = local.project
    Environment  = local.environment
    ManagedBy    = "Terraform"
  }
}
