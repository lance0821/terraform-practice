// name,direction,protocol,cidr_block,port
locals {
  csv_files = {
    edge = "${path.module}/configs/migration/sg-edge.csv"
    data = "${path.module}/configs/migration/sg-data.csv"
    app  = "${path.module}/configs/migration/sg-app.csv"
  }

  csv_data = {
    for file_key, file_path in local.csv_files : file_key => csvdecode(file(file_path))
  }
  json_data = jsondecode(file("${path.module}/configs/migration/targets.json"))

  # Normalize raw CSV values once so rule-building logic stays readable.
  sanitized_csv_data = {
    for domain, rules in local.csv_data : domain => [
      for row in rules : {
        name       = trimspace(row.name)
        direction  = lower(trimspace(row.direction))
        protocol   = lower(trimspace(row.protocol))
        cidr_block = trimspace(row.cidr_block)
        port       = trimspace(row.port)
      }
    ]
  }

  all_rules = {
    for domain, rules in local.sanitized_csv_data : domain => {
      for idx, row in rules : idx => {
        name                = row.name
        direction           = row.direction
        protocol            = row.protocol
        cidr_block_raw      = row.cidr_block
        cidr_block          = can(cidrhost(row.cidr_block, 0)) ? row.cidr_block : lookup(local.json_data, row.cidr_block, null)
        port_raw            = row.port
        from_port           = length(regexall("^\\d+$|^\\d+-\\d+$", row.port)) > 0 ? tonumber(split("-", row.port)[0]) : null
        to_port             = length(regexall("^\\d+-\\d+$", row.port)) > 0 ? tonumber(split("-", row.port)[1]) : (length(regexall("^\\d+$", row.port)) > 0 ? tonumber(row.port) : null)
        has_valid_direction = contains(["in", "out"], row.direction)
      }
    }
  }

  ingress_rules = {
    for domain, rules in local.all_rules : domain => {
      for idx, rule in rules : idx => rule
      if rule.direction == "in"
    }
  }

  egress_rules = {
    for domain, rules in local.all_rules : domain => {
      for idx, rule in rules : idx => rule
      if rule.direction == "out"
    }
  }

  rule_has_valid_cidr = {
    for domain, rules in local.all_rules :
    domain => {
      for idx, rule in rules :
      idx => can(cidrnetmask(rule.cidr_block))
    }
  }

  rule_has_valid_port_range = {
    for domain, rules in local.all_rules :
    domain => {
      for idx, rule in rules :
      idx => !(rule.from_port == null || rule.to_port == null || !(rule.from_port >= 0 && rule.to_port <= 65535 && rule.from_port <= rule.to_port))
    }
  }

  invalid_direction_rule_keys = toset(flatten([
    for domain, rules in local.all_rules : [
      for idx, rule in rules : "${domain}-${idx}"
      if !rule.has_valid_direction
    ]
  ]))

  invalid_cidr_rule_keys = toset(flatten([
    for domain, rules in local.all_rules : [
      for idx, _ in rules : "${domain}-${idx}"
      if !local.rule_has_valid_cidr[domain][idx]
    ]
  ]))

  invalid_port_rule_keys = toset(flatten([
    for domain, rules in local.all_rules : [
      for idx, _ in rules : "${domain}-${idx}"
      if !local.rule_has_valid_port_range[domain][idx]
    ]
  ]))

  flat_ingress_rules = merge([
    for domain, rules in local.ingress_rules : {
      for idx, rule in rules : "${domain}-${idx}" => rule
      if local.rule_has_valid_cidr[domain][idx] && local.rule_has_valid_port_range[domain][idx]
    }
  ]...)

  flat_egress_rules = merge([
    for domain, rules in local.egress_rules : {
      for idx, rule in rules : "${domain}-${idx}" => rule
      if local.rule_has_valid_cidr[domain][idx] && local.rule_has_valid_port_range[domain][idx]
    }
  ]...)
}

