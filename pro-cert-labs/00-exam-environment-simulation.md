# Terraform Pro Exam Environment Simulation

This prep sheet is aligned to HashiCorp orientation guidance:
- pre-provisioned Linux environment
- terminal-based Linux skills expected
- practical labs + multiple choice
- no external search engines during exam

## What We Can Confirm

- You should expect to execute commands in a Linux terminal.
- You should expect to edit Terraform files during lab tasks.
- HashiCorp explicitly expects Linux skills including listing/editing files, navigating filesystem, changing permissions, and creating files/folders.
- Official public text does not explicitly guarantee a specific editor binary by name.

## Vim Rumor: How to Treat It

- Assume editor behavior may differ from your daily setup.
- Practice terminal-first workflows.
- Learn minimal `vim` commands as a backup so you are never blocked.
- Keep fallback habits (`cat`, `sed`, `tee`) for small edits.

## Linux Commands You Should Know Cold

### Navigation and file discovery

- `pwd`
- `ls -la`
- `cd <dir>`
- `find . -maxdepth 3 -type f`
- `tree -L 2` (if available)

### Read and inspect files

- `cat <file>`
- `less <file>`
- `head -n 20 <file>`
- `tail -n 20 <file>`
- `grep -n "pattern" <file>`

### Create and modify files/folders

- `mkdir -p path/to/dir`
- `touch file.tf`
- `cp src dst`
- `mv old new`
- `rm -f file` and `rm -rf dir` (use carefully)

### Permissions and execution

- `chmod +x script.sh`
- `chmod 600 sensitive.file`
- `ls -l`

### Shell productivity

- command history: `history`
- command repeat/search: up-arrow, `Ctrl-r`
- command chaining: `&&`
- pipes and redirects: `|`, `>`, `>>`

### Terraform execution essentials

- `terraform init`
- `terraform plan -out=tfplan`
- `terraform apply tfplan`
- `terraform destroy`
- `terraform validate`
- `terraform fmt -recursive`
- `terraform show tfplan`
- `terraform state list`

## Minimal Vim Survival Pack

If dropped into `vim`, memorize only this:

- Open file: `vim main.tf`
- Enter insert mode: `i`
- Save and quit: `Esc` then `:wq`
- Quit without save: `Esc` then `:q!`
- Save only: `Esc` then `:w`
- Search: `/pattern` then `n`
- Delete line: `dd`
- Undo: `u`
- Redo: `Ctrl-r`
- Copy/paste line: `yy` then `p`

## 30-Minute Exam Simulation Drill

1. Start in terminal and do not use GUI shortcuts.
2. Navigate to `infra/` and inspect key Terraform files.
3. Add one local value and one output.
4. Run `terraform fmt`, `terraform validate`, `terraform plan`.
5. Introduce a syntax error intentionally, diagnose, fix, re-run.
6. Use only terminal + editor commands.
7. Write a 5-line summary of what changed.

## Pass Criteria

- You can navigate and edit without searching the web.
- You can run full Terraform lifecycle commands reliably.
- You can recover from an editor/tooling surprise quickly.
