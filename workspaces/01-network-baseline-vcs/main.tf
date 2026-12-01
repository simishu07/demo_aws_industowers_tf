module "network_baseline" {
  source = "../../modules/terraform-aws-indus-network-baseline"

  region                   = var.region
  vpc_cidr                 = var.vpc_cidr
  environment              = "shared"
  cost_center              = "CC-CORE-NET-01"
  owner_email              = "network-coe@industowers-demo.example"
  use_existing_default_vpc = var.use_existing_default_vpc
}
