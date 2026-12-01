data "aws_caller_identity" "current" {}

resource "aws_ssm_parameter" "oidc_attestation" {
  name        = "/industowers/demo/act3/oidc-identity"
  description = "Verifies AWS IAM OIDC assumed role identity used by HCP Terraform"
  type        = "String"
  value = jsonencode({
    caller_arn = data.aws_caller_identity.current.arn
    account_id = data.aws_caller_identity.current.account_id
    auth_mode  = "Dynamic-OIDC-Workload-Identity"
  })

  tags = {
    AppCode            = "oidc-attestation"
    Environment        = "prod"
    Tenant             = "internal"
    CostCenter         = "CC-SECOPS-01"
    OwnerEmail         = "secops@industowers-demo.example"
    DataClassification = "confidential"
    Region             = var.region
  }
}
