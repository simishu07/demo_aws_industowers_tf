# Act 4: VCS-Driven Hybrid Agent Workspace (`indus-hybrid-agent-dc`)
# Runs inside the self-hosted `indus-dc-agents` pool (outbound HTTPS 443 only, zero inbound firewall ports).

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
