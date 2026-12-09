# 이 모듈이 동작하는 Terraform · provider 최소 버전
# 모듈은 >= 로 하한만 밝히고, 정확한 버전 범위는 루트(providers.tf)가 정한다
terraform {
  required_version = ">= 1.17.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
  }
}
