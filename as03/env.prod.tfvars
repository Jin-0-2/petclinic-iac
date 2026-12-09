env = "prod"

infra_db_instance_class = "db.t4g.small"

infra_asg_web_instance_type    = "t3.medium"
infra_asg_web_min_size         = 2
infra_asg_web_max_size         = 4
infra_asg_web_desired_capacity = 2

infra_asg_was_instance_type    = "t3.medium"
infra_asg_was_min_size         = 2
infra_asg_was_max_size         = 4
infra_asg_was_desired_capacity = 2

# prod는 테스트 계정을 만들지 않는다 (infra_was_seed_password 기본값 "")
infra_was_seed_password = "test1234"
