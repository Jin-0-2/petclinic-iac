locals {
  org       = "aws2"
  project   = "petclinic"
  namespace = "${local.project}"

  # vpc
  vpc = {
    name       = "main"
    cidr_block = var.vpc_cidr

    vpc_id = data.aws_vpc.default.id
  }

  # subnet
  subnet = {
    public_a = {
      name = "public_a"

      cidr_block = "10.0.1.0/24"
      availability_zone = "ap-northeast-2a"
      map_public_ip_on_launch = true
    }

    public_c = {
      name = "public_c"
      
      cidr_block = "10.0.2.0/24"
      availability_zone = "ap-northeast-2c"
      map_public_ip_on_launch = true
    }

    web_a = {
      name = "web_a"
      
      cidr_block = "10.0.11.0/24"
      availability_zone = "ap-northeast-2a"
    }

    web_c  = {
      name = "web_c"
      
      cidr_block = "10.0.12.0/24"
      availability_zone = "ap-northeast-2c"
    }

    was_a = {
      name = "was_a"
      
      cidr_block = "10.0.21.0/24"
      availability_zone = "ap-northeast-2a"
    }

    was_c = {
      name = "was_c"
      
      cidr_block = "10.0.22.0/24"
      availability_zone = "ap-northeast-2c"
    }

    db_a = {
      name = "db_a"
      
      cidr_block = "10.0.31.0/24"
      availability_zone = "ap-northeast-2a"
    }

    db_c = {
      name = "db_c"
      
      cidr_block = "10.0.32.0/24"
      availability_zone = "ap-northeast-2c"
    }
  }

  # igw
  igw = {
    name = "main"
  }

  # nat
  nat = {
    name              = "main"
    availability_mode = "regional"
  }

  # routing tables
  routing_tables = {
    public = {
      name = "public"
      cidr_block = "0.0.0.0/0"
    }

    priavate_a = {
      name = "priavate_a"
      cidr_block = "0.0.0.0/0"
    }

    priavate_c = {
      name = "priavate_c"
      cidr_block = "0.0.0.0/0"
    }

    db = {
      name = "db"
      cidr_block = ""
    }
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