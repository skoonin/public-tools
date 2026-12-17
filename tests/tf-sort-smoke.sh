#!/usr/bin/env bash
#
# tf-sort-smoke.sh - Smoke test for tf-sort
#
# Builds test files in a temp directory, runs tf-sort on them, and exits
# non-zero on the first failed check. Requires GNU Awk.
#
set -euo pipefail

TF_SORT="$(cd "$(dirname "$0")/.." && pwd)/tf-sort/tf-sort"
WORK_DIR="$(mktemp -d)"
: > "$WORK_DIR/stderr.log"

# On any failure, including a tf-sort crash that set -e stops on, show its stderr
cleanup() {
    local rc=$?
    if (( rc != 0 )); then
        echo "--- tf-sort stderr ---" >&2
        cat "$WORK_DIR/stderr.log" >&2
    fi
    rm -rf "$WORK_DIR"
}
trap cleanup EXIT
cd "$WORK_DIR"

fail() {
    echo "FAIL: $*" >&2
    exit 1
}

# Top-level block openers must appear in sorted order
assert_sorted() {
    grep '^[a-z]' "$1" > openers.got || fail "$1 has no top-level blocks"
    LC_ALL=C sort -f openers.got > openers.want
    if ! diff openers.got openers.want > /dev/null; then
        fail "$1 blocks not sorted: $(tr '\n' '|' < openers.got)"
    fi
}

# Non-empty lines must be the same before and after, ignoring order
assert_same_lines() {
    grep -v '^$' "$1" | LC_ALL=C sort > lines.before
    grep -v '^$' "$2" | LC_ALL=C sort > lines.after
    if ! diff lines.before lines.after > /dev/null; then
        fail "$2 lines changed, not only reordered"
    fi
}

write_unsorted() {
    cat > "$1" <<'HCL'
variable "b" {}

variable "a" {}
HCL
}

# Case 1: every argument is processed
mkdir d1 d2
write_unsorted d1/main.tf
write_unsorted d2/main.tf
"$TF_SORT" d1 d2 2>> stderr.log
assert_sorted d1/main.tf
assert_sorted d2/main.tf
echo "ok: multiple arguments"

# Case 2: language, ephemeral, and action blocks sort as their own blocks.
# A nested block named language stays inside its resource.
mkdir blocks
cat > blocks/main.tf <<'HCL'
resource "zzz" "a" {
  x = 1
  language {
    code = "en"
  }
  settings {
    language {
      code = "en"
    }
  }
}

language {
  compatible_with {
    opentofu = ">= 1.12"
  }
}

ephemeral "random_password" "db" {
  length = 16
}

action "aws_lambda_invoke" "run" {
  config {
    function_name = "f"
  }
}

terraform {
  required_version = ">= 1.0"
}

resource "aaa" "b" {
  y = 2
}
HCL
cp blocks/main.tf blocks.orig
"$TF_SORT" blocks 2>> stderr.log
assert_sorted blocks/main.tf
assert_same_lines blocks.orig blocks/main.tf
awk '/^resource "zzz"/,/^}/' blocks.orig > zzz.want
awk '/^resource "zzz"/,/^}/' blocks/main.tf > zzz.got
diff zzz.want zzz.got > /dev/null || fail "nested language block moved out of resource \"zzz\""
echo "ok: language, ephemeral, action blocks"

# Case 3: .tofu files are processed, in directory and file mode
mkdir tofu
write_unsorted tofu/main.tofu
write_unsorted extra.tofu
dry_out="$("$TF_SORT" --dry-run tofu extra.tofu 2>> stderr.log)"
grep -qx 'tofu/main.tofu' <<< "$dry_out" || fail "--dry-run does not list tofu/main.tofu"
grep -qx 'extra.tofu' <<< "$dry_out" || fail "--dry-run does not list extra.tofu"
"$TF_SORT" tofu extra.tofu 2>> stderr.log
assert_sorted tofu/main.tofu
assert_sorted extra.tofu
[[ -f tofu/main.tofu.bak ]] || fail "tofu/main.tofu.bak not created"
echo "ok: .tofu files"

# Case 4: directories named like .tf or .tofu files are not processed
mkdir -p decoy/x.tf decoy/y.tofu
write_unsorted decoy/real.tf
dry_out="$("$TF_SORT" --dry-run decoy 2>> stderr.log)"
grep -qx 'decoy/real.tf' <<< "$dry_out" || fail "--dry-run does not list decoy/real.tf"
if grep -qE '(x\.tf|y\.tofu)$' <<< "$dry_out"; then
    fail "--dry-run lists a directory: $dry_out"
fi
"$TF_SORT" decoy 2>> stderr.log
[[ -d decoy/x.tf && -d decoy/y.tofu ]] || fail "decoy directory was replaced by a file"
assert_sorted decoy/real.tf
echo "ok: directories named x.tf and y.tofu"

# Case 5: block state does not carry over from one file to the next
mkdir leak
printf 'variable "m" {}\n' > leak/first.tf
printf '# header\n\nvariable "z" {}\n\nvariable "m" {}\n\nvariable "a" {}\n' > leak/second.tf
cp leak/second.tf leak.orig
"$TF_SORT" leak/first.tf leak/second.tf 2>> stderr.log
assert_sorted leak/second.tf
assert_same_lines leak.orig leak/second.tf
echo "ok: no state carried between files"

# Case 6: an empty file is skipped without hanging or writing a backup
mkdir empty
: > empty/e.tf
"$TF_SORT" empty/e.tf 2>> stderr.log
[[ ! -e empty/e.tf.bak ]] || fail "empty file should not get a backup"
[[ ! -s empty/e.tf ]] || fail "empty file was modified"
echo "ok: empty file skipped"

# Case 7: a path containing spaces is handled and backed up
mkdir "space dir"
printf 'variable "b" {}\nvariable "a" {}\n' > "space dir/main.tf"
"$TF_SORT" "space dir/main.tf" 2>> stderr.log
assert_sorted "space dir/main.tf"
[[ -f "space dir/main.tf.bak" ]] || fail "backup missing for path with spaces"
echo "ok: paths with spaces"

# Case 8: a comment before a block moves with the block and no blank line is added
mkdir comments
cat > comments/main.tf <<'HCL'
variable "b" {}

# note for a
variable "a" {}
HCL
"$TF_SORT" comments/main.tf 2>> stderr.log
assert_sorted comments/main.tf
grep -q '^# note for a$' comments/main.tf || fail "comment text lost"
awk 'prev ~ /^# note for a$/ && $0 ~ /^variable "a"/ { found=1 } { prev=$0 } END { exit !found }' comments/main.tf ||
    fail "comment did not move with its block"
[[ "$(tail -c 1 comments/main.tf | od -An -c | tr -d ' ')" == '\n' ]] || fail "file does not end with one newline"
[[ "$(tail -c 2 comments/main.tf | od -An -c | tr -d ' ')" != '\n\n' ]] || fail "unexpected trailing blank line"
echo "ok: comments stay with their block"

# Case 9: two blocks with the same key (provider aliases) are both kept
mkdir dupes
cat > dupes/main.tf <<'HCL'
provider "aws" {
  region = "us-east-1"
}

provider "aws" {
  alias  = "west"
  region = "us-west-2"
}

variable "a" {}
HCL
cp dupes/main.tf dupes.orig
"$TF_SORT" dupes/main.tf 2>> stderr.log
assert_same_lines dupes.orig dupes/main.tf
[[ "$(grep -c '^provider "aws"' dupes/main.tf)" == 2 ]] || fail "duplicate provider block lost"
echo "ok: duplicate-key blocks kept"

# Case 10: a heredoc with a column-0 brace and a "}" string stay inside their blocks
mkdir heredoc
cat > heredoc/main.tf <<'HCL'
resource "aws_iam_policy" "b" {
  policy = <<EOT
{
  "Version": "2012-10-17"
}
EOT
}

variable "c" {
  default = "}"
}

resource "aws_iam_policy" "a" {
  name = "a"
}
HCL
cp heredoc/main.tf heredoc.orig
"$TF_SORT" heredoc/main.tf 2>> stderr.log
assert_same_lines heredoc.orig heredoc/main.tf
awk '/^resource "aws_iam_policy" "b"/,/^EOT$/' heredoc.orig > heredoc.want
awk '/^resource "aws_iam_policy" "b"/,/^EOT$/' heredoc/main.tf > heredoc.got
diff heredoc.want heredoc.got > /dev/null || fail "heredoc content split from its block"
grep -A1 '^EOT$' heredoc/main.tf | grep -qx '}' || fail "heredoc block lost its closing brace"
grep -A1 'default = "}"' heredoc/main.tf | grep -qx '}' || fail "string brace ended a block early"
echo "ok: heredocs and string braces"

# Case 11: indented top-level lines are all kept
mkdir indented
printf '  variable "b" {}\n  variable "a" {}\n' > indented/main.tf
cp indented/main.tf indented.orig
"$TF_SORT" indented/main.tf 2>> stderr.log
assert_same_lines indented.orig indented/main.tf
echo "ok: indented blocks"

# Case 11b: a check block with a nested data source and a heredoc holding HCL stay whole
mkdir nested
cat > nested/main.tf <<'HCL'
resource "local_file" "z" {
  content = <<-EOT
    terraform {
      required_version = ">= 1.0"
    }
  EOT
}

check "health" {
  data "http" "site" {
    url = "https://example.com"
  }

  assert {
    condition     = data.http.site.status_code == 200
    error_message = "down"
  }
}

data "aws_caller_identity" "current" {}
HCL
cp nested/main.tf nested.orig
"$TF_SORT" nested/main.tf 2>> stderr.log
assert_same_lines nested.orig nested/main.tf
awk '/^check "health"/,/^}/' nested.orig > check.want
awk '/^check "health"/,/^}/' nested/main.tf > check.got
diff check.want check.got > /dev/null || fail "check block with nested data was split"
awk '/^resource "local_file" "z"/,/^}/' nested.orig > heredoc_hcl.want
awk '/^resource "local_file" "z"/,/^}/' nested/main.tf > heredoc_hcl.got
diff heredoc_hcl.want heredoc_hcl.got > /dev/null || fail "heredoc holding HCL was split"
assert_sorted nested/main.tf
echo "ok: nested data in check and HCL in heredoc"

# Case 11c: a plain <<EOT heredoc with HCL at column 0 is copied unchanged
mkdir plainheredoc
cat > plainheredoc/main.tf <<'HCL'
resource "local_file" "z" {
  content = <<EOT
module "net" {
  source = "./net"
}

terraform {
  required_version = ">= 1.0"
}
EOT
}

output "a" {
  value = 1
}
HCL
cp plainheredoc/main.tf plainheredoc.orig
"$TF_SORT" plainheredoc/main.tf 2>> stderr.log
awk '/^resource "local_file" "z"/,/^EOT$/' plainheredoc.orig > plain.want
awk '/^resource "local_file" "z"/,/^EOT$/' plainheredoc/main.tf > plain.got
diff plain.want plain.got > /dev/null || fail "plain heredoc content changed or split"
grep -A1 '^EOT$' plainheredoc/main.tf | grep -qx '}' || fail "plain heredoc block lost its closing brace"
[[ "$(head -n 1 plainheredoc/main.tf)" == 'output "a" {' ]] || fail "blocks around a plain heredoc not sorted"
echo "ok: plain heredoc with column-0 HCL"

# Case 11d: dashed, ternary, => and own-line heredocs are tracked, and << in a trailing comment is not a heredoc
mkdir dashheredoc
cat > dashheredoc/main.tf <<'HCL'
resource "local_file" "z" {
  count   = 1 # see <<NEVER
  name    = "a" # maps a => <<NEVER
  label   = "b" // note: <<NEVER
  url     = "http://x#y" == "z" ? <<-TERN
module "ternary" {
}
  TERN
  content = <<END-OF-DOC
module "net" {
  source = "./net"
}
END-OF-DOC
  docs = { for k in ["a"] : k => <<-EOT
module "arrow" {
}
    EOT
  }
  parts = [
    <<EOT
module "ownline" {
}
EOT
  ]
}

variable "b" {}

variable "a" {}
HCL
cp dashheredoc/main.tf dashheredoc.orig
"$TF_SORT" dashheredoc/main.tf 2>> stderr.log
awk 'NF == 0 {exit} {print}' dashheredoc.orig > dash.want
awk 'NF == 0 {exit} {print}' dashheredoc/main.tf > dash.got
diff dash.want dash.got > /dev/null || fail "heredoc content changed or split"
[[ "$(grep -E '^(resource|variable) ' dashheredoc/main.tf | tr '\n' '|')" == 'resource "local_file" "z" {|variable "a" {}|variable "b" {}|' ]] ||
    fail "blocks around heredocs not sorted"
echo "ok: dashed, ternary, => and own-line heredocs, heredoc text in a trailing comment"

# Case 12: a multi-line /* */ comment and a file header stay intact
mkdir blockcomment
cat > blockcomment/main.tf <<'HCL'
# Copyright header

variable "b" {}

/*
 * multi-line note for a
 */
variable "a" {}
HCL
"$TF_SORT" blockcomment/main.tf 2>> stderr.log
[[ "$(head -n 1 blockcomment/main.tf)" == "# Copyright header" ]] || fail "file header moved"
awk '/^\/\*$/ {start=NR} /^variable "a"/ {if (start && NR == start + 3) ok=1} END {exit !ok}' blockcomment/main.tf ||
    fail "block comment did not stay whole above its block"
echo "ok: block comments and header"

# Case 13: the backup is byte-identical to the original
mkdir backup
printf 'variable "b" {}\nvariable "a" {}' > backup/main.tf
cp backup/main.tf backup.orig
"$TF_SORT" backup/main.tf 2>> stderr.log
cmp -s backup.orig backup/main.tf.bak || fail "backup differs from the original"
echo "ok: byte-identical backup"

# Case 14: an invalid path exits non-zero
if "$TF_SORT" "no such dir/x.tf" 2>> stderr.log; then
    fail "an invalid path should exit non-zero"
fi
echo "ok: invalid path exits non-zero"

echo "All tf-sort smoke tests passed"
