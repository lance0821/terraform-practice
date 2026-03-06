# Lab 2: Dynamic Configuration and Troubleshooting

Objective mapping: 2a, 2b, 2c, 2d, 2e, 2f.

## Scenario

You must convert static rules into dynamic, validated Terraform driven by CSV/JSON source data while preventing bad inputs.

## Tasks

1. Build dynamic locals from external data.
- Use `csvdecode(file(...))` and `jsondecode(file(...))` with files under `infra/configs/incident`.
- Normalize target, direction, ports, and priority into one local map keyed by stable IDs.

2. Add validation and checks.
- Add variable validation for `incident_mode`.
- Add `check` blocks for enum values and resolvable CIDR targets.
- Add one custom condition that fails on invalid port ranges.

### TODO Walkthrough (Task 2)

Use this checklist to implement the requirement in small steps.

#### TODO 2.1: Add `incident_mode` input validation

File: `infra/variables.tf`

```hcl
# TODO: Add this variable and keep only allowed mode values.
variable "incident_mode" {
	type        = string
	description = "Rule mode selector: normal | contain | recovery"
	default     = "normal"

	validation {
		condition = contains(
			["normal", "contain", "recovery"],
			lower(trimspace(var.incident_mode))
		)
		error_message = "incident_mode must be one of: normal, contain, recovery."
	}
}
```

Hint:
- Use `lower(trimspace(...))` so input is case/whitespace tolerant.

#### TODO 2.2: Add enum and target resolvability checks

File: `infra/main.tf` (or another root `.tf` file)

```hcl
# TODO: Validate enum-like fields in decoded flow rows.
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

# TODO: Ensure every target is resolvable to CIDR after lookup normalization.
check "flow_targets_resolve_to_cidr" {
	assert {
		condition = alltrue([
			for id, flow in local.flows_with_ports :
			can(cidrhost(flow.target, 0))
		])
		error_message = "One or more flow targets are not valid CIDR blocks after normalization."
	}
}
```

Hints:
- `alltrue([...])` is useful for "every row must pass" validation.
- If this fails, check `infra/configs/incident/targets.json` for missing aliases.

#### TODO 2.3: Add custom invalid port range condition

File: `infra/main.tf` (same file as checks above)

```hcl
# TODO: Reject bad port ranges before planning resources.
check "flow_ports_valid" {
	assert {
		condition = alltrue([
			for id, flow in local.flows_with_ports :
			flow.from_port >= 0 &&
			flow.to_port <= 65535 &&
			flow.from_port <= flow.to_port
		])
		error_message = "Invalid port range detected: ports must be 0..65535 and from_port <= to_port."
	}
}
```

Hints:
- This catches both out-of-bounds values and reversed ranges.
- Your current `from_port`/`to_port` locals already support this check cleanly.

#### TODO 2.4: Validate your implementation

From repo root:

```bash
mise run tf:validate
mise run tf:plan
```

Expected outcome:
- Clean inputs: both commands succeed.
- Broken CSV/target/mode: `check` or variable validation fails with clear error output.

3. Use data sources and functions.
- Add at least one AWS data source (for example `aws_caller_identity` or `aws_region`).
- Use functions such as `lookup`, `split`, `tonumber`, `contains`, `alltrue`, `can`.

4. Use meta-arguments.
- Use `for_each` for security group rules.
- Add one `lifecycle` precondition or postcondition.

### TODO Walkthrough (Task 4)

Use this checklist to implement dynamic security groups and rules with meta-arguments.

#### TODO 4.1: Derive tiers and rule maps for `for_each`

File: `infra/locals.tf`

```hcl
# TODO: Build data-driven collections for SG and rule resources.
locals {
	incident_tiers = toset([
		for id, flow in local.flows_with_ports : flow.tier
	])

	incident_ingress_flows = {
		for id, flow in local.flows_with_ports :
		id => flow if flow.direction == "in"
	}

	incident_egress_flows = {
		for id, flow in local.flows_with_ports :
		id => flow if flow.direction == "out"
	}
}
```

Hints:
- Keep `id` as the map key so Terraform addresses stay stable.
- `toset([...])` gives you one SG per unique tier.

#### TODO 4.2: Create one security group per tier with `for_each`

File: `infra/main.tf`

```hcl
# TODO: Create SGs dynamically for every tier present in flow data.
resource "aws_security_group" "incident_tier" {
	for_each = local.incident_tiers

	name        = "incident-${each.key}"
	description = "Incident SG for ${each.key} tier"
	vpc_id      = aws_vpc.lab_vpc.id
}
```

Hints:
- `each.key` will be `edge`, `app`, or `data` from your CSV.
- This satisfies meta-argument usage for SG creation.

#### TODO 4.3: Create ingress rules with `for_each` and a lifecycle precondition

File: `infra/main.tf`

```hcl
# TODO: Build ingress rules from normalized flow rows.
resource "aws_vpc_security_group_ingress_rule" "incident" {
	for_each = local.incident_ingress_flows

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
```

Hints:
- This precondition is evaluated before apply and guards unsafe intent.
- You can swap this to a `postcondition` if you want to practice both styles.

#### TODO 4.4: Create egress rules with `for_each`

File: `infra/main.tf`

```hcl
# TODO: Build egress rules from normalized flow rows.
resource "aws_vpc_security_group_egress_rule" "incident" {
	for_each = local.incident_egress_flows

	security_group_id = aws_security_group.incident_tier[each.value.tier].id
	cidr_ipv4         = each.value.target
	ip_protocol       = each.value.protocol
	from_port         = each.value.protocol == "-1" ? null : each.value.from_port
	to_port           = each.value.protocol == "-1" ? null : each.value.to_port
}
```

Hints:
- Using separate ingress/egress resources keeps logic and troubleshooting simpler.
- This satisfies meta-argument usage for security group rules.

#### TODO 4.5: Add outputs to validate dynamic creation

File: `infra/outputs.tf`

```hcl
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
```

Hints:
- These outputs help you verify that resources are generated from data, not hardcoded.

#### TODO 4.6: Validate and run an intentional failure drill

From repo root:

```bash
mise run tf:fmt
mise run tf:validate
mise run tf:plan
```

Drill:
- Change one row in `infra/configs/incident/flows.csv` so `tier=app`, `direction=in`, `target=0.0.0.0/0`.
- Re-run `mise run tf:plan` and confirm lifecycle precondition failure.
- Revert and confirm clean validate/plan.


5. Handle sensitive data correctly.
- Add a sensitive input variable (for example a token-like value).
- Mark it `sensitive = true`.
- Ensure outputs do not expose raw sensitive values.

## Troubleshooting Drill

1. Intentionally break one CSV row (bad mode or non-CIDR unresolved target).
2. Run `mise run tf:validate` and `mise run tf:plan`.
3. Fix the issue and verify clean validate/plan.

## Success Criteria

- Dynamic resources are created from decoded data.
- Validation catches malformed inputs before apply.
- Sensitive values are protected from plain-text output.
