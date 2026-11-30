locals {
  org       = "aws2"
  project   = "petclinic"
  namespace = "${local.project}"

  vpc = {
    name       = "main"
    cidr_block = var.vpc_cidr

    vpc_id = data.aws_vpc.default.id
  }
  
  # IAM에 사용할 값
  iamrole = {
    name = "instance"

    # 신뢰 정책 (trust policy)
    assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

    # 권한 정책 (permission policy)
    policy_arn = data.aws_iam_policy.ssm_instance_core.arn
  }

  # 인스턴스에 사용할 값
  instance = {
    name = "app"

    ami                         = data.aws_ami.amazon_linux.id
    instance_type               = var.instance_type
    associate_public_ip_address = true

    subnet_id = data.aws_subnets.default.ids[0]

    allow_access = {
      port        = var.service_port
      cidr_blocks = var.cidr_blocks
    }
  }
}