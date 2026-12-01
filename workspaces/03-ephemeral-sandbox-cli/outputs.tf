output "instance_id" {
  value = aws_instance.ephemeral.id
}

output "instance_name" {
  value = local.name
}

output "ephemeral_note" {
  value = "Workspace configured for automatic teardown after 72h of inactivity."
}
