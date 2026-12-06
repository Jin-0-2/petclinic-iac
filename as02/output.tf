output "module" {
  value = {
    workload = module.workload
    platform = module.platform
    network  = module.network
  }
}

output "lb_url" {
  description = "ALB 접속 주소 (/ → WEB, /api/* → WAS)"
  value       = "http://${module.platform.lb.dns_name}"
}
