output "account_id" {
  description = "AWS account ID of the current caller."
  value       = data.aws_caller_identity.current.account_id
}

output "migration_security_group_ids" {
  description = "Security group IDs by migration domain."
  value       = { for domain, sg in aws_security_group.migration : domain => sg.id }
}

output "migration_rule_counts_by_domain" {
  description = "Ingress and egress rule counts by migration domain."
  value       = local.migration_rule_counts_by_domain
}

