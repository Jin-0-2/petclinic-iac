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