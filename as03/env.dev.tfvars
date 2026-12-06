env = "dev"

infra_db_instance_class = "db.t4g.micro"

infra_asg_web_instance_type    = "t3.small"
infra_asg_web_min_size         = 1
infra_asg_web_max_size         = 2
infra_asg_web_desired_capacity = 1

infra_asg_was_instance_type    = "t3.small"
infra_asg_was_min_size         = 1
infra_asg_was_max_size         = 2
infra_asg_was_desired_capacity = 1

# dev만 테스트 계정 생성
infra_was_seed_password = "test1234"
