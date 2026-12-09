#!/usr/bin/env bash
#
# brew-safe-update-smoke.sh - Smoke test for brew-safe-update
#
# Feeds fixture 'brew outdated --json=v2' output through --from-json and checks
# which packages each mode upgrades and holds back. Needs jq.
#
set -euo pipefail

SCRIPT="$(cd "$(dirname "$0")/.." && pwd)/brew-safe-update/brew-safe-update"
WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT

fail() {
    echo "FAIL: $*" >&2
    exit 1
}

cat >"$WORK_DIR/outdated.json" <<'EOF'
{
  "formulae": [
    {"name": "bigjump", "installed_versions": ["1.4.2"], "current_version": "2.0.0", "pinned": false},
    {"name": "patchy", "installed_versions": ["3.1.0"], "current_version": "3.1.1_1", "pinned": false},
    {"name": "dated", "installed_versions": ["2026.01.02"], "current_version": "2026.03.01", "pinned": false},
    {"name": "held", "installed_versions": ["1.0.0"], "current_version": "9.0.0", "pinned": true},
    {"name": "compactdate", "installed_versions": ["20261022"], "current_version": "20261122", "pinned": false},
    {"name": "yeardate", "installed_versions": ["1999.12.01"], "current_version": "2000.01.01", "pinned": false},
    {"name": "headonly", "installed_versions": ["HEAD-abc"], "current_version": "HEAD-def", "pinned": false}
  ],
  "casks": [
    {"name": "caskmajor", "installed_versions": ["5.2,100"], "current_version": "6.0,200", "pinned": false},
    {"name": "caskminor", "installed_versions": ["5.2,100"], "current_version": "5.3,101", "pinned": false}
  ]
}
EOF
echo '{"formulae": [], "casks": []}' >"$WORK_DIR/empty.json"

run() { "$SCRIPT" "$@" --from-json "$WORK_DIR/outdated.json"; }

# Only the 'Upgrading' line, so names in the held-back table do not match the assertions
upgrading_line() { grep '^Upgrading' <<<"$1" || true; }

minor_out=$(run --minor)
upgrading=$(upgrading_line "$minor_out")
for name in patchy dated compactdate yeardate headonly caskminor; do
    [[ "$upgrading" == *"$name"* ]] || fail "--minor should upgrade $name: $upgrading"
done
for name in bigjump caskmajor held; do
    [[ "$upgrading" != *"$name"* ]] || fail "--minor should not upgrade $name: $upgrading"
done
[[ "$minor_out" == *"Held back (major)"* && "$minor_out" == *"bigjump"* && "$minor_out" == *"caskmajor"* ]] ||
    fail "--minor should list bigjump and caskmajor as held back"

major_out=$(run --major)
upgrading=$(upgrading_line "$major_out")
[[ "$upgrading" == *"bigjump"* && "$upgrading" == *"caskmajor"* ]] || fail "--major should upgrade the majors: $upgrading"
for name in patchy dated headonly caskminor held; do
    [[ "$upgrading" != *"$name"* ]] || fail "--major should not upgrade $name: $upgrading"
done

all_out=$(run --all)
upgrading=$(upgrading_line "$all_out")
for name in bigjump patchy dated headonly caskmajor caskminor; do
    [[ "$upgrading" == *"$name"* ]] || fail "--all should upgrade $name: $upgrading"
done
[[ "$upgrading" != *"held"* ]] || fail "--all should skip the pinned package: $upgrading"

default_out=$(run)
[[ "$(upgrading_line "$default_out")" == "$(upgrading_line "$minor_out")" ]] || fail "default mode should equal --minor"

empty_out=$("$SCRIPT" --from-json "$WORK_DIR/empty.json")
[[ "$empty_out" == *"Nothing to upgrade"* && "$empty_out" != *"Held back"* ]] || fail "empty list: $empty_out"

"$SCRIPT" --bogus >/dev/null 2>&1 && fail "an invalid option should exit non-zero"
"$SCRIPT" --from-json >/dev/null 2>&1 && fail "--from-json without a file should exit non-zero"

# Real run against a stub brew that records its arguments
mkdir "$WORK_DIR/bin"
cat >"$WORK_DIR/bin/brew" <<EOF
#!/usr/bin/env bash
echo "\$*" >>"$WORK_DIR/brew-calls.log"
[[ "\$1" == "outdated" ]] && cat "\$BREW_STUB_JSON"
exit 0
EOF
chmod +x "$WORK_DIR/bin/brew"

BREW_STUB_JSON="$WORK_DIR/outdated.json" PATH="$WORK_DIR/bin:$PATH" "$SCRIPT" >/dev/null
upgrade_call=$(grep '^upgrade ' "$WORK_DIR/brew-calls.log") || fail "a real run should call brew upgrade"
[[ "$upgrade_call" == *"patchy"* && "$upgrade_call" != *"bigjump"* ]] || fail "real run upgraded the wrong set: $upgrade_call"

: >"$WORK_DIR/brew-calls.log"
BREW_STUB_JSON="$WORK_DIR/empty.json" PATH="$WORK_DIR/bin:$PATH" "$SCRIPT" >/dev/null
! grep -q '^upgrade' "$WORK_DIR/brew-calls.log" || fail "an empty list must not call brew upgrade (a bare upgrade upgrades everything)"

echo "PASS: brew-safe-update smoke test"
