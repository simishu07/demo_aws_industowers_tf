#!/usr/bin/env bash
set -euo pipefail

# Act 7: Create (or delete) an unmanaged AWS Security Group for Terraform Search & Import demo.
REGION="${AWS_REGION:-ap-south-1}"
NAME="indus-unmanaged-legacy-sg"

if [[ "${1:-}" == "--cleanup" ]]; then
  SG_ID=$(aws ec2 describe-security-groups --region "$REGION" --filters "Name=group-name,Values=$NAME" --query 'SecurityGroups[0].GroupId' --output text)
  if [ "$SG_ID" != "None" ] && [ -n "$SG_ID" ]; then
    aws ec2 delete-security-group --region "$REGION" --group-id "$SG_ID"
    echo "Deleted $SG_ID ($NAME)"
  fi
  exit 0
fi

VPC_ID=$(aws ec2 describe-vpcs --region "$REGION" --filters Name=isDefault,Values=true --query 'Vpcs[0].VpcId' --output text)
SG_ID=$(aws ec2 create-security-group --region "$REGION" --group-name "$NAME" \
  --description "Legacy manually-created SG for IndusTowers Search and Import demo" \
  --vpc-id "$VPC_ID" --query 'GroupId' --output text)
aws ec2 create-tags --region "$REGION" --resources "$SG_ID" \
  --tags Key=Name,Value="$NAME" Key=Origin,Value=ManualConsole

echo "Created unmanaged Security Group: $SG_ID in $VPC_ID ($REGION)"
echo "Use in import {} block: id = \"$SG_ID\""
