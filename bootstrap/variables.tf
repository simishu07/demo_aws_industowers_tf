variable "organization" {
  type        = string
  description = "HCP Terraform Premium organization name."
  default     = "simrssin-tf-org"
}

variable "aws_region" {
  type        = string
  description = "Primary AWS India region for the demo."
  default     = "ap-south-1"
}

variable "vcs_identifier" {
  type        = string
  description = "GitHub repository identifier (e.g. simishu07/demo_aws_industowers_tf). Set null until pushed to GitHub."
  default     = null
}

variable "vcs_branch" {
  type        = string
  description = "Default GitHub branch for VCS-driven workspaces."
  default     = "main"
}

variable "oauth_token_id" {
  type        = string
  description = "HCP Terraform OAuth token ID for GitHub (pre-populated for simrssin-tf-org)."
  default     = "ot-GTEv7cAhxvtQeKBv"
}

variable "enable_oidc_roles" {
  type        = bool
  description = "Create AWS IAM OIDC roles for Act 3 (keyless auth) and Act 8 (Terraform Stacks)."
  default     = true
}

variable "create_teams_and_rbac" {
  type        = bool
  description = "Create IndusTowers RBAC teams and project access mappings (Act 1)."
  default     = true
}
