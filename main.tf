provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = {
      Name = "tf-dns-sandbox"
    }
  }
}

locals {
  all_vpcs_map = merge(module.vpc_workload, { (module.vpc_dns.vpc.cidr_block) = module.vpc_dns })
}

data "aws_ssm_parameter" "amazon_linux_2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_key_pair" "default" {
  public_key = var.public_key
}

module "vpc_dns" {
  source = "./modules/vpc/workload"

  cidr_block = "10.1.0.0/16"

  admin_ip_cidr = var.admin_ip_cidr
  public_key    = var.public_key
}

module "vpc_workload" {
  source = "./modules/vpc/workload"

  for_each = toset([
    "10.2.0.0/16",
  ])
  cidr_block = each.value

  admin_ip_cidr = var.admin_ip_cidr
  public_key    = var.public_key
}