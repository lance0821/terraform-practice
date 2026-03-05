locals {
  csv_data = csvdecode(file(var.csv_path))

  raw_rules = [
    for sg_rule in local.csv_data : {
      rule_key = join("::", [
        var.domain,
        lower(trimspace(sg_rule.direction)),
        replace(lookup(var.targets_map, trimspace(sg_rule.cidr_block), trimspace(sg_rule.cidr_block)), "/", "_"),
        replace(trimspace(sg_rule.port), "-", "_"),
        lower(trimspace(sg_rule.protocol)),
        trimspace(sg_rule.name)
      ])
      name                = trimspace(sg_rule.name)
      direction           = lower(trimspace(sg_rule.direction))
      protocol            = lower(trimspace(sg_rule.protocol))
      cidr_block_raw      = trimspace(sg_rule.cidr_block)
      cidr_block_resolved = lookup(var.targets_map, trimspace(sg_rule.cidr_block), trimspace(sg_rule.cidr_block))
      port_raw            = trimspace(sg_rule.port)
      from_port           = length(regexall("^\\d+$|^\\d+-\\d+$", trimspace(sg_rule.port))) > 0 ? tonumber(split("-", trimspace(sg_rule.port))[0]) : null
      to_port             = length(regexall("^\\d+-\\d+$", trimspace(sg_rule.port))) > 0 ? tonumber(split("-", trimspace(sg_rule.port))[1]) : (length(regexall("^\\d+$", trimspace(sg_rule.port))) > 0 ? tonumber(trimspace(sg_rule.port)) : null)
    }
  ]

  all_rules = {
    for rule in local.raw_rules : rule.rule_key => rule
  }

  ingress_rules = { for rule_key, rule in local.all_rules : rule_key => rule if rule.direction == "in" }
  egress_rules  = { for rule_key, rule in local.all_rules : rule_key => rule if rule.direction == "out" }

  rule_has_valid_cidr = {
    for rule_key, rule in local.all_rules : rule_key => can(cidrnetmask(rule.cidr_block_resolved))
  }

  rule_has_valid_port_range = {
    for rule_key, rule in local.all_rules :
    rule_key => !(rule.from_port == null || rule.to_port == null || !(rule.from_port >= 0 && rule.to_port <= 65535 && rule.from_port <= rule.to_port))
  }

  flat_ingress_rules = {
    for rule_key, rule in local.ingress_rules : rule_key => rule
    if local.rule_has_valid_cidr[rule_key] && local.rule_has_valid_port_range[rule_key]
  }

  flat_egress_rules = {
    for rule_key, rule in local.egress_rules : rule_key => rule
    if local.rule_has_valid_cidr[rule_key] && local.rule_has_valid_port_range[rule_key]
  }

  invalid_direction_rule_keys = toset([
    for rule_key, rule in local.all_rules : rule_key
    if !contains(["in", "out"], rule.direction)
  ])

  invalid_cidr_rule_keys = toset([
    for rule_key, rule in local.all_rules : rule_key
    if !local.rule_has_valid_cidr[rule_key]
  ])

  invalid_port_rule_keys = toset([
    for rule_key, rule in local.all_rules : rule_key
    if !local.rule_has_valid_port_range[rule_key]
  ])
}