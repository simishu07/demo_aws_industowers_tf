#!/usr/bin/env python3
"""Act 8: Poll HCP Terraform Audit Trail API (demonstrates SIEM log retention beyond 14 days)."""
import json
import os
import sys
import urllib.request

creds_path = os.path.expanduser("~/.terraform.d/credentials.tfrc.json")
token = os.environ.get("TFE_AUDIT_TOKEN") or os.environ.get("TFE_TOKEN")
if not token and os.path.exists(creds_path):
    token = json.load(open(creds_path))["credentials"]["app.terraform.io"]["token"]

if not token:
    print("Missing TFE_AUDIT_TOKEN / TFE_TOKEN.", file=sys.stderr)
    sys.exit(1)

req = urllib.request.Request(
    "https://app.terraform.io/api/v2/organization/audit-trail?page[size]=15",
    headers={"Authorization": f"Bearer {token}", "Content-Type": "application/vnd.api+json"},
)
try:
    with urllib.request.urlopen(req, timeout=15) as r:
        data = json.loads(r.read())
    for item in data.get("data", []):
        print(
            f"{item.get('timestamp')} | {item.get('resource')} | "
            f"{item.get('action')} | actor={item.get('auth', {}).get('impersonator_email') or item.get('auth', {}).get('accessor_id')}"
        )
except urllib.error.HTTPError as e:
    print(f"Audit Trail API returned HTTP {e.code}: {e.read().decode()}")
    print("Tip: Audit Trail requires an Organization Token or Audit Trail Token.")
PY
