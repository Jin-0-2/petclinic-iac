locals {
  namespace = var.namespace

  vpc_id = var.vpc_id

  lb = {
    name = "main"

    internal                   = false
    load_balancer_type         = "application"
  }
}