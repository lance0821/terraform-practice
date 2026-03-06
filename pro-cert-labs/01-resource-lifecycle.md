# Lab 1: Manage Resource Lifecycle

Maps to objective 1 from the Pro review page.

## Scenario

You are on platform operations duty and must safely roll out, inspect, and roll back a Terraform-managed stack while proving you understand state operations.

## Prerequisites

- AWS credentials are valid: `mise run aws:whoami`
- Terraform init task works: `mise run tf:init`
- Branch: `git checkout -b lab1-lifecycle`

## 1a: Initialize Configuration (`terraform init`)

- Run `mise run tf:init`.
- Run `terraform -chdir=infra init -upgrade`.
- In notes, explain when to use normal init vs `-upgrade`.

## 1b: Generate Execution Plans (`terraform plan`)

- Run `mise run tf:plan`.
- Run `terraform -chdir=infra plan -refresh-only`.
- Run `terraform -chdir=infra plan -destroy`.
- Write one sentence for what each plan mode is used for.

## 1c: Apply Changes (`terraform apply`)

- Apply a saved plan: `terraform -chdir=infra apply -input=false tfplan`.
- Verify outputs and state addresses: `terraform -chdir=infra state list`.

## 1d: Destroy Resources (`terraform destroy`)

- Practice targeted destroy: `terraform -chdir=infra destroy -target=<resource_address>`.
- If this is a dedicated lab environment, run full destroy: `mise run tf:destroy`.
- Re-run plan and confirm no unexpected managed resources remain.

## 1e: Manage State, Import, and Drift

- Simulate drift by changing one managed attribute outside Terraform (for example a tag).
- Run `terraform -chdir=infra plan` and confirm drift appears.
- Reconcile drift with `terraform -chdir=infra apply` and verify clean plan.
- Practice import both ways:
	- Legacy CLI import (state-only): keep a matching `resource` block, then run `terraform -chdir=infra import <resource_address> <real_world_id>`.
	- Declarative import block: add
		```hcl
		import {
			to = <resource_address>
			id = <real_world_id>
		}
		```
		then run `terraform -chdir=infra plan` and `terraform -chdir=infra apply`.
- Optional (Terraform 1.14+): try config generation with `terraform -chdir=infra plan -generate-config-out=generated_import.tf`.
- Rename one resource address and preserve continuity with a `moved` block:
	```hcl
	moved {
		from = <old_resource_address>
		to   = <new_resource_address>
	}
	```
- Exam prep note: know both import workflows. `terraform import` and `import { to, id }` both bind existing infrastructure to state; `from/to` is for `moved`, not `import`.

## Capstone 1: Lifecycle Incident Drill

Goal: demonstrate all of objective 1 in one flow.

1. Initialize from a clean clone and run normal and `-upgrade` init.
2. Produce standard, refresh-only, and destroy plans and explain differences.
3. Apply from a saved plan file, then list state addresses.
4. Introduce drift, detect drift in plan, and reconcile with apply.
5. Import one existing resource and refactor one address with `moved`.
6. Run targeted destroy and explain blast radius.

Pass criteria:

- You can execute every lifecycle command without prompts/help text.
- You can explain what changed in state after each step.
- No unintended destroy/recreate appears during import/refactor steps.
