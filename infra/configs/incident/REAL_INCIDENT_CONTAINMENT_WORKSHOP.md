# Real Incident Containment Workshop

This is a standalone lab from a clean slate. It does not depend on any Terraform code from the migration workshop. The only shared pieces are repository-level provider/backend settings.

You will practice Terraform as an operations control plane, not only a migration parser.

## Scenario

Two weeks after your migration cutover, suspicious outbound traffic is detected from one application subnet. You must:

- switch infrastructure into containment mode quickly
- preserve only SOC and forensics access
- keep enough telemetry and patching paths for incident response
- transition to controlled recovery without recreating resources

Your source-of-truth is now mixed policy + flow intent data:

- `infra/configs/incident/flows.csv`
- `infra/configs/incident/targets.json`
- `infra/configs/incident/assets.json`
- `infra/configs/incident/policy.json`

## Why this lab is different

Compared to the migration lab, this one emphasizes:

- operating modes (`normal`, `contain`, `recovery`) from one state model
- policy enforcement with Terraform `check` blocks
- blast-radius control via targeted diffs and stable `for_each` keys
- lifecycle thinking (contain first, then recover) without copy/paste stacks

## Lab outcomes

By the end, you should be able to:

1. Build mode-aware rule generation from a single CSV.
2. Merge CSV + JSON policy + JSON target maps into safe resource plans.
3. Prevent unsafe changes with explicit checks before apply.
4. Report rule deltas and incident blast radius via outputs.

## Standalone baseline

Assume prior lab code is deleted.

Use these files as your isolated lab implementation:

- `infra/incident_variables.tf`
- `infra/incident_locals.tf`
- `infra/incident_main.tf`
- `infra/incident_outputs.tf`

Starter scaffolding for these files already exists in this repository and is intentionally independent from any `migration_*` locals/resources.

## Data model details

`flows.csv` columns:

- `id`: unique identifier for stable keying
- `tier`: `edge` | `app` | `data`
- `direction`: `in` | `out`
- `protocol`: start with `tcp`
- `target`: symbolic name or CIDR
- `port`: single (`443`) or range (`4317-4318`)
- `mode`: `normal` | `contain` | `recovery`
- `priority`: lower means more critical intent
- `justification`: human explanation

## Implementation constraints

Use root module files under `infra/` for this lab first. Keep all logic in the `incident_*` files:

- `incident_variables.tf`
- `incident_locals.tf`
- `incident_main.tf`
- `incident_outputs.tf`

Do not reference migration locals/resources. Keep this lab isolated by prefixing names with `incident-`.

## Phase 1: Ingest and normalize data

1. Add variable `incident_mode` with allowed values `normal`, `contain`, `recovery`.
2. Load all incident config files in locals.
3. Resolve `target` names through `targets.json` with fallback to raw CIDR.
4. Parse `port` into `from_port`/`to_port`.
5. Build one normalized local object keyed by `id`.

Success criteria:

- `terraform validate` succeeds.
- An output shows normalized flow count by mode.

## Phase 2: Build mode-aware desired rules

1. In `normal` mode, include only `mode=normal` flows.
2. In `contain` mode, include `mode=contain` plus telemetry flows (`monitoring`) from any tier.
3. In `recovery` mode, include `mode=contain` + `mode=recovery` plus telemetry flows.
4. Use deterministic keys for resources so mode changes update rules predictably.

Success criteria:

- Plan diff changes rule sets when `incident_mode` changes.
- No resource address churn caused by unstable keys.

## Phase 3: Policy guardrails

Implement `check` blocks (or resource preconditions) that fail fast when:

1. `app` or `data` tier has public ingress (`0.0.0.0/0`).
2. Any public ingress port is not in `policy.public_ingress_ports_allowed`.
3. In `contain` mode, required targets from `policy.containment_required_targets` are absent.
4. In `recovery` mode, no target outside `policy.approved_recovery_targets` is introduced (except telemetry).

Success criteria:

- Intentionally breaking CSV data causes clear validation errors before apply.

## Phase 4: Resource implementation

1. Create one SG per tier: `incident-edge`, `incident-app`, `incident-data`.
2. Create ingress and egress rule resources from normalized desired flows.
3. Merge tags from existing variables and add:
   - `Scenario = incident-containment`
   - `IncidentMode = <mode>`

Success criteria:

- Three SGs and mode-specific rule counts appear in plan.
- Switching mode produces controlled, explainable changes.

## Phase 5: Operational outputs

Add outputs that help on-call responders:

1. Rule counts by tier and direction.
2. Targets currently allowed in each mode.
3. High-priority flows (`priority <= 1`) active in current mode.

Success criteria:

- You can explain blast radius from outputs only.

## Validation workflow

Run after each phase:

```bash
mise run terraform:fmt
mise run terraform:validate
mise run terraform:plan
```

To test mode transitions:

```bash
TF_VAR_incident_mode=normal mise run terraform:plan
TF_VAR_incident_mode=contain mise run terraform:plan
TF_VAR_incident_mode=recovery mise run terraform:plan
```

## Challenge tasks (optional)

1. Convert the root implementation into a reusable module `modules/incident_sg`.
2. Add a `break_glass` boolean that allows temporary public ingress to `edge` only, with explicit expiry date variable and check.
3. Add CI policy checks that reject commits where `contain` mode is missing required SOC access.

## What to review after completion

1. Did Terraform show minimal, deterministic diffs between modes?
2. Did checks prevent dangerous paths before apply?
3. Could another engineer infer incident posture from outputs alone?

If yes, you are practicing Terraform as IaC + operations intent, not just static provisioning.
