#!/usr/bin/env bash
# Install the exact public toolchain used by the physics proof packages.
set -euo pipefail

PCVERIFY_RUNTIME=$(realpath -m "${1:?Supply a new runtime directory}")
if [ -e "$PCVERIFY_RUNTIME" ]; then
  echo 'The runtime directory must be new.' >&2
  exit 2
fi
mkdir -p "$PCVERIFY_RUNTIME/packages"
cd "$PCVERIFY_RUNTIME"
curl -fL --retry 3 --max-time 900 \
  https://github.com/leanprover/lean4/releases/download/v4.35.0/lean-4.35.0-linux.tar.zst \
  -o lean-4.35.0-linux.tar.zst
sha256sum --check <<'EOF'
7289597a44543246c9227b8cae501767e095ce17f6d448b95fc4a8dc97268f6d  lean-4.35.0-linux.tar.zst
EOF
tar --zstd -xf lean-4.35.0-linux.tar.zst
rm lean-4.35.0-linux.tar.zst
export PATH="$PCVERIFY_RUNTIME/lean-4.35.0-linux/bin:$PATH"
export LEAN_NUM_THREADS=1
git init -q packages/mathlib
git -C packages/mathlib remote add origin https://github.com/leanprover-community/mathlib4.git
git -C packages/mathlib fetch --depth 1 origin 56a005855ea17e0b0958f73ec801ae140b0a1679
git -C packages/mathlib checkout --detach FETCH_HEAD
cd packages/mathlib
lake exe cache get
# The older PC-253 runner expects a flat directory of dependency packages.
for PCVERIFY_DEP in "$PCVERIFY_RUNTIME/packages/mathlib/.lake/packages/"*; do
  if [ -d "$PCVERIFY_DEP" ]; then
    ln -s "$PCVERIFY_DEP" "$PCVERIFY_RUNTIME/packages/${PCVERIFY_DEP##*/}"
  fi
done
lean --version
git rev-parse HEAD
