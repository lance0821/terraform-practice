# Create a VPC
resource "aws_vpc" "lab_vpc" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_security_group" "lab_sg" {
  count       = var.enable_migration_stack ? 1 : 0
  name        = "${var.project_name}-${var.environment}-migration-sg"
  description = "Test security group for this lab"
  vpc_id      = aws_vpc.lab_vpc.id

  tags = merge(
    {
      Name          = "${var.project_name}-${var.environment}-migration-sg"
      Project       = var.project_name
      Environment   = var.environment
      Owner         = var.owner
      Team          = var.team
      MigrationWave = var.migration_wave
      Migration     = "true"
      ManagedBy     = "Terraform"
    },
    var.extra_tags
  )
}

check "resolved_cidr_targets" {
  assert {
    condition = !var.enable_migration_stack || alltrue(flatten([
      for domain, domain_rules in local.all_rules : [
        for idx, _ in domain_rules : local.rule_has_valid_cidr[domain][idx]
      ]
    ]))
    error_message = "Unresolved cidr_block target(s) found. Must be valid CIDR or key in targets.json."
  }
}

check "valid_rule_directions" {
  assert {
    condition     = !var.enable_migration_stack || length(local.invalid_direction_rule_keys) == 0
    error_message = "Invalid direction values found (allowed: in, out): ${join(", ", sort(tolist(local.invalid_direction_rule_keys)))}"
  }
}

check "valid_rule_ports" {
  assert {
    condition     = !var.enable_migration_stack || length(local.invalid_port_rule_keys) == 0
    error_message = "Invalid port syntax/range found: ${join(", ", sort(tolist(local.invalid_port_rule_keys)))}"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_tls_ipv4" {
  security_group_id = aws_security_group.lab_sg[0].id
  for_each          = var.enable_migration_stack ? local.flat_ingress_rules : {}
  cidr_ipv4         = each.value.cidr_block
  from_port         = each.value.from_port
  ip_protocol       = each.value.protocol
  to_port           = each.value.to_port

}

resource "aws_vpc_security_group_egress_rule" "allow_tls_ipv4" {
  security_group_id = aws_security_group.lab_sg[0].id
  for_each          = var.enable_migration_stack ? local.flat_egress_rules : {}
  cidr_ipv4         = each.value.cidr_block
  from_port         = each.value.from_port
  ip_protocol       = each.value.protocol
  to_port           = each.value.to_port
}