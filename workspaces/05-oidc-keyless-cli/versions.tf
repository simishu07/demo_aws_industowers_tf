# Act 3: CLI-Driven Keyless OIDC Workspace (`indus-aws-oidc-keyless`)
# Demonstrates Workload Identity Federation (TFC_AWS_PROVIDER_AUTH = true)
# with separate Plan (ReadOnly) and Apply (Scoped) IAM roles.

terraform {
  required_version = ">= 1.10"

  cloud {
    organization = "simrssin-tf-org"

    workspaces {
      name = "indus-aws-oidc-keyless"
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
