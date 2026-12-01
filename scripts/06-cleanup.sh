#!/usr/bin/env bash
set -euo pipefail

# Safe cleanup order:
# 1. Destroy workloads inside CLI-driven workspaces (and trigger destroy in VCS workspaces via HCP-TF UI)
# 2. Destroy bootstrap/ ONLY after all workspaces are empty of AWS resources.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEMO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

echo "Destroying CLI-driven workspaces..."
for ws in 00-cli-primer 03-ephemeral-sandbox-cli 05-oidc-keyless-cli; do
  echo "--- $ws ---"
  (cd "$DEMO_ROOT/workspaces/$ws" && terraform init -input=false && terraform destroy -auto-approve) || true
done

echo ""
echo "IMPORTANT: Ensure VCS workspaces (indus-noc-airtel-prod, indus-network-baseline, indus-hybrid-agent-dc)"
echo "and any Act 8 Stack deployments are destroyed in HCP Terraform UI BEFORE destroying bootstrap/."
read -r -p "Proceed to destroy bootstrap/ (y/N)? " ans
if [[ "$ans" =~ ^[Yy]$ ]]; then
  (cd "$DEMO_ROOT/bootstrap" && terraform init -input=false && terraform destroy -auto-approve)
fi
