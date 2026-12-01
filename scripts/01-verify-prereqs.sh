#!/usr/bin/env bash
set -euo pipefail

ORG="${HCP_ORG:-simrssin-tf-org}"
REGION="${AWS_REGION:-ap-south-1}"

echo "=== 1. Checking CLIs ==="
for cmd in terraform aws gh python3 jq; do
  command -v "$cmd" >/dev/null 2>&1 || { echo "MISSING: $cmd"; exit 1; }
  echo "OK: $cmd ($(command -v "$cmd"))"
done
terraform version | head -n 2

echo -e "\n=== 2. Checking AWS STS Session ($REGION) ==="
aws sts get-caller-identity --output json

echo -e "\n=== 3. Checking GitHub CLI Auth ==="
gh auth status

echo -e "\n=== 4. Checking HCP Terraform Token & Doormat-AWS-Credentials Variable Set ==="
python3 - "$ORG" <<'PY'
import json, os, sys, urllib.request
from datetime import datetime, timezone

org = sys.argv[1]
creds_path = os.path.expanduser("~/.terraform.d/credentials.tfrc.json")
token = os.environ.get("TFE_TOKEN")
if not token and os.path.exists(creds_path):
    token = json.load(open(creds_path))["credentials"]["app.terraform.io"]["token"]
if not token:
    print("ERROR: Neither TFE_TOKEN nor ~/.terraform.d/credentials.tfrc.json found.")
    sys.exit(1)

def api(path):
    req = urllib.request.Request(
        f"https://app.terraform.io/api/v2{path}",
        headers={"Authorization": f"Bearer {token}", "Content-Type": "application/vnd.api+json"},
    )
    with urllib.request.urlopen(req, timeout=15) as r:
        return json.loads(r.read())

vsets = api(f"/organizations/{org}/varsets")["data"]
for vs in vsets:
    if "AWS" in vs["attributes"]["name"] or vs["attributes"]["global"]:
        vlist = api(f"/varsets/{vs['id']}/relationships/vars")["data"]
        exp = next((v["attributes"]["value"] for v in vlist if v["attributes"]["key"] == "AWS_SESSION_EXPIRATION"), None)
        status = ""
        if exp:
            dt = datetime.fromisoformat(exp.replace("Z", "+00:00"))
            mins = int((dt - datetime.now(timezone.utc)).total_seconds() // 60)
            status = f" | expires in {mins} min ({exp})" if mins > 0 else f" | EXPIRED ({exp}) -> refresh Doormat!"
        print(f"VarSet: {vs['attributes']['name']} (global={vs['attributes']['global']}){status}")
PY
