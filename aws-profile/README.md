# aws-profile

Fuzzy search AWS profiles and select a region. Displays a numbered menu when multiple profiles or regions match.

The selection is saved to a state file. A prompt hook in your shell loads that file and exports `AWS_PROFILE` and `AWS_REGION`, so every open shell switches at its next prompt.

## Usage

```
aws-profile [SEARCH] [FILTER] [-r REGION]
```

## Arguments

| Argument | Description |
|----------|-------------|
| `SEARCH` | Search term to match profile names. Omit it with `-r` to change only the region |
| `FILTER` | Optional second term to narrow matches |

## Options

| Flag | Description |
|------|-------------|
| `-r REGION` | Region or geo to select, e.g. `us-east-2` or `eu` |
| `-h`, `--help` | Show help |

## Examples

```bash
# Switch to a profile matching "prod"
aws-profile prod

# Narrow down with a second filter
aws-profile prod readonly

# Pick a profile, then pick one of the EU regions
aws-profile prod admin -r eu

# Change only the region
aws-profile -r ap-southeast-1
```

## Region list

Set `AWS_PROFILE_REGIONS` to limit `-r` to known regions. Each entry is `geo:region`, separated by spaces:

```bash
export AWS_PROFILE_REGIONS="us:us-east-2 us:us-west-2 eu:eu-central-1 eu:eu-west-1"
```

- A geo name (`eu`) matches all regions in that geo
- Any other value matches regions that contain it (`ap-southeast` matches every `ap-southeast-*` entry)
- A region that is not in the list is rejected
- When `AWS_PROFILE_REGIONS` is not set, the value of `-r` is used as-is

## Shell hook

The script cannot change variables in the shell that runs it. Add this hook to `~/.bash_profile` before any tool that must stay last in `PROMPT_COMMAND` (such as atuin):

```bash
_aws_profile_load() {
  local state_file="${XDG_CONFIG_HOME:-$HOME/.config}/aws-profile/current" line state=""
  [[ -r "$state_file" ]] || return 0
  while IFS= read -r line; do
    state+="$line"$'\n'
  done <"$state_file"
  [[ "$state" == "${_AWS_PROFILE_LAST:-}" ]] && return 0
  _AWS_PROFILE_LAST="$state"
  while IFS= read -r line; do
    case "$line" in
      AWS_PROFILE=?*|AWS_REGION=?*) export "$line" ;;
    esac
  done <<<"$state"
}
[[ "$PROMPT_COMMAND" == *_aws_profile_load* ]] || PROMPT_COMMAND="_aws_profile_load${PROMPT_COMMAND:+;$PROMPT_COMMAND}"
```

For zsh, add `precmd_functions+=(_aws_profile_load)` instead of the `PROMPT_COMMAND` line.

## Notes

- State file: `${XDG_CONFIG_HOME:-~/.config}/aws-profile/current`
- The hook exports only when the state file changes, so a manual `export AWS_PROFILE=...` stays in effect until the next `aws-profile` run
- New shells start on the last saved selection
- A region-only run keeps the saved profile
- Values the saved selection lacks come from the shell's `AWS_PROFILE` and `AWS_REGION`, and are saved along with the new choice
- Without `AWS_PROFILE_REGIONS`, `-r` accepts any region name made of letters, digits, `-` and `_`

## Requirements

- `aws` (AWS CLI v2)
