# Lab 1: Manage Resource Lifecycle

Objective mapping: 1a, 1b, 1c, 1d, 1e.

## Scenario

You are onboarding a new environment and must run the full Terraform lifecycle safely, including state operations and drift handling.

## Tasks

1. Initialize and inspect providers.
- Run `mise run tf:init`.
- Confirm `.terraform.lock.hcl` is present and provider versions are pinned.

2. Generate a plan and inspect it deeply.
- Run `mise run tf:plan`.
- Run `terraform -chdir=infra show tfplan`.
- Identify creates/updates/destroys and output changes.

3. Apply and verify state.
- Run `mise run tf:apply`.
- Run `terraform -chdir=infra state list`.
- Record all managed addresses.

4. Simulate drift and reconcile.
- Change one tag value in code and re-run `mise run tf:plan`.
- Explain the drift signal in plan output.
- Re-apply and verify clean plan.

5. Practice safe destroy workflow.
- Run `mise run tf:plan` and save a final pre-destroy snapshot.
- Run `mise run tf:destroy`.
- Verify `terraform -chdir=infra state list` returns no managed objects.

## Stretch

1. Add an `import` block for an existing resource (if available in your account) and run plan.
2. Add a `moved` block by renaming one resource block and preserving state continuity.

## Success Criteria

- You can explain `init`, `plan`, `apply`, `destroy` flags you used.
- You can demonstrate one drift detection and reconciliation cycle.
- You can show at least one state-focused operation (`state list`, `import`, or `moved`).
