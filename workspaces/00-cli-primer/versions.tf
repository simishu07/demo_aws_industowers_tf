# Act 0: CLI-Driven Primer Workspace
# Demonstrates local terraform init/plan/apply executing remotely in HCP Terraform.

terraform {
  required_version = ">= 1.10"

  cloud {
    organization = "simrssin-tf-org"

    workspaces {
      name = "indus-act0-cli-primer"
    }
  }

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
