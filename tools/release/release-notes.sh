#!/usr/bin/env bash
# Prints the CHANGELOG.md section for one version, without its heading.
# Usage: tools/release/release-notes.sh X.Y.Z
set -euo pipefail
cd "$(dirname "$0")/../.."
v="${1:?usage: release-notes.sh X.Y.Z}"
notes=$(awk -v v="$v" '
  $0 ~ "^## \\[" v "\\]" { on = 1; next }
  on && /^## \[/ { exit }
  on && /^\[[^]]+\]: / { exit }
  on { print }
' CHANGELOG.md | sed -e '/./,$!d' | sed -e ':a' -e '/^\n*$/{$d;N;ba' -e '}')
[ -n "$notes" ] || { echo "CHANGELOG.md has no section for $v" >&2; exit 1; }
printf '%s\n' "$notes"
