output "module" {
  value = {
    workload = module.workload
    platform = module.platform
    network  = module.network
  }
}

output "global_tags" {
  value = local.default_tags
}

output "lb_url" {
  value = "${local.environment} ALB 접속 경로: http://${module.platform.lb.dns_name}:80"
}