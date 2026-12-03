output "module" {
  value = {
    workload = module.workload
    platform = module.platform
    network  = module.network
  }
}