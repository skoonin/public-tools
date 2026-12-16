# gh-pr-rerun

List the jobs on a pull request's latest commit and their status, or re-run failed jobs.

## Usage

```
gh-pr-rerun [-f | -j JOB]... PR_URL
```

## Options

| Option | Description |
|--------|-------------|
| `-f`, `--failed` | Re-run all failed jobs (failure, timed out, cancelled, startup failure) |
| `-j`, `--job JOB` | Re-run a job by exact name or ID; repeatable |
| `-h`, `--help` | Show help |

With no options, jobs and their status are listed. `--failed` and `--job` cannot be combined.

## Examples

```bash
gh-pr-rerun https://github.com/my-org/my-repo/pull/123
gh-pr-rerun --failed https://github.com/my-org/my-repo/pull/123
gh-pr-rerun -j 'Test (macos-latest)' -j Lint https://github.com/my-org/my-repo/pull/123
```

## Notes

- `--failed` makes one re-run request per workflow run that has failed jobs. GitHub also re-runs the jobs that depend on them.
- Checks that are not GitHub Actions jobs (external CI) are listed but cannot be re-run.
- GitHub rejects a re-run while the workflow run is still in progress; the error is reported and the exit code is non-zero.

## Requirements

- `gh` (GitHub CLI) 2.48.0 or newer, authenticated with write access to the repository
- `jq`
