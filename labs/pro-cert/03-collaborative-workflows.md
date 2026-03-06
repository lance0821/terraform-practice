# Lab 3: Collaborative Terraform Workflows

Objective mapping: 3a, 3b, 3c, 3d.

## Scenario

You are standardizing Terraform workflow for a team using shared remote state, automation-safe commands, and cross-stack data sharing.

## Tasks

1. Pin versions clearly.
- Review `infra/versions.tf` and explain Terraform and provider constraints.
- Explain what changed in `.terraform.lock.hcl` and why lock files matter.

2. Verify remote backend configuration.
- Review `infra/backend.tf`.
- Run `mise run tf:init` and confirm backend is configured for S3.
- Validate lock behavior expectation in your setup.

3. Define automation workflow.
- Document exact non-interactive sequence for CI:
  1. `mise run tf:fmt`
  2. `mise run tf:validate`
  3. `mise run tf:plan`
  4. `mise run tf:apply`
- Include how to gate apply to approved changes.

4. Share state across configurations.
- Create a small second stack folder (for example `infra-consumer/`) or separate config path.
- Read outputs from the primary stack using `terraform_remote_state`.
- Consume at least one output (for example VPC or SG ID) in a local value.

## Failure Drill

1. Change a provider version constraint to conflict with lock file.
2. Run `mise run tf:init` and observe behavior.
3. Resolve the conflict and re-initialize cleanly.

## Success Criteria

- You can explain remote backend + lock strategy.
- You can show a repeatable CI-safe command flow.
- You can demonstrate cross-stack output consumption.
