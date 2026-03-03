data "aws_caller_identity" "current" {}

resource "aws_vpc" "migration" {
	cidr_block           = "10.200.0.0/16"
	enable_dns_support   = true
	enable_dns_hostnames = true

	tags = merge(local.tags, {
		Name = "${var.project_name}-${var.environment}-migration-vpc"
	})
}

locals {
	migration_vpc_id = var.vpc_id != null ? var.vpc_id : aws_vpc.migration.id
}

check "resolved_named_targets" {
	assert {
		condition     = length(local.unresolved_cidr_targets) == 0
		error_message = "Unresolved non-CIDR targets in migration CSVs: ${join(", ", local.unresolved_cidr_targets)}. Add them to configs/migration/targets.json or use CIDR notation directly."
	}
}

resource "aws_security_group" "migration" {
	for_each = local.migration_csv_files

	name_prefix = "${var.project_name}-${var.environment}-${each.key}-"
	description = "Migration SG for ${each.key} domain rules"
	vpc_id      = local.migration_vpc_id

	tags = merge(local.tags, {
		Name   = "${var.project_name}-${var.environment}-${each.key}"
		Domain = each.key
	})
}

resource "aws_vpc_security_group_ingress_rule" "migration" {
	for_each = local.migration_ingress_rules

	security_group_id = aws_security_group.migration[each.value.domain].id
	description       = each.value.name
	cidr_ipv4         = each.value.cidr_resolved
	ip_protocol       = lower(each.value.protocol)
	from_port         = lower(each.value.protocol) == "-1" ? null : each.value.from_port
	to_port           = lower(each.value.protocol) == "-1" ? null : each.value.to_port
}

resource "aws_vpc_security_group_egress_rule" "migration" {
	for_each = local.migration_egress_rules

	security_group_id = aws_security_group.migration[each.value.domain].id
	description       = each.value.name
	cidr_ipv4         = each.value.cidr_resolved
	ip_protocol       = lower(each.value.protocol)
	from_port         = lower(each.value.protocol) == "-1" ? null : each.value.from_port
	to_port           = lower(each.value.protocol) == "-1" ? null : each.value.to_port
}