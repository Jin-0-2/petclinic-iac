# 공통 값: 환경과 관계없이 같은 값 (모든 plan/apply에 자동으로 읽힘)

# 배포 버전: 같은 릴리스를 dev → prod 순서로 올린다
# 환경마다 다르게 가져가야 하면 env.*.tfvars에서 덮어쓴다 (-var-file이 terraform.tfvars보다 우선)
infra_asg_web_deploy_version = "1.0.0"
infra_asg_was_deploy_version = "1.0.0"
