# ktx

Fuzzy search and switch Kubernetes contexts and namespaces. Displays a numbered menu when multiple contexts match.

Outside a [kubie](https://github.com/kubie-org/kubie) shell, ktx switches the global context in your kubeconfig. Inside a kubie shell, it switches only that shell's context.

## Usage

```
ktx [SEARCH] [FILTER] [-n NAMESPACE] [-s]
```

## Arguments

| Argument | Description |
|----------|-------------|
| `SEARCH` | Search term to match context names |
| `FILTER` | Optional second term to narrow matches |

## Options

| Flag | Description |
|------|-------------|
| `-n NAMESPACE` | Switch to this namespace after selecting context |
| `-s` | Spawn a kubie shell in the selected context |

## Examples

```bash
# Switch to a context matching "prod"
ktx prod

# Narrow down with a second filter
ktx prod us-east

# Switch context and set namespace
ktx staging -n my-namespace

# Open a kubie shell in the selected context
ktx -s prod
```

## Notes

- If one context matches, switches immediately
- If multiple contexts match, shows a numbered menu for selection
- Context names come from `kubie ctx`, so every context is searchable even inside a kubie shell

## Requirements

- `kubectl` and `kubie` installed and in PATH
