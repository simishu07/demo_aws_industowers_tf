output "vpc_id" {
  description = "Shared baseline VPC ID consumed by downstream application workspaces."
  value       = var.use_existing_default_vpc ? data.aws_vpc.default[0].id : aws_vpc.this[0].id
}

output "subnet_id" {
  description = "Primary application subnet ID."
  value       = var.use_existing_default_vpc ? data.aws_subnets.default[0].ids[0] : aws_subnet.app_private_a[0].id
}

output "vpc_cidr" {
  description = "VPC CIDR block."
  value       = var.use_existing_default_vpc ? data.aws_vpc.default[0].cidr_block : aws_vpc.this[0].cidr_block
}

output "region" {
  description = "Region where the shared network baseline is deployed."
  value       = var.region
}
