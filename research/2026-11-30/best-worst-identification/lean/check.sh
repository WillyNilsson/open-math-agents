#!/usr/bin/env bash
# Run from a built Lean/Mathlib Lake project with the versions in the README.
set -euo pipefail
proof_dir="$(cd "$(dirname "$0")" && pwd)"
output_dir="$(mktemp -d)"
trap 'rm -rf "$output_dir"' EXIT
project_paths="$(lake env printenv LEAN_PATH)"
export LEAN_PATH="$output_dir:$project_paths"
lean_bin="$(lake env which lean)"
for module in Sparse FourKernel FiveItems SparseLocal RankingIdentification EssentialMenu; do
    "$lean_bin" -R "$proof_dir" -o "$output_dir/$module.olean" "$proof_dir/$module.lean" | tee "$output_dir/$module.log"
    diff -u "$proof_dir/$module.log" "$output_dir/$module.log"
done
