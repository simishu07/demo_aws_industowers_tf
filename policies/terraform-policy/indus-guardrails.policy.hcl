# IndusTowers Enterprise Guardrails — HCL-native Terraform Policy (tfpolicy)
# Requires Terraform >= 1.17 in HCP Terraform workspaces.
# Implements Demo Plan Policies P1, P2, P3, and P5.

policy {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.80"
    }
  }
}

# P1: India Data Residency (Hard-Mandatory)
resource_policy "aws_instance" "p1_india_regions_only" {
  enforcement_level = "mandatory"

  enforce {
    condition     = contains(["ap-south-1", "ap-south-2"], try(attrs.tags["Region"], ""))
    error_message = "[P1 india-regions-only] IndusTowers workloads must deploy to approved India regions (ap-south-1 or ap-south-2)."
  }
}

# P2: Mandatory Telco FinOps & Ownership Tags (Hard-Mandatory)
resource_policy "aws_instance" "p2_mandatory_telco_tags" {
  enforcement_level = "mandatory"

  enforce {
    condition = (
      try(attrs.tags["AppCode"], "") != "" &&
      try(attrs.tags["Environment"], "") != "" &&
      try(attrs.tags["Tenant"], "") != "" &&
      try(attrs.tags["CostCenter"], "") != "" &&
      try(attrs.tags["OwnerEmail"], "") != "" &&
      try(attrs.tags["DataClassification"], "") != ""
    )
    error_message = "[P2 mandatory-tags] Missing required tags. Every instance must define AppCode, Environment, Tenant, CostCenter, OwnerEmail, and DataClassification."
  }
}

# P3: Size L (m6i.2xlarge) allowed only in prod (Soft-Mandatory / Overridable by SecOps/FinOps)
resource_policy "aws_instance" "p3_size_by_environment" {
  enforcement_level = "mandatory_overridable"

  enforce {
    condition     = !(attrs.instance_type == "m6i.2xlarge" && try(attrs.tags["Environment"], "") != "prod")
    error_message = "[P3 size-by-environment] Large instance (m6i.2xlarge) is restricted to prod. Override requires Central Platform/FinOps approval."
  }
}

# P5: Encryption at Rest & Restricted CMK Advisory
resource_policy "aws_instance" "p5_encryption_at_rest" {
  enforcement_level = "advisory"

  enforce {
    condition = (
      try(attrs.root_block_device[0].encrypted, false) == true &&
      (try(attrs.tags["DataClassification"], "") != "restricted" || try(attrs.root_block_device[0].kms_key_id, "") != "")
    )
    error_message = "[P5 encryption-at-rest] Root volume must be encrypted, and 'restricted' workloads should specify a Customer-Managed KMS Key (kms_key_id)."
  }
}
