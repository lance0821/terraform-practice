# output "csv_data" {
#   value = local.csv_data
# }

# output "all_rules" {
#   value = local.all_rules
# }

output "ingress_rules" {
  value = local.flat_ingress_rules
}

output "egress_rules" {
  value = local.flat_egress_rules
}

# output "security_groups" {
#   value = aws_security_group.lab_sg
# }

# output "flattened_data" {
#   value = local.all_rules
# }
