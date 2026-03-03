locals {
  tags = merge(
    {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
    },
    var.extra_tags
  )

  migration_targets = jsondecode(file("${path.module}/configs/migration/targets.json"))
  migration_csv_files = {
    edge = "${path.module}/configs/migration/sg-edge.csv"
    app  = "${path.module}/configs/migration/sg-app.csv"
    data = "${path.module}/configs/migration/sg-data.csv"
  }

  migration_csv_data_by_domain = {
    for domain, file_path in local.migration_csv_files :
    domain => csvdecode(file(file_path))
  }

  migration_rules_parsed_by_domain = {
    for domain, rules in local.migration_csv_data_by_domain :
    domain => {
      for idx, rule in rules :
      format(
        "%s-%s-%s-%s-%s-%03d",
        lower(replace(rule.name, "_", "-")),
        lower(rule.direction),
        lower(rule.protocol),
        lower(replace(rule.cidr_block, "/", "-")),
        replace(trimspace(rule.port), ":", "-"),
        idx
      ) => merge(rule, {
        cidr_resolved   = lookup(local.migration_targets, trimspace(rule.cidr_block), trimspace(rule.cidr_block))
        port_normalized = replace(trimspace(rule.port), ":", "-")
        from_port = lower(rule.protocol) == "-1" ? 0 : tonumber(
          split("-", replace(trimspace(rule.port), ":", "-"))[0]
        )
        to_port = lower(rule.protocol) == "-1" ? 0 : tonumber(
          length(split("-", replace(trimspace(rule.port), ":", "-"))) > 1
          ? split("-", replace(trimspace(rule.port), ":", "-"))[1]
          : split("-", replace(trimspace(rule.port), ":", "-"))[0]
        )
      })
    }
  }

  migration_ingress_rules_by_domain = {
    for domain, parsed_rules in local.migration_rules_parsed_by_domain :
    domain => {
      for key, rule in parsed_rules :
      key => rule
      if lower(rule.direction) == "in"
    }
  }

  migration_egress_rules_by_domain = {
    for domain, parsed_rules in local.migration_rules_parsed_by_domain :
    domain => {
      for key, rule in parsed_rules :
      key => rule
      if lower(rule.direction) == "out"
    }
  }

  migration_ingress_rules = merge([
    for domain, rules in local.migration_ingress_rules_by_domain : {
      for key, rule in rules :
      "${domain}/${key}" => merge(rule, { domain = domain })
    }
  ]...)

  migration_egress_rules = merge([
    for domain, rules in local.migration_egress_rules_by_domain : {
      for key, rule in rules :
      "${domain}/${key}" => merge(rule, { domain = domain })
    }
  ]...)

  unresolved_cidr_targets = sort(distinct(flatten([
    for domain, rules in local.migration_rules_parsed_by_domain : [
      for rule in values(rules) : "${domain}:${rule.cidr_block}"
      if !can(cidrhost(rule.cidr_resolved, 0))
    ]
  ])))

  migration_rule_counts_by_domain = {
    for domain, _ in local.migration_csv_files :
    domain => {
      ingress = length(local.migration_ingress_rules_by_domain[domain])
      egress  = length(local.migration_egress_rules_by_domain[domain])
      total   = length(local.migration_rules_parsed_by_domain[domain])
    }
  }
}

