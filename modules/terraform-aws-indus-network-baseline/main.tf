locals {
  common_tags = {
    AppCode            = "core-net"
    Environment        = var.environment
    Tenant             = "internal"
    CostCenter         = var.cost_center
    OwnerEmail         = var.owner_email
    DataClassification = "internal"
    Region             = var.region
    ManagedBy          = "Terraform"
    Source             = "HCP-Terraform"
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_vpc" "default" {
  count   = var.use_existing_default_vpc ? 1 : 0
  default = true
}

data "aws_subnets" "default" {
  count = var.use_existing_default_vpc ? 1 : 0
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default[0].id]
  }
}

resource "aws_vpc" "this" {
  count                = var.use_existing_default_vpc ? 0 : 1
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = merge(local.common_tags, {
    Name = "indus-${var.environment}-${var.region}-vpc"
  })
}

resource "aws_subnet" "app_private_a" {
  count                   = var.use_existing_default_vpc ? 0 : 1
  vpc_id                  = aws_vpc.this[0].id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, 10)
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = false

  tags = merge(local.common_tags, {
    Name = "indus-${var.environment}-${var.region}-private-a"
    Tier = "private-app"
  })
}

resource "aws_subnet" "app_private_b" {
  count                   = var.use_existing_default_vpc ? 0 : 1
  vpc_id                  = aws_vpc.this[0].id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, 11)
  availability_zone       = data.aws_availability_zones.available.names[min(1, length(data.aws_availability_zones.available.names) - 1)]
  map_public_ip_on_launch = false

  tags = merge(local.common_tags, {
    Name = "indus-${var.environment}-${var.region}-private-b"
    Tier = "private-app"
  })
}
