#!/usr/bin/env bash
set -euo pipefail

# Act 7: Inject out-of-band AWS drift on the managed Security Group and trigger HCP-TF Health Assessment.
SG_ID="${1:-}"
REGION="${AWS_REGION:-ap-south-1}"
ORG="${HCP_ORG:-simrssin-tf-org}"
WORKSPACE="${HCP_WS:-indus-noc-airtel-prod}"

if [ -z "$SG_ID" ]; then
  echo "Usage: $0 <security-group-id> [--revert]"
  exit 1
fi

if [[ "${2:-}" == "--revert" ]]; then
  aws ec2 revoke-security-group-ingress --region "$REGION" --group-id "$SG_ID" \
    --protocol tcp --port 22 --cidr 0.0.0.0/0 || true
  aws ec2 delete-tags --region "$REGION" --resources "$SG_ID" \
    --tags Key=DriftInjected || true
  echo "Local manual drift cleaned."
  exit 0
fi

echo "Injecting out-of-band console drift on $SG_ID in $REGION..."
aws ec2 authorize-security-group-ingress --region "$REGION" --group-id "$SG_ID" \
  --protocol tcp --port 22 --cidr 0.0.0.0/0 || true
aws ec2 create-tags --region "$REGION" --resources "$SG_ID" \
  --tags Key=DriftInjected,Value="manual-console-change"

echo "Triggering on-demand Health Assessment in HCP Terraform ($ORG/$WORKSPACE)..."
python3 - "$ORG" "$WORKSPACE" <<'PY'
import json, os, sys, urllib.request
org, ws = sys.argv[1], sys.argv[2]
token = os.environ.get("TFE_TOKEN") or json.load(open(os.path.expanduser("~/.terraform.d/credentials.tfrc.json")))["credentials"]["app.terraform.io"]["token"]
hdr = {"Authorization": f"Bearer {token}", "Content-Type": "application/vnd.api+json"}
ws_id = json.loads(urllib.request.urlopen(urllib.request.Request(f"https://app.terraform.io/api/v2/organizations/{org}/workspaces/{ws}", headers=hdr)).read())["data"]["id"]
req = urllib.request.Request(f"https://app.terraform.io/api/v2/workspaces/{ws_id}/actions/assess-health", method="POST", headers=hdr, data=b"")
try:
    with urllib.request.urlopen(req) as r:
        print("Health assessment queued:", r.status)
except urllib.error.HTTPError as e:
    print("Note:", e.code, e.read().decode())
PY
