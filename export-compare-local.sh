#!/usr/bin/env bash
# Run where both modules are already built, pinned Mathlib is on LEAN_PATH,
# and matching Lean toolchain is on PATH. This is not a clean Lake build.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
names=(LRPalomar.threshold_and_growth_D6 LRPalomar.ternary_sparse_dimension)
prelude=(propext Quot.sound Classical.choice Nat.add Nat.sub Nat.mul Nat.pow Nat.gcd Nat.div Nat.mod Nat.beq Nat.ble Nat.land Nat.lor Nat.xor Nat.shiftLeft Nat.shiftRight String.ofList Char.ofNat List eagerReduce Nat String String.mk Char optParam autoParam semiOutParam outParam)
leanexport LRChallenge -- "${names[@]}" "${prelude[@]}" > "$work/challenge.export"
leanexport LRSolution -- "${names[@]}" "${prelude[@]}" > "$work/solution.export"
sha256sum "$work/challenge.export" "$work/solution.export"
set +e
lake comparator --config "$here/comparator.json" --challenge-from-export "$work/challenge.export" --solution-from-export "$work/solution.export" --json
comp=$?
leanchecker --from-export "$work/solution.export"
lean=$?
con-ron "$work/solution.export"
ron=$?
set -e
printf 'comparator=%s leanchecker=%s con-ron=%s\n' "$comp" "$lean" "$ron"
(( comp == 0 && lean == 0 && ron == 0 ))
