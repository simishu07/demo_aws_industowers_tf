# terraform-aws-indus-network-baseline

Shared AWS network baseline module for IndusTowers Platform CoE.
Provides a compliant private VPC and subnets (or resolves the account default VPC when `use_existing_default_vpc = true`) and exports `vpc_id`, `subnet_id`, and `vpc_cidr` for downstream workspaces via HCP Terraform Project-Scoped Remote State Sharing (`tfe_outputs`).
