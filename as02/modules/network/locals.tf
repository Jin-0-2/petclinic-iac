locals {
  namespace = var.namespace

  vpc = {
    name                 = "main"
    cidr_block           = "10.0.0.0/16"
    enable_dns_support   = true
    enable_dns_hostnames = true
  }

  subnet_public = [
    {
      name                    = "public-a"
      availability_zone       = "ap-northeast-2a"
      cidr_block              = "10.0.1.0/24"
      map_public_ip_on_launch = true
    },
    {
      name                    = "public-b"
      availability_zone       = "ap-northeast-2b"
      cidr_block              = "10.0.2.0/24"
      map_public_ip_on_launch = true
    }
  ]

  subnet_private = [
    {
      name                    = "private-web-a"
      availability_zone       = "ap-northeast-2a"
      cidr_block              = "10.0.11.0/24"
      map_public_ip_on_launch = false 
    },
    {
      name                    = "private-web-b"
      availability_zone       = "ap-northeast-2b"
      cidr_block              = "10.0.12.0/24"
      map_public_ip_on_launch = false
    },
    {
      name                    = "private-was-a"
      availability_zone       = "ap-northeast-2a"
      cidr_block              = "10.0.21.0/24"
      map_public_ip_on_launch = false
    },
    {
      name                    = "private-was-b"
      availability_zone       = "ap-northeast-2b"
      cidr_block              = "10.0.22.0/24"
      map_public_ip_on_launch = false
    },
    {
      name                    = "private-db-a"
      availability_zone       = "ap-northeast-2a"
      cidr_block              = "10.0.31.0/24"
      map_public_ip_on_launch = false
    },
    {
      name                    = "private-db-b"
      availability_zone       = "ap-northeast-2b"
      cidr_block              = "10.0.32.0/24"
      map_public_ip_on_launch = false
    }
  ]

  natgw = {
    name = "main"
  }
}