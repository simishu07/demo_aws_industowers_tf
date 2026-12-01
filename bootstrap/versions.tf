terraform {
  required_version = ">= 1.10"

  required_providers {
    tfe = {
      source  = "hashicorp/tfe"
      version = ">= 0.60, < 1.0"
    }
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.80, < 7.0"
    }
  }
}

provider "tfe" {
  hostname = "app.terraform.io"
  # Reads TFE_TOKEN from environment or ~/.terraform.d/credentials.tfrc.json
}

provider "aws" {
  region = var.aws_region
}
