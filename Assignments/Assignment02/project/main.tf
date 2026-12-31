terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }

    http = {
      source  = "hashicorp/http"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

resource "aws_vpc" "myapp_vpc" {
  cidr_block           = var.vpc_cidr_block
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(local.common_tags, {
    Name = "${var.env_prefix}-vpc"
  })
}

module "networking" {
  source                 = "./modules/networking"
  vpc_id                 = aws_vpc.myapp_vpc.id
  default_route_table_id = aws_vpc.myapp_vpc.default_route_table_id
  subnet_cidr_block      = var.subnet_cidr_block
  availability_zone      = var.availability_zone
  env_prefix             = var.env_prefix
}

module "security" {
  source     = "./modules/security"
  vpc_id     = aws_vpc.myapp_vpc.id
  my_ip      = local.my_ip
  env_prefix = var.env_prefix
}

module "nginx" {
  source            = "./modules/webserver"
  env_prefix        = var.env_prefix
  instance_name     = "nginx"
  instance_type     = var.instance_type
  ami_id            = var.ami_id
  availability_zone = var.availability_zone
  subnet_id         = module.networking.subnet_id
  security_group_id = module.security.nginx_security_group_id
  public_key        = var.public_key
  script_path       = "scripts/nginx-setup.sh"
  instance_suffix   = "0"
  common_tags       = local.common_tags
  backend_private_ips = [
    for name in ["web-1", "web-2", "web-3"] :
    module.backend_servers[name].private_ip
  ]
}

module "backend_servers" {
  source   = "./modules/webserver"
  for_each = { for server in local.backend_servers : server.name => server }

  env_prefix        = var.env_prefix
  instance_name     = each.value.name
  instance_type     = var.instance_type
  ami_id            = var.ami_id
  availability_zone = var.availability_zone
  subnet_id         = module.networking.subnet_id
  security_group_id = module.security.backend_security_group_id
  public_key        = var.public_key
  script_path       = each.value.script_path
  instance_suffix   = each.value.suffix
  common_tags       = local.common_tags
}
