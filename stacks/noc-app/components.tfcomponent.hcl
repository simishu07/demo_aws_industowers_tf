component "noc_vm" {
  source = "../../modules/terraform-aws-indus-vm"

  inputs = {
    app_code            = "airtel-noc"
    environment         = var.environment
    size                = "S"
    region              = var.region
    tenant              = "airtel"
    cost_center         = "CC-AIRTEL-NOC-STACK"
    owner_email         = "noc-ops@industowers-demo.example"
    data_classification = "confidential"
    tower_site_id       = var.tower_site_id
  }

  providers = {
    aws = provider.aws.this
  }
}
