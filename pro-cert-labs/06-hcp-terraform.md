# Lab 6: Collaborate With HCP Terraform (Multiple-Choice Domain)

Maps to objective 6 from the Pro review page.

## Scenario

Your team is moving from local CLI operations to HCP Terraform for remote runs, policy enforcement, workspace governance, and secure credentials.

## Note

This objective is marked multiple-choice focused, so this lab is architecture and workflow-heavy.

## 6a: Analyze the HCP Terraform Run Workflow

- Map run lifecycle: VCS push -> speculative plan -> policy checks -> apply -> state update.
- Identify where approvals, run tasks, and exceptions should occur.
- Explain speculative vs standard runs.

## 6b: Understand Workspaces and Access Management

- Design workspace model for this repo (per environment vs per component).
- Define team permissions and variable set strategy.
- Write tradeoffs and recommended default.

## 6c: Manage Provider Credentials in HCP Terraform

- Compare static workspace variables vs dynamic credentials.
- Recommend one model for your team and include risk/benefit notes.
- Document credential rotation and incident response expectations.

## 6d: Analyze Policy as Code and Governance

- Propose at least three policy checks for this repo.
- Map each policy to `advisory` or `mandatory`.
- Explain exception workflow and auditability requirements.

## Capstone 6: HCP Migration Design Review

Goal: prove end-to-end readiness for HCP Terraform operations.

1. Produce a one-page run-workflow design with approvals and failure paths.
2. Produce a workspace/access model for `dev`, `staging`, `prod`.
3. Produce a credentials decision matrix and final recommendation.
4. Produce a policy matrix (policy, rationale, enforcement, exception path).
5. Produce a migration checklist from current backend model to HCP Terraform.

Pass criteria:

- Design is internally consistent and secure.
- Policies map directly to risks in your current repo.
- Another engineer can execute migration from your checklist.
