# Lab 4: Create, Maintain, And Use Terraform Modules

Maps to objective 4 from the Pro review page.

## Scenario

You need to package repeated security-group logic into a reusable internal module, then refactor root code without replacing existing resources.

## Prerequisites

- Branch: `git checkout -b lab4-modules`
- Existing incident resources under `infra/incident_*.tf`

## 4a: Create a Module

- Create `modules/incident_sg/` with `main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`.
- Move SG and rule creation logic into the module.
- Keep backend/provider root setup out of the module.

## 4b: Use a Module in Configuration

- Replace direct root resources with one or more module calls.
- Use `for_each` per tier where appropriate.
- Pass explicit typed inputs (flows, tiers, tags, VPC ID).

## 4c: Refactor Module and Apply Versioning Mindset

- Improve module interface without breaking callers where possible.
- Document semver policy for future changes.
- Add notes showing what would be a major vs minor version bump.

## 4d: Refactor Existing Configuration into Modules

- Add `moved` blocks for address changes during refactor.
- Run plan before/after and verify no unnecessary destroy/create.

## Capstone 4: Zero-Churn Module Refactor

Goal: convert root SG logic to module usage with stable state.

1. Snapshot a baseline plan before refactor.
2. Implement module and switch root to module calls.
3. Add `moved` blocks to map old addresses to new addresses.
4. Re-run plan and verify only intended deltas remain.
5. Document your module contract and versioning strategy.

Pass criteria:

- Root config is thin and orchestration-focused.
- State continuity is preserved across refactor.
- Module interface is typed and reusable.
