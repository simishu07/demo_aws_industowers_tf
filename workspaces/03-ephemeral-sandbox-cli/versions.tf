# Act 6: CLI-Driven Ephemeral Workspace (`indus-vi-energy-dev-ephemeral`)
# Configured with auto_destroy_activity_duration = "72h" and allow_destroy_plan = true.
# Self-contained for direct CLI-driven uploads (no relative ../../modules path).

terraform {
  required_version = ">= 1.10"

  cloud {
    organization = "simrssin-tf-org"

    workspaces {
      name = "indus-vi-energy-dev-ephemeral"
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
