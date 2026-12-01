# Minimal 15-line equivalent resource for Act 0:
# Shows Provider -> Plan -> Apply -> Remote State & Locking in < 10 seconds.

resource "aws_ssm_parameter" "tower_site_config" {
  name        = "/industowers/demo/act0/site-${lower(var.tower_site_id)}"
  description = "Act 0 CLI-driven primer config for IndusTowers"
  type        = "String"
  value = jsonencode({
    site_id   = var.tower_site_id
    circle    = "North-Delhi-NCR"
    managedBy = "HCP-Terraform-CLI"
  })

  tags = {
    AppCode     = "act0-primer"
    Environment = "dev"
    Tenant      = "internal"
    CostCenter  = "CC-CORE-DEMO"
    OwnerEmail  = var.owner_email
    TowerSiteID = var.tower_site_id
    Region      = var.region
  }
}

output "ssm_parameter_arn" {
  value = aws_ssm_parameter.tower_site_config.arn
}
