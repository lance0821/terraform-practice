# Lab 5: Configure and Use Providers

Objective mapping: 5a, 5b, 5c, 5d.

## Scenario

Your team deploys to multiple AWS regions/accounts and needs reliable provider configuration, auth hygiene, and provider-debug workflows.

## Tasks

1. Review plugin model and provider requirements.
- Inspect `required_providers` in `infra/versions.tf`.
- Explain provider source addresses and version constraints.

2. Configure provider aliases.
- Add a second AWS provider alias (for example `aws.dr`).
- Use one resource or data source with `provider = aws.dr`.

3. Validate auth model.
- Run `aws sts get-caller-identity` and verify expected profile/account.
- Confirm Terraform provider uses intended credentials flow.

4. Practice provider upgrade and lock handling.
- Run `mise run tf:init` and observe `.terraform.lock.hcl` changes.
- Explain when lock updates should be committed.

5. Troubleshoot a provider issue.
- Intentionally set an invalid region or bad alias reference.
- Run `mise run tf:plan` and capture the error.
- Fix and verify clean plan.

## Debug Drill

1. Run plan with debug logging once:
- `TF_LOG=DEBUG terraform -chdir=infra plan -input=false`
2. Identify one useful diagnostic line and summarize it.

## Success Criteria

- Multi-provider alias usage works.
- Auth path is understood and verifiable.
- You can diagnose and fix at least one provider configuration error.
