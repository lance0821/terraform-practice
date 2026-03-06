// id,tier,direction,protocol,target,port,mode,priority,justification
locals {
  csv_flow_data    = csvdecode(file("${path.module}/configs/incident/flows.csv"))
  json_target_data = jsondecode(file("${path.module}/configs/incident/targets.json"))

  flows_sanitized = { for flow in local.csv_flow_data : flow.id => {
    "id"            = trimspace(flow.id),
    "tier"          = trimspace(flow.tier),
    "direction"     = trimspace(flow.direction),
    "protocol"      = trimspace(flow.protocol),
    "target"        = trimspace(flow.target),
    "port_raw"      = [for port in split("-", trimspace(flow.port)) : tonumber(port)],
    "mode"          = trimspace(flow.mode),
    "priority"      = tonumber(trimspace(flow.priority)),
    "justification" = trimspace(flow.justification)
  } }

  flows_with_targets = { for id, host in local.flows_sanitized : id => merge(host, {
    "target" = can(cidrhost(host.target, 0)) ? host.target : lookup(local.json_target_data, host.target, host.target),
  }) }

  flows_with_ports = { for id, host in local.flows_with_targets : id => merge(
    { for k, v in host : k => v if k != "port_raw" }, {
      from_port = host.port_raw[0],
      to_port   = try(host.port_raw[1], host.port_raw[0])
    }
  ) }

  incident_tiers         = toset([for flow in local.flows_with_ports : flow.tier])
  incident_ingress_flows = { for id, flow in local.flows_with_ports : "${id}-ingress" => flow if flow.direction == "in" }
  incident_egress_flows  = { for id, flow in local.flows_with_ports : "${id}-egress" => flow if flow.direction == "out" }
}




# locals {
#     csv_flow_data = csvdecode(file("${path.module}/configs/incident/flows.csv"))
#     json_policy_data = jsondecode(file("${path.module}/configs/incident/policy.json"))
#     json_assets_data = jsondecode(file("${path.module}/configs/incident/assets.json"))
#     json_targets_data = jsondecode(file("${path.module}/configs/incident/targets.json"))

#     // id,tier,direction,protocol,target,port,mode,priority,justification
#     flows_sanitized = {for flow in local.csv_flow_data: flow.id => {
#         "id" = trimspace(flow.id),
#         "tier" = trimspace(flow.tier),
#         "direction" = trimspace(flow.direction),
#         "protocol" = trimspace(flow.protocol),
#         "target" = trimspace(flow.target),
#         "port_raw" = [for p in split("-", trimspace(flow.port)) : tonumber(p)],
#         "mode" = trimspace(flow.mode),
#         "priority" = trimspace(flow.priority),
#         "justification" = trimspace(flow.justification),
#     }}

#     flows_with_targets = {for id, host in local.flows_sanitized : id => merge(host, {
#         "target" = can(cidrhost(host.target, 0)) ? host.target : lookup(local.json_targets_data, host.target, host.target),
#     })}

#     flows_without_port_raw = {for id, host in local.flows_with_targets : id => {
#         for key, value in host : key => value if key != "port_raw"
#     }}

#     flows_with_ports = {for id, host in local.flows_with_targets : id => merge(local.flows_without_port_raw[id], {
#         "from_port" = host.port_raw[0],
#         "to_port" = try(host.port_raw[1], host.port_raw[0]),
#     })}

#     ingress_flow = {for id, host in local.flows_with_ports : "${id}-ingress" => host if host.direction == "in"}
#     egress_flow = {for id, host in local.flows_with_ports : "${id}-egress" => host if host.direction == "out"}
# }