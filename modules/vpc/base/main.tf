locals {
  public_subnet_cidrs  = [for s in range(0, 3) : cidrsubnet(aws_vpc.default.cidr_block, 8, s)]
  private_subnet_cidrs = [for s in range(128, 131) : cidrsubnet(aws_vpc.default.cidr_block, 8, s)]
  tgw_subnet_cidrs     = [for s in range(132, 135) : cidrsubnet(aws_vpc.default.cidr_block, 8, s)]
}

data "aws_availability_zones" "default" {}

data "aws_ssm_parameter" "amazon_linux_2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_key_pair" "default" {
  public_key = var.public_key
}

resource "aws_vpc" "default" {
  cidr_block = var.cidr_block

  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = var.cidr_block
  }
}

resource "aws_flow_log" "default" {
  vpc_id       = aws_vpc.default.id
  traffic_type = "ALL"

  log_destination = aws_cloudwatch_log_group.vpc_flow_log.arn
  iam_role_arn    = aws_iam_role.vpc_flow_log.arn
}

resource "aws_internet_gateway" "default" {
  vpc_id = aws_vpc.default.id
}
