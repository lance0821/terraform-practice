# Terraform Pro Review Labs (Sections 1-6)

These labs are based on the HashiCorp Terraform Pro review objectives:
`https://developer.hashicorp.com/terraform/tutorials/pro-cert/pro-review`

Goal: practice each exam section with hands-on tasks in your existing repo.

Each lab is now structured with explicit objective subsections (for example `1a`, `1b`, `1c`) and ends with a capstone that validates the full section.

## Lab Order

1. `pro-cert-labs/01-resource-lifecycle.md`
2. `pro-cert-labs/02-dynamic-configuration.md`
3. `pro-cert-labs/03-collaborative-workflows.md`
4. `pro-cert-labs/04-modules.md`
5. `pro-cert-labs/05-providers.md`
6. `pro-cert-labs/06-hcp-terraform.md`

## How To Use This Track

- Work in a feature branch for each lab.
- Keep notes under each lab's "Evidence" section.
- Prefer `mise run tf:*` tasks when available.
- Use `terraform state list` and `terraform show` often to build state intuition.

## Recommended Cadence

- Complete one lab per day, then do a 20-minute recap quiz from memory.
- Re-run failed steps without copy/paste to build command recall.

## Existing Incident Lab

Your incident containment lab remains in `infra/configs/incident/`.
This track is separate so you can return to incident work after the pro review set.
