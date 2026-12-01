output "aws_assumed_caller_arn" {
  description = "Should reflect assumed-role/indus-hcp-aws-apply-... when Doormat static env vars are scoped off."
  value       = data.aws_caller_identity.current.arn
}
