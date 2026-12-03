locals {
  namespace = var.namespace

  vpc_id = var.vpc_id

  lb = {
    name = "main"

    internal                   = false
    load_balancer_type         = "application"
    enable_deletion_protection = ""

    subnets                    = var.lb_subnets

    listener = {
      port        = 80
      protocol    = "HTTP"
      cidr_blocks = ["0.0.0.0/0"]
    }

    target_group = {
      port = 80
      protocol = "HTTP"
      target_type = "instance"

      health_check ={
        enabled = true
        port = 80
        protocol = "HTTP"
        path = "/"
        healthy_threshold = 2
        unhealthy_threshold = 5
        timeout = 5
        interval = 30
      }
    }
  }

  db = {
    name = "app"

    engine            = "mysql"
    engine_version    = "8.4"
    instance_class    = "db.t4g.micro"
    allocated_storage = 20
    storage_type      = "gp3"

    db_name  = "petclinic"
    username = "petclinic"
    password = var.db_password
    port     = 3306

    subnet_ids          = var.db_subnet_ids
    publicly_accessible = false

    allow_access = {
      cidr_blocks = var.db_allow_access_cidr_blocks
    }
  }
}