output "projects" {
  value = {
    platform_core       = tfe_project.platform_core.id
    noc_apps            = tfe_project.noc_apps.id
    energy_analytics    = tfe_project.energy_analytics.id
    sandbox_selfservice = tfe_project.sandbox_selfservice.id
  }
}

output "workspaces" {
  value = {
    act0_cli_primer       = tfe_workspace.act0_cli_primer.html_url
    network_baseline_vcs  = tfe_workspace.network_baseline_vcs.html_url
    noc_app_vcs           = tfe_workspace.noc_app_vcs.html_url
    ephemeral_sandbox_cli = tfe_workspace.ephemeral_sandbox_cli.html_url
    hybrid_agent_vcs      = tfe_workspace.hybrid_agent_vcs.html_url
    oidc_keyless_cli      = tfe_workspace.oidc_keyless_cli.html_url
  }
}

output "agent_pool_id" {
  value = tfe_agent_pool.dc_agents.id
}

output "agent_token" {
  sensitive   = true
  description = "Run `terraform output -raw agent_token` to populate agents/.env for Act 4."
  value       = tfe_agent_token.dc_agent_token.token
}

output "oidc_plan_role_arn" {
  value = var.enable_oidc_roles ? aws_iam_role.oidc_plan[0].arn : null
}

output "oidc_apply_role_arn" {
  value = var.enable_oidc_roles ? aws_iam_role.oidc_apply[0].arn : null
}

output "stacks_role_arn" {
  value = var.enable_oidc_roles ? aws_iam_role.stacks_role[0].arn : null
}
