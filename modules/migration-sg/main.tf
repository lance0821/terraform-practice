resource "aws_security_group" "this" {
  name        = "${var.project_name}-${var.environment}-${var.domain}-sg"
  description = "Security group for ${var.domain} migration resources"
  vpc_id      = var.vpc_id

  tags = merge(
    var.common_tags,
    {
      Name          = "${var.project_name}-${var.environment}-${var.domain}-sg"
      MigrationWave = var.migration_wave
      Migration     = "true"
    }
  )
}

resource "aws_vpc_security_group_ingress_rule" "this" {
  for_each          = local.flat_ingress_rules
  security_group_id = aws_security_group.this.id
  cidr_ipv4         = each.value.cidr_block_resolved
  from_port         = each.value.from_port
  ip_protocol       = each.value.protocol
  to_port           = each.value.to_port
}

resource "aws_vpc_security_group_egress_rule" "this" {
  for_each          = local.flat_egress_rules
  security_group_id = aws_security_group.this.id
  cidr_ipv4         = each.value.cidr_block_resolved
  from_port         = each.value.from_port
  ip_protocol       = each.value.protocol
  to_port           = each.value.to_port
}

check "valid_rule_directions" {
  assert {
    condition     = length(local.invalid_direction_rule_keys) == 0
    error_message = "[${var.domain}] Invalid direction values found (allowed: in, out): ${join(", ", sort(tolist(local.invalid_direction_rule_keys)))}"
  }
}

check "valid_rule_cidrs" {
  assert {
    condition     = length(local.invalid_cidr_rule_keys) == 0
    error_message = "[${var.domain}] Invalid resolved CIDR targets found: ${join(", ", sort(tolist(local.invalid_cidr_rule_keys)))}"
  }
}

check "valid_rule_ports" {
  assert {
    condition     = length(local.invalid_port_rule_keys) == 0
    error_message = "[${var.domain}] Invalid port syntax/range found: ${join(", ", sort(tolist(local.invalid_port_rule_keys)))}"
  }
}
