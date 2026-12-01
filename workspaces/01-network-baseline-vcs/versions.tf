# Act 7: VCS-Driven Shared Network Baseline Workspace
# Connected to GitHub (`indus-network-baseline`). Shares vpc_id and subnet_id via Project-Scoped Remote State Sharing.

terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.80, < 7.0"
    }
  }
}

provider "aws" {
  region = var.region
}
