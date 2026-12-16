# public-tools

[![CI](https://github.com/skoonin/public-tools/actions/workflows/ci.yaml/badge.svg)](https://github.com/skoonin/public-tools/actions/workflows/ci.yaml)

A collection of CLI tools I've written for myself that have been useful. Yes, there was help from the robots here, mostly Claude.

## Tools

| Tool | Description | Language | Version | Released |
|------|-------------|----------|---------|----------|
| [`asm`](asm/README.md) | AWS Secrets Manager CLI (get, create, update, delete, search secrets).<br>Supports key/value pairs, files, TLS certs, and binary data. | Python | v1.0.0 | 2026-02-18 |
| [`aws-profile`](aws-profile/README.md) | Fuzzy search AWS profiles and select a region.<br>Numbered menu when multiple matches; optionally limits regions to an allowed list.<br>Saves the selection for a shell prompt hook to export. | Bash | untagged | 2026-09-29 |
| [`aws-secret-replication-check`](aws-secret-replication-check/README.md) | Check Secrets Manager replication status.<br>Lists all secrets in a region with their cross-region replication state. | Python | v1.0.0 | 2026-02-18 |
| [`brew-python`](brew-python/) | Manage Homebrew Python symlinks.<br>Lists available versions, shows current status, switches between installed versions. | Bash | v1.0.0 | 2026-02-18 |
| [`brew-safe-update`](brew-safe-update/) | Upgrade Homebrew packages by version tier.<br>Upgrades non-major bumps by default and lists held-back majors; `--major` and `--all` change the tier.<br>Skips pinned packages and resets Python with `brew-python` afterwards. | Bash | untagged | 2026-12-09 |
| [`ec2-search`](ec2-search/) | Search and display EC2 instances across regions and profiles.<br>Displays Profile, Instance ID, Type, AZ, State, and tags.<br>Supports multiple AWS profiles and custom tag filtering. | Python | v1.0.0 | 2026-02-18 |
| [`ec2-state`](ec2-state/README.md) | Manage EC2 instance state (get status, stop, start, terminate).<br>Auto-discovers region across all AWS regions. | Python | v1.0.0 | 2026-02-18 |
| [`fcd`](fcd/) | Fuzzy directory finder (interactive cd).<br>Searches directories by name with interactive selection.<br>Configurable exclusions and depth control. | Bash | v1.0.0 | 2026-02-18 |
| [`gh-cleanup-runners`](gh-cleanup-runners/) | Clean up GitHub Actions self-hosted runners.<br>Identifies and removes offline runners at org or repo level. | Bash | v1.0.0 | 2026-02-18 |
| [`gh-pr-rerun`](gh-pr-rerun/README.md) | List a PR's jobs and their status, or re-run them.<br>Re-runs all failed jobs with `--failed`, or specific jobs by name or ID with `--job`. | Bash | untagged | 2026-10-22 |
| [`gh-runner-audit`](gh-runner-audit/README.md) | Audit GitHub Actions runner usage across an org.<br>Lists repos with workflow status, runner groups, and runner counts. | Python | v1.0.0 | 2026-02-18 |
| [`gh-search`](gh-search/) | Search repos in GitHub or a specific organization for a string.<br>Displays matching repos with option to clone and open in VS Code. | Python | v1.0.0 | 2026-02-18 |
| [`git-audit`](git-audit/README.md) | Generate audit report of GitHub PRs and direct commits with filtering.<br>Reports filtered by date, file patterns, PR titles, and ticket numbers.<br>Outputs as list or CSV. | Python | v1.0.0 | 2026-02-18 |
| [`git-cleanup`](git-cleanup/) | Manage branches and GitHub Actions runs.<br>Delete merged branches, clear workflow runs, and bulk cleanup. | Python | v1.0.0 | 2026-02-18 |
| [`git-copy-branch`](git-copy-branch/) | Copy file changes between git branches.<br>Copies modified/added/deleted files from origin to destination branch.<br>Auto-commits deleted files. | Python | v1.0.0 | 2026-02-18 |
| [`git-force-quit-job`](git-force-quit-job/README.md) | Force-cancel a stuck GitHub Actions run.<br>Parses the run URL and issues a force-cancel via `gh api`. | Bash | v1.0.0 | 2026-02-18 |
| [`git-update-branches`](git-update-branches/) | Batch update git repositories.<br>Iterates through a directory of repos and updates the default branch.<br>Preserves state (stash, current branch) and restores after update. | Bash | v1.0.1 | 2026-02-18 |
| [`github-delete-pr-comments`](github-delete-pr-comments/README.md) | Delete all comments on a GitHub pull request.<br>Removes comments by PR URL.<br>Reads the token from `GITHUB_TOKEN`, `gh`, or `~/.git-credentials`. | Python | v1.0.0 | 2026-02-18 |
| [`k8s-label-search`](k8s-label-search/) | Search Kubernetes resources by labels and annotations.<br>Match by key, value, or key=value across multiple clusters.<br>Supports JSON and matrix output formats. | Python | v1.0.0 | 2026-02-18 |
| [`ktail`](ktail/README.md) | Tail Kubernetes logs with filtering and multi-pod support.<br>Streams logs from all matching pods simultaneously.<br>Supports colored output, JSON format, and include/exclude regex. | Bash | v1.0.0 | 2026-02-18 |
| [`ktx`](ktx/README.md) | Fuzzy search and switch Kubernetes contexts.<br>Numbered menu when multiple contexts match; optionally switches namespace.<br>Kubie-aware: switches the current kubie shell or spawns a new one with `-s`. | Bash | v1.0.0 | 2026-09-29 |
| [`merge-yaml`](merge-yaml/README.md) | Deep-merge two YAML files.<br>Second file's values override the first.<br>Optionally annotates changed lines with a comment. | Python | v1.0.0 | 2026-02-18 |
| [`open-github-repo`](open-github-repo/README.md) | Search and open a GitHub repository in browser.<br>Opens current repo without arguments; supports org-scoped search. | Python | v1.0.0 | 2026-02-18 |
| [`sort-manifests`](sort-manifests/README.md) | Sort Kubernetes manifests by kind and name.<br>Sorts multi-document YAML and writes output with a `-sorted` suffix. | Python | v1.0.0 | 2026-02-18 |
| [`sort-yaml-key`](sort-yaml-key/README.md) | Sort a YAML file by a specified key.<br>Reorders each block so the sort key appears first. | Python | v1.0.0 | 2026-02-18 |
| [`testpod`](testpod/README.md) | Deploy or delete a netshoot debug pod in Kubernetes.<br>Creates a `nicolaka/netshoot` pod with optional interactive shell.<br>Supports easy cleanup with `-d` flag. | Python | v1.0.0 | 2026-02-18 |
| [`tf-sort`](tf-sort/) | Sort Terraform resource definitions alphabetically.<br>Organizes Terraform and OpenTofu (`.tofu`) files for better readability and git diffs.<br>Preserves comments and formatting. | Bash | v1.1.0 | 2026-09-24 |
| [`tfdel`](tfdel/README.md) | Delete `.terraform` directories and lock files.<br>Recursively removes Terraform and OpenTofu caches and reports disk space reclaimed. | Python | v1.0.0 | 2026-02-18 |
| [`tfplan-all`](tfplan-all/README.md) | Run terraform (or tofu) init+plan on all subdirectories containing .tf (or .tofu) files.<br>Parallel execution with filtering, output saving, and graceful cancellation. | Python | v1.1.0 | 2026-09-24 |

## Installation

### Quick Start

```bash
make install      # Check prerequisites, including pipx
make link         # Symlink tools to ~/.local/bin
```

Ensure `~/.local/bin` is in your PATH, or specify a different location:

```bash
make link INSTALL_DIR=~/bin
```

### Requirements

**Python**: 3.10 or later (for type hints and modern syntax)

**CLI tools** (`make check-deps` verifies only `git` and `gh`):
- `git` - Required for most tools
- `gh` (GitHub CLI) - Required for git-cleanup, git-audit, gh-cleanup-runners, gh-pr-rerun, gh-runner-audit, gh-search, git-force-quit-job, open-github-repo, github-delete-pr-comments
- `aws` (AWS CLI) - Required for ec2-search, ec2-state, asm, aws-profile, aws-secret-replication-check
- `kubectl` - Required for k8s-label-search, ktail, ktx, testpod
- `kubie` - Required for ktx
- `terraform` or `tofu` (OpenTofu) - Required for tfplan-all
- `jq` - Required for gh-cleanup-runners, gh-pr-rerun, brew-safe-update, ktail (`-o json`)
- `code` (VS Code CLI) - Optional, for gh-search `--edit`

**pipx** 1.4.2 or newer is required (`brew install pipx && pipx ensurepath`). Python tools with third-party packages run through `pipx run` and install those packages on first use. To use a venv instead, run `pip install -r requirements.txt` and start a tool with `python3 <tool>`. Python 3.10 or newer is required.

**Python packages**:
- `typer` - CLI framework
- `GitPython` - Git operations for git-copy-branch, git-audit
- `tabulate` - Table formatting
- `requests` - HTTP client for gh-search, github-delete-pr-comments
- `boto3` - AWS SDK for asm, aws-secret-replication-check
- `PyYAML` - YAML parsing for merge-yaml, sort-manifests, sort-yaml-key
- `PyGithub` - GitHub API for open-github-repo

Run `make check-deps` to verify required CLI tools are installed.

### Uninstall

```bash
make unlink       # Remove symlinks
make uninstall    # Remove pre-commit installed by install-dev
```

## Development

```bash
make install-dev  # Check prerequisites + install pre-commit hooks
make lint         # Run all linters
make clean        # Clean caches and bytecode
```

## Releases

Each tool is versioned independently using tags in the format `<tool-name>/v<version>`.

To release a new version of a tool:

```bash
git tag brew-python/v1.0.0
git push origin brew-python/v1.0.0
```

This triggers a GitHub release with the tool files attached.
