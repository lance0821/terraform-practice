# Lab 2: Develop And Troubleshoot Dynamic Configuration

Maps to objective 2 from the Pro review page.

## Scenario

You need one reusable configuration that builds tiered security rules from mixed CSV/JSON inputs and fails fast when policy is violated.

## Prerequisites

- Use incident data under `infra/configs/incident/`
- Branch: `git checkout -b lab2-dynamic-config`

## 2a: Validate Configuration with Language Features

- Add variable validation for `incident_mode` and at least one additional variable.
- Add `check` blocks for invalid enum values and unresolved targets.
- Add one custom condition that fails on invalid port format/range.

## 2b: Query Providers Using Data Sources

- Use `aws_caller_identity`.
- Add one more source such as `aws_region` or `aws_vpc`.
- Output non-sensitive metadata from those sources.

## 2c: Compute and Interpolate with Functions

- Use these functions in meaningful places: `try`, `can`, `lookup`, `coalesce`, `distinct`, `flatten`, `merge`.
- Add short inline comments only where the intent would otherwise be unclear.

## 2d: Use Meta-Arguments

- Use `for_each` with stable keys for dynamic resources.
- Add at least one lifecycle precondition/postcondition or `create_before_destroy` where justified.

## 2e: Configure Variables and Outputs with Complex Types

- Define one `object(...)` variable.
- Define one `map(object(...))` variable.
- Add a nested output summarizing rule counts by tier and direction.

## 2f: Sensitive Data Best Practices

- Add one `sensitive = true` input variable.
- Ensure outputs do not expose it.
- Add notes about sensitive values still being present in state.

## Capstone 2: Dynamic Policy Engine Drill

Goal: prove all objective 2 skills in one run.

1. Run `mise run tf:validate` with valid data.
2. Break one CSV row intentionally and confirm your checks fail with a clear message.
3. Fix data and run `mise run tf:plan`.
4. Confirm dynamic resources are created from decoded data and typed variables.
5. Confirm sensitive values are redacted in output.

Pass criteria:

- Validation catches malformed input before apply.
- Resource addressing is stable across repeated plans.
- You can explain each advanced function/meta-argument you used.
