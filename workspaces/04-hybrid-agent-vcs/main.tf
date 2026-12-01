resource "aws_ssm_parameter" "hybrid_agent_handshake" {
  name        = "/industowers/demo/act4/hybrid-agent-status"
  description = "Applied exclusively by self-hosted HCP Terraform Agent in indus-dc-agents pool"
  type        = "String"
  value = jsonencode({
    dc_location      = var.dc_location
    execution_mode   = "agent"
    inbound_ports    = 0
    outbound_https   = 443
    target_platforms = ["OCI", "VMware-vSphere", "RedHat-OpenShift"]
  })

  tags = {
    AppCode            = "hybrid-agent"
    Environment        = "prod"
    Tenant             = "internal"
    CostCenter         = "CC-DC-HYBRID-01"
    OwnerEmail         = "dc-ops@industowers-demo.example"
    DataClassification = "internal"
    Region             = var.region
  }
}
