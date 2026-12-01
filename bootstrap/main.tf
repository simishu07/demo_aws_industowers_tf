# ==============================================================================
# Act 1: Projects, Teams & RBAC (Governance as Code)
# ==============================================================================

resource "tfe_project" "platform_core" {
  organization = var.organization
  name         = "indus-platform-core"
  description  = "Central Platform CoE: shared networking, OIDC attestation, hybrid DC agents."
}

resource "tfe_project" "noc_apps" {
  organization = var.organization
  name         = "indus-noc-apps"
  description  = "Airtel & customer-facing NOC workloads (VCS-driven + Stacks)."
}

resource "tfe_project" "energy_analytics" {
  organization = var.organization
  name         = "indus-energy-analytics"
  description  = "Vodafone Idea & site-energy analytics workloads (ephemeral dev)."
}

resource "tfe_project" "sandbox_selfservice" {
  organization = var.organization
  name         = "indus-sandbox-selfservice"
  description  = "Act 0 CLI primer and developer self-service sandboxes."
}

resource "tfe_team" "platform_admins" {
  count        = var.create_teams_and_rbac ? 1 : 0
  name         = "indus-platform-admins"
  organization = var.organization

  organization_access {
    manage_policies         = true
    manage_policy_overrides = true
    manage_workspaces       = true
    manage_vcs_settings     = true
    manage_providers        = true
    manage_modules          = true
    manage_run_tasks        = true
    manage_projects         = true
    manage_membership       = false
    read_workspaces         = true
    read_projects           = true
    manage_agent_pools      = true
  }
}

resource "tfe_team" "noc_app_team" {
  count        = var.create_teams_and_rbac ? 1 : 0
  name         = "indus-noc-app-team"
  organization = var.organization
}

resource "tfe_team" "secops_approvers" {
  count        = var.create_teams_and_rbac ? 1 : 0
  name         = "indus-secops-approvers"
  organization = var.organization

  organization_access {
    manage_policy_overrides = true
    read_workspaces         = true
    read_projects           = true
  }
}

resource "tfe_team_project_access" "noc_team_on_noc_apps" {
  count      = var.create_teams_and_rbac ? 1 : 0
  team_id    = tfe_team.noc_app_team[0].id
  project_id = tfe_project.noc_apps.id
  access     = "write"
}

resource "tfe_team_project_access" "noc_team_on_sandbox" {
  count      = var.create_teams_and_rbac ? 1 : 0
  team_id    = tfe_team.noc_app_team[0].id
  project_id = tfe_project.sandbox_selfservice.id
  access     = "maintain"
}

resource "tfe_team_project_access" "secops_on_noc_apps" {
  count      = var.create_teams_and_rbac ? 1 : 0
  team_id    = tfe_team.secops_approvers[0].id
  project_id = tfe_project.noc_apps.id
  access     = "custom"

  workspace_access {
    runs             = "read"
    variables        = "read"
    state_versions   = "read-outputs"
    sentinel_mocks   = "read"
    policy_overrides = true
  }
}

resource "tfe_team_project_access" "secops_on_energy" {
  count      = var.create_teams_and_rbac ? 1 : 0
  team_id    = tfe_team.secops_approvers[0].id
  project_id = tfe_project.energy_analytics.id
  access     = "custom"

  workspace_access {
    runs             = "read"
    variables        = "read"
    state_versions   = "read-outputs"
    sentinel_mocks   = "read"
    policy_overrides = true
  }
}

# ==============================================================================
# Project-Scoped Variable Set (Standard Telco Defaults)
# Note: AWS credentials are already supplied by your existing HCP-TF Variable Set.
# ==============================================================================

resource "tfe_variable_set" "telco_defaults" {
  name         = "indus-telco-defaults"
  description  = "Standard IndusTowers region and governance defaults inherited across projects."
  organization = var.organization
  global       = false
}

resource "tfe_project_variable_set" "defaults_platform" {
  variable_set_id = tfe_variable_set.telco_defaults.id
  project_id      = tfe_project.platform_core.id
}

resource "tfe_project_variable_set" "defaults_noc" {
  variable_set_id = tfe_variable_set.telco_defaults.id
  project_id      = tfe_project.noc_apps.id
}

resource "tfe_project_variable_set" "defaults_energy" {
  variable_set_id = tfe_variable_set.telco_defaults.id
  project_id      = tfe_project.energy_analytics.id
}

resource "tfe_project_variable_set" "defaults_sandbox" {
  variable_set_id = tfe_variable_set.telco_defaults.id
  project_id      = tfe_project.sandbox_selfservice.id
}

resource "tfe_variable" "default_aws_region_env" {
  variable_set_id = tfe_variable_set.telco_defaults.id
  key             = "AWS_REGION"
  value           = var.aws_region
  category        = "env"
  description     = "Default AWS India region for CLI/SDK calls."
}

resource "tfe_variable" "default_tf_region" {
  variable_set_id = tfe_variable_set.telco_defaults.id
  key             = "region"
  value           = var.aws_region
  category        = "terraform"
  description     = "Standard India region input variable."
}

# ==============================================================================
# Act 4: Self-Hosted Agent Pool (`indus-dc-agents`)
# ==============================================================================

resource "tfe_agent_pool" "dc_agents" {
  name                = "indus-dc-agents"
  organization        = var.organization
  organization_scoped = false
}

resource "tfe_agent_pool_allowed_projects" "dc_agents_platform" {
  agent_pool_id       = tfe_agent_pool.dc_agents.id
  allowed_project_ids = [tfe_project.platform_core.id]
}

resource "tfe_agent_token" "dc_agent_token" {
  agent_pool_id = tfe_agent_pool.dc_agents.id
  description   = "Token for local/DC hashicorp/tfc-agent container (Act 4)."
}

# ==============================================================================
# Workspaces: CLI-Driven & VCS-Driven Matrix
# ==============================================================================

# 1. Act 0: CLI-Driven Primer
resource "tfe_workspace" "act0_cli_primer" {
  name               = "indus-act0-cli-primer"
  organization       = var.organization
  project_id         = tfe_project.sandbox_selfservice.id
  description        = "Act 0: CLI-driven 15-line Terraform primer workspace."
  terraform_version  = "~> 1.17.0"
  auto_apply         = false
  allow_destroy_plan = true
  tag_names          = ["act0", "cli-driven", "aws", "dev"]
}

# 2. Act 7: VCS-Driven Shared Network Baseline
resource "tfe_workspace" "network_baseline_vcs" {
  name                = "indus-network-baseline"
  organization        = var.organization
  project_id          = tfe_project.platform_core.id
  description         = "Act 7: VCS-driven shared network VPC baseline (exports vpc_id/subnet_id)."
  terraform_version   = "~> 1.17.0"
  working_directory   = "workspaces/01-network-baseline-vcs"
  auto_apply          = false
  allow_destroy_plan  = true
  assessments_enabled = true
  tag_names           = ["act7", "vcs-driven", "network", "shared"]

  trigger_prefixes = var.vcs_identifier == null ? [] : [
    "modules/terraform-aws-indus-network-baseline",
    "workspaces/01-network-baseline-vcs",
  ]

  dynamic "vcs_repo" {
    for_each = var.vcs_identifier == null ? [] : [1]
    content {
      identifier                 = var.vcs_identifier
      branch                     = var.vcs_branch
      oauth_token_id             = var.github_app_installation_id == null ? var.oauth_token_id : null
      github_app_installation_id = var.github_app_installation_id
    }
  }
}

# 3. Acts 2, 5, 6, 7: VCS-Driven Production Airtel NOC App
resource "tfe_workspace" "noc_app_vcs" {
  name                = "indus-noc-airtel-prod"
  organization        = var.organization
  project_id          = tfe_project.noc_apps.id
  description         = "Acts 2/5/6/7: VCS-driven Airtel NOC Prod workspace with guardrails & health checks."
  terraform_version   = "~> 1.17.0"
  working_directory   = "workspaces/02-noc-app-vcs"
  auto_apply          = false
  allow_destroy_plan  = true
  assessments_enabled = true
  tag_names           = ["act2", "act5", "act7", "vcs-driven", "airtel", "prod"]

  trigger_prefixes = var.vcs_identifier == null ? [] : [
    "modules/terraform-aws-indus-vm",
    "workspaces/02-noc-app-vcs",
  ]

  dynamic "vcs_repo" {
    for_each = var.vcs_identifier == null ? [] : [1]
    content {
      identifier                 = var.vcs_identifier
      branch                     = var.vcs_branch
      oauth_token_id             = var.github_app_installation_id == null ? var.oauth_token_id : null
      github_app_installation_id = var.github_app_installation_id
    }
  }
}

# Project-Scoped Remote State Sharing + Run Trigger (Act 7)
resource "tfe_workspace_settings" "network_state_sharing" {
  workspace_id              = tfe_workspace.network_baseline_vcs.id
  global_remote_state       = false
  remote_state_consumer_ids = [tfe_workspace.noc_app_vcs.id]
}

resource "tfe_run_trigger" "network_to_noc" {
  workspace_id  = tfe_workspace.noc_app_vcs.id
  sourceable_id = tfe_workspace.network_baseline_vcs.id
}

# 4. Act 6: CLI-Driven Ephemeral Sandbox (72h Auto-Destroy)
resource "tfe_workspace" "ephemeral_sandbox_cli" {
  name                           = "indus-vi-energy-dev-ephemeral"
  organization                   = var.organization
  project_id                     = tfe_project.energy_analytics.id
  description                    = "Act 6: CLI-driven ephemeral dev workspace with 72h inactivity auto-destroy."
  terraform_version              = "~> 1.17.0"
  auto_apply                     = false
  allow_destroy_plan             = true
  assessments_enabled            = true
  auto_destroy_activity_duration = "72h"
  tag_names                      = ["act6", "cli-driven", "ephemeral", "vi", "dev"]
}

# 5. Act 4: VCS-Driven Hybrid Agent Workspace
resource "tfe_workspace" "hybrid_agent_vcs" {
  name               = "indus-hybrid-agent-dc"
  organization       = var.organization
  project_id         = tfe_project.platform_core.id
  description        = "Act 4: VCS-driven workspace executed by self-hosted tfc-agent pool."
  terraform_version  = "~> 1.17.0"
  working_directory  = "workspaces/04-hybrid-agent-vcs"
  auto_apply         = false
  allow_destroy_plan = true
  tag_names          = ["act4", "vcs-driven", "agent", "hybrid"]

  trigger_prefixes = var.vcs_identifier == null ? [] : [
    "workspaces/04-hybrid-agent-vcs",
  ]

  dynamic "vcs_repo" {
    for_each = var.vcs_identifier == null ? [] : [1]
    content {
      identifier                 = var.vcs_identifier
      branch                     = var.vcs_branch
      oauth_token_id             = var.github_app_installation_id == null ? var.oauth_token_id : null
      github_app_installation_id = var.github_app_installation_id
    }
  }
}

resource "tfe_workspace_settings" "hybrid_agent_exec" {
  workspace_id   = tfe_workspace.hybrid_agent_vcs.id
  execution_mode = "agent"
  agent_pool_id  = tfe_agent_pool.dc_agents.id
}

# 6. Act 3: CLI-Driven Keyless OIDC Workspace
resource "tfe_workspace" "oidc_keyless_cli" {
  name               = "indus-aws-oidc-keyless"
  organization       = var.organization
  project_id         = tfe_project.platform_core.id
  description        = "Act 3: CLI-driven workspace showcasing OIDC Dynamic Provider Credentials."
  terraform_version  = "~> 1.17.0"
  auto_apply         = false
  allow_destroy_plan = true
  tag_names          = ["act3", "cli-driven", "oidc", "secops"]
}

# ==============================================================================
# Act 5: Policy Sets (Terraform Policy HCL + Sentinel)
# Scoped to `indus-noc-apps` and `indus-energy-analytics` projects.
# ==============================================================================

data "tfe_slug" "tfpolicy_dir" {
  source_path = "${path.module}/../policies/terraform-policy"
}

resource "tfe_policy_set" "tfpolicy_guardrails" {
  name         = "indus-tfpolicy-guardrails"
  description  = "IndusTowers HCL-native Terraform Policies (P1 India Residency, P2 Tags, P3 Size, P5 Encryption)."
  organization = var.organization
  kind         = "tfpolicy"
  slug         = data.tfe_slug.tfpolicy_dir
}

resource "tfe_project_policy_set" "tfpolicy_noc" {
  policy_set_id = tfe_policy_set.tfpolicy_guardrails.id
  project_id    = tfe_project.noc_apps.id
}

resource "tfe_project_policy_set" "tfpolicy_energy" {
  policy_set_id = tfe_policy_set.tfpolicy_guardrails.id
  project_id    = tfe_project.energy_analytics.id
}

data "tfe_slug" "sentinel_dir" {
  source_path = "${path.module}/../policies/sentinel"
}

resource "tfe_policy_set" "sentinel_guardrails" {
  name         = "indus-sentinel-guardrails"
  description  = "IndusTowers Sentinel Policies (P4 No Public Ingress, P6 Cost Guard, P7 Approved Modules)."
  organization = var.organization
  kind         = "sentinel"
  overridable  = true
  slug         = data.tfe_slug.sentinel_dir
}

resource "tfe_project_policy_set" "sentinel_noc" {
  policy_set_id = tfe_policy_set.sentinel_guardrails.id
  project_id    = tfe_project.noc_apps.id
}

resource "tfe_project_policy_set" "sentinel_energy" {
  policy_set_id = tfe_policy_set.sentinel_guardrails.id
  project_id    = tfe_project.energy_analytics.id
}

# ==============================================================================
# Act 3 & Act 8: AWS IAM OIDC Roles (Reuses existing account OIDC provider)
# ==============================================================================

data "aws_iam_openid_connect_provider" "hcp" {
  count = var.enable_oidc_roles ? 1 : 0
  url   = "https://app.terraform.io"
}

locals {
  oidc_arn      = var.enable_oidc_roles ? data.aws_iam_openid_connect_provider.hcp[0].arn : ""
  oidc_sub_base = "organization:${var.organization}:project:${tfe_project.platform_core.name}:workspace:${tfe_workspace.oidc_keyless_cli.name}:run_phase"
}

data "aws_iam_policy_document" "trust_plan" {
  count = var.enable_oidc_roles ? 1 : 0
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [local.oidc_arn]
    }
    condition {
      test     = "StringEquals"
      variable = "app.terraform.io:aud"
      values   = ["aws.workload.identity"]
    }
    condition {
      test     = "StringEquals"
      variable = "app.terraform.io:sub"
      values   = ["${local.oidc_sub_base}:plan"]
    }
  }
}

data "aws_iam_policy_document" "trust_apply" {
  count = var.enable_oidc_roles ? 1 : 0
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [local.oidc_arn]
    }
    condition {
      test     = "StringEquals"
      variable = "app.terraform.io:aud"
      values   = ["aws.workload.identity"]
    }
    condition {
      test     = "StringEquals"
      variable = "app.terraform.io:sub"
      values   = ["${local.oidc_sub_base}:apply"]
    }
  }
}

resource "aws_iam_role" "oidc_plan" {
  count              = var.enable_oidc_roles ? 1 : 0
  name               = "indus-hcp-aws-plan-oidc"
  assume_role_policy = data.aws_iam_policy_document.trust_plan[0].json
  description        = "ReadOnly OIDC plan role for IndusTowers Act 3 demo."
}

resource "aws_iam_role_policy_attachment" "oidc_plan_readonly" {
  count      = var.enable_oidc_roles ? 1 : 0
  role       = aws_iam_role.oidc_plan[0].name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

resource "aws_iam_role" "oidc_apply" {
  count              = var.enable_oidc_roles ? 1 : 0
  name               = "indus-hcp-aws-apply-oidc"
  assume_role_policy = data.aws_iam_policy_document.trust_apply[0].json
  description        = "Scoped apply OIDC role for IndusTowers Act 3 demo."
}

data "aws_iam_policy_document" "oidc_apply_policy" {
  count = var.enable_oidc_roles ? 1 : 0
  statement {
    sid       = "AllowSsmAndEc2InIndia"
    actions   = ["ssm:*", "ec2:*"]
    resources = ["*"]
    condition {
      test     = "StringEquals"
      variable = "aws:RequestedRegion"
      values   = ["ap-south-1", "ap-south-2"]
    }
  }
}

resource "aws_iam_role_policy" "oidc_apply_inline" {
  count  = var.enable_oidc_roles ? 1 : 0
  name   = "indus-oidc-apply-india"
  role   = aws_iam_role.oidc_apply[0].id
  policy = data.aws_iam_policy_document.oidc_apply_policy[0].json
}

resource "tfe_variable" "oidc_auth_flag" {
  count        = var.enable_oidc_roles ? 1 : 0
  workspace_id = tfe_workspace.oidc_keyless_cli.id
  key          = "TFC_AWS_PROVIDER_AUTH"
  value        = "true"
  category     = "env"
  description  = "Enables HCP Terraform OIDC workload identity for AWS."
}

resource "tfe_variable" "oidc_plan_role_arn" {
  count        = var.enable_oidc_roles ? 1 : 0
  workspace_id = tfe_workspace.oidc_keyless_cli.id
  key          = "TFC_AWS_PLAN_ROLE_ARN"
  value        = aws_iam_role.oidc_plan[0].arn
  category     = "env"
}

resource "tfe_variable" "oidc_apply_role_arn" {
  count        = var.enable_oidc_roles ? 1 : 0
  workspace_id = tfe_workspace.oidc_keyless_cli.id
  key          = "TFC_AWS_APPLY_ROLE_ARN"
  value        = aws_iam_role.oidc_apply[0].arn
  category     = "env"
}

# Act 8: OIDC Role for Terraform Stacks (`stacks/noc-app`)
data "aws_iam_policy_document" "trust_stacks" {
  count = var.enable_oidc_roles ? 1 : 0
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [local.oidc_arn]
    }
    condition {
      test     = "StringEquals"
      variable = "app.terraform.io:aud"
      values   = ["aws.workload.identity"]
    }
    condition {
      test     = "StringLike"
      variable = "app.terraform.io:sub"
      values   = ["organization:${var.organization}:project:${tfe_project.noc_apps.name}:stack:*"]
    }
  }
}

resource "aws_iam_role" "stacks_role" {
  count              = var.enable_oidc_roles ? 1 : 0
  name               = "indus-hcp-aws-stacks-noc"
  assume_role_policy = data.aws_iam_policy_document.trust_stacks[0].json
  description        = "OIDC role for IndusTowers Act 8 Terraform Stacks (Mumbai + DR Singapore)."
}

data "aws_iam_policy_document" "stacks_policy" {
  count = var.enable_oidc_roles ? 1 : 0
  statement {
    sid       = "AllowEc2SsmPrimaryAndDr"
    actions   = ["ec2:*", "ssm:GetParameter"]
    resources = ["*"]
    condition {
      test     = "StringEquals"
      variable = "aws:RequestedRegion"
      values   = ["ap-south-1", "ap-southeast-1"]
    }
  }
}

resource "aws_iam_role_policy" "stacks_inline" {
  count  = var.enable_oidc_roles ? 1 : 0
  name   = "indus-stacks-ec2"
  role   = aws_iam_role.stacks_role[0].id
  policy = data.aws_iam_policy_document.stacks_policy[0].json
}
