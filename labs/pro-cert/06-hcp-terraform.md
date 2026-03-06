# Lab 6: HCP Terraform Collaboration and Governance

Objective mapping: 6a, 6b, 6c, 6d.

Note: This objective is marked multiple-choice on the exam, but you should still practice the workflow conceptually or with an optional HCP Terraform sandbox.

## Scenario

You are moving from local CLI runs to HCP Terraform-managed runs with workspace controls, variable management, and policy enforcement.

## Tasks

1. Map the HCP run workflow.
- Document run lifecycle stages: plan, policy check, cost estimation (if enabled), apply.
- Explain speculative vs standard runs.

2. Workspace design.
- Define a workspace strategy for `dev`, `staging`, `prod`.
- Document naming convention, VCS connection model, and access model.

3. Provider credentials in HCP.
- Compare static workspace variables vs dynamic credentials.
- Write a short decision matrix for which approach to use and why.

4. Policy and governance.
- Define two example policy rules (for example no public ingress on app/data tiers, mandatory tags).
- Describe enforcement level choices (advisory vs mandatory).

5. Migration plan.
- Draft a migration checklist from local backend to HCP Terraform.
- Include rollback and break-glass handling.

## Optional Hands-On (If HCP Org Available)

1. Create one test workspace.
2. Connect this repo branch.
3. Run a speculative plan.
4. Add one workspace variable and re-run.

## Success Criteria

- You can explain HCP run flow and workspace controls clearly.
- You can justify credential strategy and policy enforcement choices.
- You can outline a realistic migration plan from local to HCP.
