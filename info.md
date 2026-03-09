# Terraform Professional Exam Section 2: The Complete Dynamic Configuration Guide

**Section 2 — “Develop & troubleshoot dynamic configuration” — is the HCL authoring core of the Terraform Authoring and Operations Professional exam.** It spans six sub-objectives (2a through 2f) that test your ability to write, validate, and debug dynamic Terraform configuration using complex types, meta-arguments, expressions, functions, and data sources. The exam is hands-on: candidates work in a pre-provisioned Linux environment  with VS Code, writing and modifying real Terraform code against live AWS infrastructure.   You get access to Terraform and AWS documentation during the exam,  but no external search engines — making deep familiarity with HCL syntax essential. 

The exam consists of **12 multiple-choice questions and 4 hands-on lab scenarios** over 4 hours.   Exam takers consistently report that Section 2 skills pervade every lab:  you’ll receive existing, suboptimal Terraform configurations and must refactor them using dynamic blocks, `for_each`, complex type variables, and functions — all without destroying production resources. 

-----

## Objective 2a: Validating configuration with tests, checks, and custom conditions

This objective covers four distinct validation mechanisms, each with different behaviors and use cases. Understanding **when each blocks operations versus merely warns** is critical.

### Terraform tests (`terraform test`)

Available since **v1.6.0**  (mocking added in v1.7.0), test files use the `.tftest.hcl` extension   and are discovered in the root configuration directory and a `tests/` subdirectory.  Each test file contains **run blocks** that execute sequentially, with each run block optionally containing **assert blocks** that validate conditions.  

Key syntax and behavior candidates must know:

- The **default command is `apply`**, not `plan` — this creates real infrastructure unless mocked. Use `command = plan` for unit-style testing.  
- **Assert blocks** use `condition` (boolean expression) and `error_message` (string).  All asserts in a run block must pass for the run to pass. 
- **`expect_failures`** lists checkable objects (variables, resources, outputs) expected to fail their custom conditions. The test passes if listed objects fail.  Only applies to user-defined custom conditions — type mismatches still cause overall test failure. 
- **Variable precedence in tests is highest** — test file variables override environment variables, `.tfvars`, and CLI input. 
- **Mock providers** (v1.7.0+) replace real providers entirely, requiring no credentials.  They generate synthetic values for computed attributes.  Three override block types exist: `override_resource`, `override_data`, and `override_module`.  
- After all run blocks complete, Terraform **automatically destroys** all created infrastructure, even if tests fail.

### Check blocks (v1.5.0+)

Check blocks are the **only validation mechanism that does not block operations**. A failed check assertion produces a **warning**, and Terraform continues.   This makes them ideal for continuous validation such as health checks,  certificate expiry monitoring, and budget alerts. 

```hcl
check "api_health" {
  data "http" "endpoint" {
    url = "https://api.example.com/health"
  }
  assert {
    condition     = data.http.endpoint.status_code == 200
    error_message = "API health check failed"
  }
}
```

Check blocks can contain **zero or one scoped data source** and **one or more assert blocks**. The nested data source is only referenceable within its parent check block and is fetched as the final step of plan or apply. Errors from nested data sources are masked as warnings. 

### Variable validation, type constraints, and custom conditions

**Variable validation blocks** (v0.13+) enforce constraints on input values.  The `condition` expression can **only reference the variable being validated** (pre-v1.9; from v1.9+ it can reference other variables and locals). The pattern `can(regex("^ami-", var.ami_id))` is essential — `regex()` throws errors on non-matches, so wrapping with `can()` converts errors to boolean `false`. 

**Type constraints** use Terraform’s type system with **three primitive types** (string, number, bool), **three collection types** (list, set, map), and **two structural types** (object, tuple).  The `optional()` modifier (v1.3+) makes object attributes optional with optional default values.  The `any` keyword is a placeholder for type inference, not a type itself  — `list(any)` with `["a", 1, true]` resolves to `list(string)` via automatic conversion, but `["a", [], "b"]` fails because string and tuple share no common type.  

**Preconditions and postconditions** (v1.2+) live inside `lifecycle` blocks on resources and data sources (or directly on outputs). Preconditions run **before** resource creation and cannot use `self`. Postconditions run **after** creation and can use `self`.  Both block operations on failure   — unlike check blocks. 

**Validation evaluation order**: variable validations → preconditions → postconditions → check blocks. 

-----

## Objective 2b: Querying providers with data sources

Data sources perform **read-only** queries against provider APIs.   They’re referenced as `data.<TYPE>.<LABEL>.<ATTRIBUTE>`   and support the `count`, `for_each`, `provider`, `depends_on`, and `lifecycle` (precondition/postcondition) meta-arguments. 

**Timing is critical for the exam.** Data sources read during the **plan phase** by default, but are **deferred to apply** when their arguments depend on resources with pending changes or computed values unknown until apply.  Using `depends_on` on a data source forces deferral to apply, making plan output less informative — use it as a last resort.  

The exam specifically tests these AWS data sources:

- **`aws_ami`** — Dynamic AMI lookup with `filter` blocks and `most_recent = true`.  Multiple filter blocks are ANDed; multiple values within a filter are ORed. Without `most_recent = true`, multiple matches cause an error.
- **`aws_iam_policy_document`** — Generates IAM policy JSON from HCL.  Outputs `.json` attribute. Uses `&{...}` notation to pass through AWS policy variables without Terraform interpolation. 
- **`aws_caller_identity`** — Returns `account_id`, `arn`, and `user_id` with no arguments.  Read during plan phase.
- **`aws_subnet`** — Subnet lookup by filters or ID.  Returns VPC ID, CIDR block, availability zone.
- **`aws_iam_session_context`** — Resolves session information from an ARN.

-----

## Objective 2c: Computing data with HCL functions

Terraform provides **9 categories** of built-in functions.  You cannot define custom functions in HCL (though provider-defined functions exist since v1.8). Exam takers report you don’t need to memorize exact argument signatures since documentation is available, but you **must know which function solves which problem** to work efficiently under time pressure. 

### Functions most critical for the exam

**Collection functions** form the backbone of dynamic configuration:

- **`flatten()`** — Converts nested lists to flat sequences. Essential pattern for `for_each` with nested structures: `flatten([for k, v in var.networks : [for s in v.subnets : {network = k, subnet = s}]])`
- **`merge()`** — Combines maps; **last value wins** for duplicate keys. Common for merging default and custom tags.
- **`lookup(map, key, default)`** — Map access with fallback value. Unlike `map["key"]`, doesn’t error on missing keys.
- **`element(list, index)`** — List access that **wraps around** using modulo. `element(["a","b","c"], 3)` returns `"a"`.
- **`keys()` / `values()`** — Extract from maps. Keys return in **lexicographic order**.
- **`zipmap(keys, values)`** — Constructs maps from parallel lists.
- **`coalesce()` / `coalescelist()`** — Returns first non-empty/non-null value.
- **`one()`** — Extracts single element from conditional count resources: `one(aws_instance.example[*].id)`.

**Type conversion functions** are essential for `for_each` compatibility:

- **`toset()`** converts lists to sets for `for_each`. Removes duplicates and ordering.
- **`try(expr1, expr2, ...)`** returns the first expression that doesn’t error. Will NOT catch undeclared references — only runtime evaluation errors.
- **`can(expr)`** returns boolean indicating if an expression evaluates without errors.  Critical in variable validation blocks. 

**Encoding functions** (`jsonencode`, `jsondecode`, `yamlencode`, `yamldecode`) convert between HCL values and serialization formats. **Best practice**: prefer `jsonencode` over `templatefile` for generating JSON to ensure valid syntax.

**Filesystem functions** — `templatefile(path, vars)` renders templates using `${...}` interpolation and `%{...}` directives (for/if). Template files conventionally use `.tftpl` extension.   Evaluated during initial validation — **cannot read dynamically generated files**. The `file()` function reads file contents as a string with the same timing constraint.

**Networking functions** — `cidrsubnet(prefix, newbits, netnum)` calculates subnet addresses. `cidrsubnet("10.0.0.0/16", 8, 1)` returns `"10.0.1.0/24"`. `cidrhost()` calculates host IPs within a CIDR.

**Function composition** chains functions freely: `join(",", sort(distinct(concat(var.list1, var.list2))))`. The **expansion syntax** `func(list...)` expands a list into separate function arguments. 

-----

## Objective 2d: Meta-arguments that drive dynamic resource creation

This is arguably the most heavily tested sub-objective. Exam scenarios require advanced use of `count`, `for_each`, dynamic blocks, and lifecycle rules to refactor existing configurations. 

### count vs. for_each: the fundamental choice

|Aspect               |`count`                                                                 |`for_each`                                 |
|---------------------|------------------------------------------------------------------------|-------------------------------------------|
|Input                |Whole number ≥ 0                                                        |Map or set of strings                      |
|Instance identity    |Numeric index: `resource[0]`                                            |String key: `resource["name"]`             |
|Adding/removing items|All subsequent indices shift → **destructive**                          |Only affected instance changes → **stable**|
|Best for             |Identical instances, conditional creation (`count = var.create ? 1 : 0`)|Distinct configurations per instance       |

**Both require values known before apply** — they cannot reference computed attributes like resource IDs from APIs.  They **cannot be combined** in the same block.   `for_each` does not implicitly convert lists — you must use `toset()` explicitly.  Sensitive values cannot be used as `for_each` keys because keys appear in plan output.

**Chaining `for_each`** between resources is a powerful pattern:

```hcl
resource "aws_vpc" "example" {
  for_each   = var.vpcs
  cidr_block = each.value.cidr_block
}
resource "aws_internet_gateway" "example" {
  for_each = aws_vpc.example  # chains directly
  vpc_id   = each.value.id
}
```

### Dynamic blocks

Dynamic blocks generate **repeated nested blocks** within resources.   They contain a `for_each` argument and a `content` block defining the generated nested block body. The iterator defaults to the block label name but can be customized with the `iterator` argument.  

```hcl
resource "aws_security_group" "example" {
  dynamic "ingress" {
    for_each = var.ingress_rules
    content {
      from_port   = ingress.value.from_port
      to_port     = ingress.value.to_port
      protocol    = ingress.value.protocol
      cidr_blocks = ingress.value.cidr_blocks
    }
  }
}
```

**Critical constraints**: Dynamic blocks can only generate resource-type-specific nested blocks — they **cannot generate `lifecycle`, `provisioner`, or other meta-argument blocks**.  Nested dynamic blocks are supported. HashiCorp recommends using dynamic blocks **sparingly** — overuse makes configuration hard to read and maintain.  

### lifecycle rules

**All lifecycle rules accept only literal values** — no expressions, variables, or references. This is because lifecycle blocks are processed before expression evaluation.

- **`create_before_destroy`**: Creates replacement before destroying current resource.  **Propagates to dependencies** automatically.
- **`prevent_destroy`**: Rejects plans that would destroy the resource.  Does **not** protect against removing the resource block entirely from configuration.
- **`ignore_changes`**: Ignores external changes to specified attributes.  Use `all` to ignore everything. Still applies during initial creation.
- **`replace_triggered_by`**: Forces replacement when referenced resources change. References must point to managed resources only.

### depends_on

Explicit dependency declaration as a **last resort** when Terraform cannot infer dependencies from expression references.   Using `depends_on` on data sources defers their reading to apply phase, reducing plan informativeness.  Always prefer implicit dependencies via attribute references. 

-----

## Objective 2e: Variables, outputs, complex types, and expressions

### Input variable precedence (lowest to highest)

1. Variable’s `default` argument
1. Environment variables (`TF_VAR_<name>`)
1. `terraform.tfvars` file
1. `terraform.tfvars.json` file
1. `*.auto.tfvars` / `*.auto.tfvars.json` files (lexical order)
1. `-var` and `-var-file` CLI options (highest precedence) 

The `nullable` argument (v1.1+) controls null behavior: when `nullable = true` (default), explicitly passing `null` **overrides** the default. When `nullable = false`, passing `null` causes Terraform to use the default instead.

### Complex type patterns essential for the exam

**Maps of objects** are the workhouse pattern for `for_each`:

```hcl
variable "instances" {
  type = map(object({
    instance_type = string
    ami           = string
    tags          = optional(map(string), {})
  }))
}
```

**Nested complex types** like `map(list(string))` or `list(object({...}))` appear in advanced scenarios. Object-to-map conversion **discards extra attributes** (lossy). List-to-tuple conversion requires **exactly** the right number of elements.  

### For expressions

For expressions produce tuples (with `[]`) or objects (with `{}`): 

```hcl
[for s in var.list : upper(s) if s != ""]           # filtered tuple
{for name, user in var.users : name => user.role}    # object
{for user in var.users : user.role => user.name...}  # grouping mode
```

The **grouping mode** (`...`) collects values into lists per key, avoiding duplicate-key errors. Without it, duplicate keys cause an error. 

### Splat expressions and their limitations

Splat `[*]` works on lists, tuples, and sets but **not directly on maps**.  Since `for_each` resources produce maps, you must use `values(resource.name)[*].id` or a `for` expression instead. For non-list single values, `var.optional_value[*]` produces either a one-element or empty tuple  — useful for conditional `dynamic` blocks.

### Local values

Defined in `locals` blocks (plural), referenced as `local.<NAME>` (singular).  Locals cannot reference themselves or create circular dependencies.  They’re scoped to the declaring module  and are ideal for computed/derived values, flattening nested structures, and DRY patterns. Unlike variables, they cannot be overridden from outside the module.

-----

## Objective 2f: Sensitive data management best practices

The `sensitive = true` flag on variables and outputs **only controls display** — values are redacted in CLI output as `(sensitive value)`. However, **all values including sensitive ones are stored in plaintext in state files**.  This is the fundamental security challenge. Sensitivity propagates through expressions: any expression referencing a sensitive variable is itself treated as sensitive.

**Remote backends with encryption** are the primary mitigation:  HCP Terraform encrypts automatically; S3 backend supports `encrypt = true` with optional KMS keys;  Azure and GCS provide automatic encryption at rest.  The exam expects knowledge of using **HashiCorp Vault** for secrets management via the Vault provider and `vault_generic_secret` data source,  which enables dynamic, short-lived credentials that auto-expire.

**Ephemeral values** (v1.10+) represent a stronger mechanism — values are not persisted in state or plan files at all,  suitable for short-lived tokens.  **Write-only arguments** (v1.11+) allow providers to receive values during apply without storing them.

-----

## Practice exercises designed for each sub-objective

Based on the exam format (refactoring existing code, writing dynamic configurations, debugging type errors), here are practice exercise categories mapped to each objective:

**2a — Validation exercises:**

- Write validation blocks for a `cidr_block` variable using `can(cidrsubnet(...))`, an `environment` variable using `contains()`, and a complex object variable validating that all nested `priority` values are unique using `length(distinct(...))`.
- Create a check block that queries an HTTP endpoint and asserts a 200 status code.
- Add preconditions to an `aws_instance` resource verifying the AMI architecture and postconditions verifying a public DNS hostname was assigned.
- Write a `.tftest.hcl` file with run blocks that test a module with valid and invalid inputs using `expect_failures`.

**2b — Data source exercises:**

- Write an `aws_ami` data source with multiple filters to find the latest Amazon Linux 2 AMI, then use it in an `aws_instance` resource.
- Create an `aws_iam_policy_document` data source with dynamic statements generated from a variable, including principals and conditions.
- Demonstrate when a data source is deferred to apply by adding `depends_on` pointing to a resource with pending changes.

**2c — Function exercises:**

- Use `flatten()` with a nested `for` expression to convert a `map(object({subnets = list(string)}))` into a flat list suitable for `for_each`.
- Write a `templatefile()` call that generates an Nginx configuration using `%{for}` directives.
- Chain `join()`, `sort()`, `distinct()`, and `concat()` to merge and deduplicate two tag lists.
- Use `cidrsubnet()` to calculate 4 subnet CIDRs from a VPC CIDR.

**2d — Meta-argument exercises:**

- Refactor a configuration with 5 nearly-identical `aws_security_group_rule` resources into a single resource using `for_each` with a `map(object({...}))` variable.
- Convert a `count`-based multi-instance configuration to `for_each` without destroying existing resources (using `moved` blocks).
- Write nested dynamic blocks for an `aws_autoscaling_group` with dynamic `tag` blocks from a map variable.
- Add `lifecycle` rules: `prevent_destroy` on an S3 bucket, `ignore_changes` on tags modified externally, and `create_before_destroy` on a launch template.

**2e — Complex type exercises:**

- Define an `object` type variable with `optional()` attributes and nested defaults, then verify behavior when attributes are omitted.
- Write `for` expressions that filter, transform, and group a list of objects. Practice the grouping mode (`...`) syntax.
- Use conditional expressions with `count` to optionally create resources, then safely reference them using `one()` and splat expressions.
- Build a module with typed outputs (including sensitive outputs) and consume them from a parent module.

**2f — Sensitive data exercises:**

- Configure an S3 backend with `encrypt = true` and a KMS key. Mark database credentials as sensitive and verify they’re redacted in plan output.
- Use the Vault provider to retrieve a secret via data source and pass it to an `aws_db_instance` resource.
- Demonstrate sensitivity propagation: create a local that references a sensitive variable and observe that derived values are also marked sensitive.

-----

## Conclusion

Section 2 demands **production-level fluency** with HCL’s type system, meta-arguments, and expression language  — not memorization, but the ability to solve real problems under time pressure. The three areas that exam takers emphasize most are: mastering `for_each` with maps of objects (including chaining between resources), writing dynamic blocks for AWS security groups and IAM policies, and using `for` expressions with `flatten()` to transform nested data structures.  The exam gives you existing, imperfect code and asks you to make it dynamic, DRY, and safe without breaking production state  — a skill that can only be built through hands-on practice. The Mattias Fjellström study guide on Leanpub  and the HashiCorp official tutorials are the most consistently recommended preparation resources by successful candidates.  