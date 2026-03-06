# Lab 4: Create, Maintain, and Use Modules

Objective mapping: 4a, 4b, 4c, 4d.

## Scenario

You need to refactor repeated root logic into a reusable module with versioned interfaces and safe state moves.

## Tasks

1. Create a module.
- Build `modules/incident_sg/` with:
  - `main.tf`
  - `variables.tf`
  - `outputs.tf`
  - `versions.tf`
- Module should create one SG and associated rules from input maps.

2. Use the module.
- Replace direct SG resource blocks in root with `module` blocks.
- Instantiate once per tier (`edge`, `app`, `data`) using `for_each`.

3. Refactor safely with `moved` blocks.
- Add `moved` blocks so state transitions from prior root resources to module addresses without destroy/recreate.

4. Add versioning expectations.
- If using local source, document intended version tags for future registry/git usage.
- Include a sample `source` and `version` pattern in comments.

## Validation

1. Run `mise run tf:plan` before refactor and save output.
2. Run `mise run tf:plan` after refactor.
3. Confirm minimal/no destructive churn due to `moved` blocks.

## Success Criteria

- Root configuration is thinner and orchestration-focused.
- Module interface is explicit and reusable.
- Refactor preserves state continuity.
