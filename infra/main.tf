data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

check "flow_enums_valid" {
  assert {
    condition = alltrue([
      for id, flow in local.flows_with_ports :
      contains(["in", "out"], flow.direction) &&
      contains(["tcp", "udp", "-1"], flow.protocol) &&
      contains(["normal", "contain", "recovery"], flow.mode)
    ])
    error_message = "Flow CSV has invalid enum values (direction/protocol/mode)."
  }
}

check "flow_targets_resolve_to_cidr" {
  assert {
    condition = alltrue([
      for id, flow in local.flows_with_ports :
      can(cidrhost(flow.target, 0))
    ])
    error_message = "One or more flow targets are not valid CIDR blocks after normalization."
  }
}

check "flow_ports_valid" {
  assert {
    condition = alltrue([
      for id, flow in local.flows_with_ports :
      (
        flow.protocol == "-1" &&
        flow.from_port == -1 &&
        flow.to_port == -1
        ) || (
        flow.protocol != "-1" &&
        flow.from_port >= 0 &&
        flow.to_port <= 65535 &&
        flow.from_port <= flow.to_port
      )
    ])
    error_message = "Invalid port range detected: use -1/-1 only with protocol -1, otherwise ports must be 0..65535 with from_port <= to_port."
  }
}

resource "aws_security_group" "incident_tier" {
  for_each    = local.incident_tiers
  name        = "incident-${each.key}"
  description = "Incident SG for ${each.key} tier"
  vpc_id      = aws_vpc.lab_vpc.id
}

resource "aws_vpc_security_group_ingress_rule" "incident" {
  for_each          = local.incident_ingress_flows
  security_group_id = aws_security_group.incident_tier[each.value.tier].id
  cidr_ipv4         = each.value.target
  ip_protocol       = each.value.protocol
  from_port         = each.value.protocol == "-1" ? null : each.value.from_port
  to_port           = each.value.protocol == "-1" ? null : each.value.to_port

  lifecycle {
    precondition {
      condition = !(
        each.value.tier != "edge" &&
        each.value.target == "0.0.0.0/0"
      )
      error_message = "Public ingress is only allowed on edge tier."
    }
  }
}

resource "aws_vpc_security_group_egress_rule" "incident" {
  for_each          = local.incident_egress_flows
  security_group_id = aws_security_group.incident_tier[each.value.tier].id
  cidr_ipv4         = each.value.target
  ip_protocol       = each.value.protocol
  from_port         = each.value.protocol == "-1" ? null : each.value.from_port
  to_port           = each.value.protocol == "-1" ? null : each.value.to_port

  lifecycle {
    precondition {
      condition = !(
        each.value.tier != "edge" &&
        each.value.target == "0.0.0.0/0"
      )
      error_message = "Public egress is only allowed on edge tier."
    }
  }
}