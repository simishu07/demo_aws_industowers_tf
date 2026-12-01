# Acts 2, 5, 6, 7: VCS-Driven Production Workspace (`indus-noc-airtel-prod`)
# Connected to GitHub. Consumes the IndusTowers Golden VM module, optional shared network outputs,
# Continuous Validation check blocks, and policy-violation demo scenarios (R7).

terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.80, < 7.0"
    }
    tfe = {
      source  = "hashicorp/tfe"
      version = ">= 0.60, < 1.0"
    }
  }
}

provider "aws" {
  region = var.region
}

provider "tfe" {}
