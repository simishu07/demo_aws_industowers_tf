output "hybrid_agent_ssm_arn" {
  value = aws_ssm_parameter.hybrid_agent_handshake.arn
}
