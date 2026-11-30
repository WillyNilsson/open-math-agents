#!/bin/sh
set -eu
cd "$(dirname "$0")"
base_dir=$(pwd)
run_dir=$(mktemp -d)
trap 'rm -rf "$run_dir"' EXIT
export PYTHONDONTWRITEBYTECODE=1
export LEAN_PATH="$run_dir"
sha256sum -c SHA256SUMS
lean --version
(cd algebra && python3 - <<'PY'
from pathlib import Path
from translate import generate
if Path('Exact.lean').read_text() != generate():
    raise SystemExit('Mismatch in algebraic statement regeneration')
PY
)
python3 algebra/model_files.py --check
sh standard-problems/replay.sh
lean -o "$run_dir/Exact.olean" algebra/Exact.lean
for source in algebra/Countermodels.lean algebra/RootParameter.lean algebra/PathProofs.lean; do
    lean "$source"
done
cp algebra/proposed-repair/repair_297.py "$run_dir/"
python3 "$run_dir/repair_297.py" "$base_dir/algebra"
cmp "$run_dir/Repair297Exact.lean" algebra/proposed-repair/Repair297Exact.lean
(cd "$run_dir" && lean -o Repair297Exact.olean Repair297Exact.lean)
lean algebra/proposed-repair/Repair297.lean
for source in algebra/models/*.s; do
    sed -n '/^% SZS output start Model/,/^% SZS output end Model/{ /^% SZS output/d; s/^% //; p; }' "$source" > "$run_dir/Standalone.lean"
    (cd "$run_dir" && lean Standalone.lean)
done
lean -o "$run_dir/Certificates.olean" standard-problems/Certificates.lean
lean independent-parse/Independent.lean
