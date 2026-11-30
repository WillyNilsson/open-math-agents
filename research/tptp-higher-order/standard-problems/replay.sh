#!/bin/sh
set -eu
cd "$(dirname "$0")"
PYTHONDONTWRITEBYTECODE=1
export PYTHONDONTWRITEBYTECODE
python3 - <<'PY'
from pathlib import Path
from translate import generate
from check_native import generate as steps
for name, build in [('Certificates.lean',generate),('NativeSteps.lean',steps)]:
    if Path(name).read_text() != build():
        raise SystemExit('Source regeneration mismatch: '+name)
PY
sha256sum -c INPUTS.sha256
lean --version
for file in Certificates.lean NativeSteps.lean; do
  log="$(mktemp)"
  if ! lean "$file" > "$log"; then cat "$log"; rm "$log"; exit 1; fi
  cat "$log"
  if grep -q sorryAx "$log"; then rm "$log"; exit 1; fi
  rm "$log"
done
