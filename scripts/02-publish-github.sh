#!/usr/bin/env bash
set -euo pipefail

# Pushes demo_aws_industowers_tf to GitHub for VCS-driven workspaces & Stacks,
# and optionally publishes modules/terraform-aws-indus-vm to its own repo with v1.0.0 / v1.1.0 tags
# for HCP Terraform Private Registry (Act 2: Test-Integrated Publishing, Deprecation, Revocation, No-Code).

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEMO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
GH_USER="${GH_USER:-simishu07}"
MAIN_REPO="${MAIN_REPO:-demo_aws_industowers_tf}"
MOD_REPO="${MOD_REPO:-terraform-aws-indus-vm}"

cd "$DEMO_ROOT"
if [ ! -d .git ]; then
  git init -b main
fi
git add -A
git diff --cached --quiet || git commit -m "feat: IndusTowers HCP Terraform Enterprise demo"

if ! gh repo view "$GH_USER/$MAIN_REPO" >/dev/null 2>&1; then
  gh repo create "$GH_USER/$MAIN_REPO" --private --source=. --remote=origin --push
else
  git remote get-url origin >/dev/null 2>&1 || git remote add origin "git@github.com:$GH_USER/$MAIN_REPO.git"
  git push -u origin main
fi

echo "Main repo ready: https://github.com/$GH_USER/$MAIN_REPO"

if [[ "${PUBLISH_REGISTRY_MODULE:-false}" == "true" ]]; then
  TMP_MOD="$(mktemp -d)"
  cp -R "$DEMO_ROOT/modules/terraform-aws-indus-vm/." "$TMP_MOD/"
  rm -rf "$TMP_MOD/.terraform" "$TMP_MOD/.terraform.lock.hcl"
  cp "$DEMO_ROOT/.gitignore" "$TMP_MOD/.gitignore"
  cd "$TMP_MOD"
  git init -b main
  git add -A
  git commit -m "feat: initial golden VM module v1.0.0"
  git tag v1.0.0

  if ! gh repo view "$GH_USER/$MOD_REPO" >/dev/null 2>&1; then
    gh repo create "$GH_USER/$MOD_REPO" --private --source=. --remote=origin --push
  else
    git remote add origin "git@github.com:$GH_USER/$MOD_REPO.git"
    git push -f -u origin main
  fi
  git push -f origin v1.0.0

  # Create v1.1.0 tag for deprecation/upgrade demo in Act 2
  printf "\n# v1.1.0: Hardened metadata & continuous validation\n" >> README.md
  git add README.md
  git commit -m "chore: release v1.1.0"
  git tag v1.1.0
  git push -f origin main v1.1.0
  rm -rf "$TMP_MOD"
  echo "Registry module repo ready with v1.0.0 & v1.1.0: https://github.com/$GH_USER/$MOD_REPO"
fi
