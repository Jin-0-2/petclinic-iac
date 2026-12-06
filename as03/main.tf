module "workload" {
  source    = "./modules/workload"
  namespace = local.namespace

  vpc_id = module.network.vpc.id

  asg_vpc_zone_identifier     = [module.network.subnets["private-web-a"].id, module.network.subnets["private-web-b"].id]
  asg_vpc_zone_identifier_was = [module.network.subnets["private-was-a"].id, module.network.subnets["private-was-b"].id]

  asg_target_group_arns = [module.platform.lb.target_group_web_arn, module.platform.lb.target_group_was_arn]

  asg_deploy_version     = local.infra.asg_web.deploy_version
  asg_deploy_version_was = local.infra.asg_was.deploy_version

  # env factor
  asg_min_size         = local.infra.asg_web.min_size
  asg_max_size         = local.infra.asg_web.max_size
  asg_desired_capacity = local.infra.asg_web.desired_capacity
  lt_instance_type     = local.infra.asg_web.instance_type

  asg_min_size_was         = local.infra.asg_was.min_size
  asg_max_size_was         = local.infra.asg_was.max_size
  asg_desired_capacity_was = local.infra.asg_was.desired_capacity
  lt_instance_type_was     = local.infra.asg_was.instance_type

  lt_user_data_db_host     = module.platform.db.address
  lt_user_data_db_port     = module.platform.db.port
  lt_user_data_db_name     = module.platform.db.db_name
  lt_user_data_db_username = module.platform.db.username
  lt_user_data_db_password = local.infra.db.password

  lt_user_data_seed_password = var.infra_was_seed_password

  lt_allow_access_security_group_ids = [module.platform.lb.security_group_id]

  # iamrole_policy_arns = [module.platform.s3bucket.policy_arn]
}

module "platform" {
  source = "./modules/platform"

  namespace = local.namespace

  vpc_id = module.network.vpc.id

  lb_subnets = [module.network.subnets["public-a"].id, module.network.subnets["public-b"].id]

  db_subnet_ids = [module.network.subnets["private-db-a"].id, module.network.subnets["private-db-b"].id]
  # DB에 접속하는 쪽은 WAS다. 서브넷 대역 대신 WAS 보안 그룹을 허용한다
  db_allow_access_security_group_ids = [module.workload.security_group_id["was"]]
  db_password                        = local.infra.db.password
  db_instance_class                  = local.infra.db.instance_class
}

module "network" {
  source = "./modules/network"

  namespace = local.namespace
}
