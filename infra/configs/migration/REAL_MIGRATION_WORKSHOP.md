# Real Migration Project (From Scratch)

This guide matches your current repository state (clean baseline) and walks you through rebuilding a production-style migration project end-to-end.

## Goal

Migrate spreadsheet-style network rules into Terraform-managed AWS security groups using:
- CSV rule exports
- JSON named-target mappings
- repeatable Terraform patterns (`for_each`, `csvdecode`, `jsondecode`, `check`)

## Data sources (restored)

- `infra/configs/migration/targets.json`
- `infra/configs/migration/apps.json`
- `infra/configs/migration/sg-edge.csv`
- `infra/configs/migration/sg-app.csv`
- `infra/configs/migration/sg-data.csv`

## Project phases

### Phase 1 — Rule ingestion in root module

Implement directly in `infra/` first (no module yet):
1. Load one CSV file (start with `sg-edge.csv`) using `csvdecode(file(...))`.
2. Split ingress/egress using `direction`.
3. Parse `port` to `from_port`/`to_port` for single and ranges.
4. Create one SG and its ingress/egress rule resources.

Success criteria:
- Plan shows expected ingress/egress count from `sg-edge.csv`.

### Phase 2 — Named target resolution

1. Load `targets.json` into a map.
2. Resolve each `cidr_block` by map lookup fallback:
   - name in map → mapped CIDR
   - otherwise keep raw value
3. Add validation check so unresolved names fail fast.

Success criteria:
- `corp-vpn`, `monitoring`, and app names resolve to CIDRs.
- Bad name values fail with clear error.

### Phase 3 — Expand to all migration CSVs

1. Add a map of CSV files:
   - `edge`, `app`, `data`
2. Use `for_each` to instantiate SG creation logic for all three.
3. Add outputs for SG IDs and rule counts by domain.

Success criteria:
- Three migration SGs planned.
- Output summary includes per-SG ingress/egress counts.

### Phase 4 — Harden for real migration usage

1. Add checks for:
   - valid direction values
   - valid CIDR targets
   - valid port syntax
2. Add tags for ownership and migration wave.
3. Add toggle variable to enable/disable migration stack safely.

Success criteria:
- Bad input data fails before resource creation.
- Migration rollout can be toggled.

### Phase 5 — Extract reusable module

Once root logic is stable:
1. Move SG CSV logic to a module under `modules/`.
2. Keep root concise: just data maps + module calls.
3. Re-run all checks.

Success criteria:
- Root has minimal SG logic.
- Same module handles `edge`, `app`, and `data` CSVs.

## Recommended command sequence per phase

```bash
mise run tf:fmt-check
mise run tf:validate
mise run tf:plan
```

## Learning checkpoints

- `csvdecode` + `for_each` for data-driven resources
- mapping names to CIDRs with fallback
- stable keys for duplicated names
- range parsing and fail-fast checks
- refactor from root logic to reusable module

## Next step now

Start Phase 1 with `sg-edge.csv` in root module. Keep it intentionally simple first, then iterate.
