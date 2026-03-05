output "security_group_id" {
  description = "Created security group ID for this domain."
  value       = aws_security_group.this.id
}

output "ingress_count" {
  description = "Ingress rule count for this domain after direction split."
  value       = length(local.ingress_rules)
}

output "egress_count" {
  description = "Egress rule count for this domain after direction split."
  value       = length(local.egress_rules)
}

output "all_rules" {
  description = "Normalized rules map for this domain keyed by stable rule_key."
  value       = local.all_rules
}
