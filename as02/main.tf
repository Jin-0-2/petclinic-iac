module "workload" {
  source    = "./modules/workload"
  namespace = local.namespace

  vpc_id = module.network.vpc.id

  asg_vpc_zone_identifier = [module.network.subnets["private-web-a"].id, module.network.subnets["private-web-b"].id]
  asg_target_group_arns   = [module.platform.lb.target_group_arn]
  asg_deploy_version      = local.infra.asg.deploy_version

  lt_user_data_db_host     = module.platform.db.address
  lt_user_data_db_port     = module.platform.db.port
  lt_user_data_db_name     = module.platform.db.db_name
  lt_user_data_db_username = module.platform.db.username
  lt_user_data_db_password = local.infra.db.password

  lt_allow_access_security_group_ids = [module.platform.lb.security_group_id]

  # iamrole_policy_arns = [module.platform.s3bucket.policy_arn]
}

module "platform" {
  source = "./modules/platform"

  namespace = local.namespace

  vpc_id = module.network.vpc.id

  lb_subnets = [module.network.subnets["public-a"].id, module.network.subnets["public-b"].id]

  db_subnet_ids = [module.network.subnets["private-db-a"].id, module.network.subnets["private-db-b"].id]
  db_allow_access_cidr_blocks = [module.network.subnets["private-db-a"].cidr_block, module.network.subnets["private-db-b"].cidr_block]
  db_password = var.infra_db_password
}

module "network" {
  source = "./modules/network"

  namespace = local.namespace
}
