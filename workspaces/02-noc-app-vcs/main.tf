# Act 7: Project-Scoped Remote State Sharing via tfe_outputs (securely reads outputs only)
data "tfe_outputs" "network" {
  count        = var.use_shared_network_outputs ? 1 : 0
  organization = "simrssin-tf-org"
  workspace    = "indus-network-baseline"
}

module "airtel_noc_vm" {
  # VCS-driven workspace clones the full repo so relative module path works out of the box.
  # Act 2 Private Registry swap-in: replace source below with:
  #   source  = "app.terraform.io/simrssin-tf-org/indus-vm/aws"
  #   version = "~> 1.0"
  source = "../../modules/terraform-aws-indus-vm"

  app_code            = var.app_code
  environment         = var.environment
  size                = var.size
  region              = var.region
  tenant              = var.tenant
  cost_center         = var.cost_center
  owner_email         = var.owner_email
  data_classification = var.data_classification
  tower_site_id       = var.tower_site_id
  allow_public_ip     = var.allow_public_ip
  extra_ssh_cidrs     = var.extra_ssh_cidrs

  vpc_id    = var.use_shared_network_outputs ? data.tfe_outputs.network[0].values.vpc_id : null
  subnet_id = var.use_shared_network_outputs ? data.tfe_outputs.network[0].values.subnet_id : null
}

# Continuous Validation (Act 7): continuously asserts workload compliance tags remain intact
check "mandatory_noc_tags_intact" {
  assert {
    condition     = try(module.airtel_noc_vm.applied_tags["CostCenter"], "") != "" && try(module.airtel_noc_vm.applied_tags["Tenant"], "") == "airtel"
    error_message = "Continuous Validation: Mandatory Airtel NOC FinOps tags drifted or are missing."
  }
}
