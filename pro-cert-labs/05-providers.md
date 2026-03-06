# Lab 5: Configure And Use Terraform Providers

Maps to objective 5 from the Pro review page.

## Scenario

Your org runs multi-account and multi-region deployments. You must configure provider aliases, pin versions, and debug plugin/provider issues quickly.

## Prerequisites

- Branch: `git checkout -b lab5-providers`
- At least one valid AWS profile/session

## 5a: Understand Terraform Plugin-Based Architecture

- Inspect installed providers after init.
- Explain provider source address, version resolution, and plugin download/cache behavior.
- Note how `.terraform.lock.hcl` participates in provider integrity.

## 5b: Configure Providers (Aliasing, Versioning, Sourcing, Upgrades)

- Review and justify `required_providers` in `infra/versions.tf`.
- Add one aliased provider in `infra/providers.tf` (for example `aws.secondary`).
- Use the alias in at least one resource or data source.
- Re-run init and confirm lock-file/provider behavior.

## 5c: Manage Provider Authentication

- Validate active identity (`aws sts get-caller-identity`).
- Document auth model tradeoffs: SSO profile vs env vars vs assumed role.
- Confirm Terraform uses the expected credentials path.

## 5d: Troubleshoot Provider Errors

- Intentionally trigger one provider error (bad region/profile/constraint).
- Run plan and capture the error.
- Fix the issue and verify a clean plan.
- Run once with `TF_LOG=INFO` and note one useful diagnostic line.

## Capstone 5: Multi-Region Provider Drill

Goal: prove provider mastery under real failure and recovery conditions.

1. Run init and confirm provider versions/lock file.
2. Execute plan with default provider and one aliased provider.
3. Break provider config intentionally and capture failure details.
4. Restore valid config and reach clean plan.
5. Summarize auth strategy and upgrade approach for team use.

Pass criteria:

- Aliased provider usage is visible in plan.
- You can diagnose provider failures quickly.
- You can justify credentials and version governance choices.
