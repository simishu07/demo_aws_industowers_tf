# Optional OPA (Rego) Reference Policy — Act 5 Multi-Engine Showcase
# Demonstrates CIS AWS EBS Encryption check in OPA for teams standardized on Rego.
package terraform.policies.cis_ebs_encryption

import future.keywords.if
import future.keywords.in

deny[msg] if {
  some rc in input.plan.resource_changes
  rc.type == "aws_instance"
  some action in rc.change.actions
  action in ["create", "update"]

  root_block := rc.change.after.root_block_device[0]
  not root_block.encrypted
  msg := sprintf("[OPA CIS-EBS] Instance %s must enable root_block_device.encrypted = true.", [rc.address])
}
