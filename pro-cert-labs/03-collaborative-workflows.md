# Lab 3: Develop Collaborative Terraform Workflows

Maps to objective 3 from the Pro review page.

## Scenario

Your team needs reproducible automation across environments with safe shared state and clear version pinning.

## Prerequisites

- Branch: `git checkout -b lab3-collab-workflow`
- S3 backend variables configured (`TF_STATE_BUCKET`, prefix, env)

## 3a: Manage Terraform, Providers, and Modules with Version Constraints

- Review `infra/versions.tf` and tighten constraints intentionally.
- Explain strict pins vs ranges in your notes.
- Re-run init and inspect `.terraform.lock.hcl` changes.

## 3b: Configure Remote State

- Verify `infra/backend.tf` and environment variables used at init time.
- Run `mise run tf:init` and confirm backend is remote.
- Document state lock behavior in your environment.

## 3c: Use Terraform Workflow in Automation

- Run non-interactive flow:
  - `terraform -chdir=infra plan -input=false -out=tfplan`
  - `terraform -chdir=infra apply -input=false tfplan`
- Explain why applying a saved plan is safer for CI approvals.

## 3d: Share Data Across Configurations and Workspaces

- Create a small consumer config (for example `infra-shared-consumer/`).
- Read one output from `infra/` using `terraform_remote_state`.
- Use that value in a local and output.
- Document your dev/staging/prod separation model.

## Capstone 3: Team Pipeline Simulation

Goal: run a full collaborative workflow like a real team pipeline.

1. Re-init against remote backend and verify lock behavior.
2. Execute non-interactive plan and saved-plan apply.
3. Show lock-file/provider version governance is intentional.
4. Consume one remote-state output in the consumer stack.
5. Write a short CI promotion checklist (plan -> review -> apply).

Pass criteria:

- Commands are reproducible and non-interactive.
- Remote-state sharing works without hardcoded IDs.
- You can explain how your workflow prevents unsafe applies.
