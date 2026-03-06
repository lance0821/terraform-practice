# output "all_flow_data" {
#     value = local.all_flow_data
# }

# output "ingress_rules" {
#     value = local.ingress_flow
# }

# output "parsed_flow_data" {
#     value = local.flows_with_ports
# }

# output  "csv_flow_data" {
#     value = local.csv_flow_data
# }

# output "flows_sanitized" {
#     value = local.flows_sanitized
# }
# output "Flows_with_targets" {
#     value = local.flows_with_targets
# }

output "flows_with_ports" {
  value = local.flows_with_ports
}

output "account_id" {
  value = data.aws_caller_identity.current.account_id
}

output "aws_region_name" {
  value = data.aws_region.current
}

output "incident_security_group_ids" {
	value = {
		for tier, sg in aws_security_group.incident_tier :
		tier => sg.id
	}
}

output "incident_rule_counts" {
	value = {
		ingress = length(aws_vpc_security_group_ingress_rule.incident)
		egress  = length(aws_vpc_security_group_egress_rule.incident)
	}
}