locals {
  org       = "Jin-0-2"
  project   = "petclinic"
  namespace = local.project


  infra = {
    db = {
      password = var.infra_db_password
    }
    asg = {
      deploy_version = "1.1.0"
    }
  }

  }