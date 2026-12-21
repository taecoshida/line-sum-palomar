#!/usr/bin/env bash
set -euo pipefail
: "${LEAN:?absolute Lean 4.37.1 executable}"
: "${MATHLIB:?matching built Mathlib checkout}"
here="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cp "$here"/*.lean "$work/"
export LEAN_PATH="$work:$MATHLIB/.lake/build/lib/lean"
for p in "$MATHLIB"/.lake/packages/*; do
  [ ! -d "$p/.lake/build/lib/lean" ] || LEAN_PATH="$LEAN_PATH:$p/.lake/build/lib/lean"
done
cd "$work"
"$LEAN" --version
"$LEAN" -j 1 LRChallenge.lean
while IFS= read -r m; do
  echo "BEGIN $m"
  "$LEAN" -j 1 -DwarningAsError=true -o "$m.olean" -i "$m.ilean" "$m.lean"
  echo "PASS $m"
done < "$here/build_order.txt"
"$LEAN" -j 1 -DwarningAsError=true LRSolution.lean
echo "PORT PASS"
