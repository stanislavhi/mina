#!/usr/bin/env bash
# Checks that every version marker agrees.
# Usage: tools/release/check-version.sh [X.Y.Z]   (default: the version stamped in prompt/MINA.md)
set -euo pipefail
cd "$(dirname "$0")/../.."

stamp() { sed -n '1s/^<!-- mina v\([0-9][0-9.]*\) -->$/\1/p' "$1"; }

want="${1:-$(stamp prompt/MINA.md)}"
[ -n "$want" ] || { echo "prompt/MINA.md: first line must be '<!-- mina vX.Y.Z -->'" >&2; exit 1; }
fail=0
check() { if [ "$2" != "$want" ]; then echo "$1: found '${2:-nothing}', expected '$want'" >&2; fail=1; fi; }

check "prompt/MINA.md stamp" "$(stamp prompt/MINA.md)"
check "mina-agent.md stamp" "$(awk 'f>=2{print; exit} /^---$/{f++}' adapters/claude-code/mina-agent.md | sed -n 's/^<!-- mina v\([0-9][0-9.]*\) -->$/\1/p')"
check "tools/mina-check/package.json" "$(node -p 'require("./tools/mina-check/package.json").version')"
grep -q "^## \[$want\] - [0-9]\{4\}-[0-9]\{2\}-[0-9]\{2\}$" CHANGELOG.md || { echo "CHANGELOG.md: no '## [$want] - YYYY-MM-DD' heading" >&2; fail=1; }

[ "$fail" -eq 0 ] && echo "version $want: all markers agree"
exit "$fail"
