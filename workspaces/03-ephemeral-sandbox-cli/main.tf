# Note: Once `terraform-aws-indus-vm` is published to your Private Registry (Act 2),
# you can replace the resources below with:
# module "vi_energy_dev" {
#   source              = "app.terraform.io/simrssin-tf-org/indus-vm/aws"
#   version             = "~> 1.0"
#   app_code            = var.app_code
#   environment         = var.environment
#   size                = var.size
#   region              = var.region
#   tenant              = var.tenant
#   cost_center         = var.cost_center
#   owner_email         = var.owner_email
#   data_classification = var.data_classification
#   tower_site_id       = var.tower_site_id
# }

locals {
  sizes = {
    S = "t3.medium"
    M = "m6i.xlarge"
    L = "m6i.2xlarge"
  }
  name = "indus-${var.tenant}-${var.app_code}-${var.environment}"
  common_tags = {
    AppCode            = var.app_code
    Environment        = var.environment
    Tenant             = var.tenant
    CostCenter         = var.cost_center
    OwnerEmail         = var.owner_email
    DataClassification = var.data_classification
    TowerSiteID        = var.tower_site_id
    Region             = var.region
    EphemeralTTL       = "72h"
    ManagedBy          = "Terraform"
  }
}

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_security_group" "ephemeral" {
  name_prefix = "${local.name}-sg-"
  description = "Ephemeral Vi Energy Analytics dev security group (auto-destroy 72h)"
  vpc_id      = data.aws_vpc.default.id
  tags        = merge(local.common_tags, { Name = "${local.name}-sg" })
}

resource "aws_instance" "ephemeral" {
  ami                         = data.aws_ssm_parameter.al2023.value
  instance_type               = local.sizes[var.size]
  subnet_id                   = data.aws_subnets.default.ids[0]
  vpc_security_group_ids      = [aws_security_group.ephemeral.id]
  associate_public_ip_address = false

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  root_block_device {
    encrypted   = true
    volume_type = "gp3"
    volume_size = 20
  }

  tags = merge(local.common_tags, { Name = local.name })
}
