# Reproduce the formal completions

This guide covers the new `rank_formal`, `thermal_formal`, and `thermal_matrix` packages at

```text
research/physics/PC-003084/continuations/2026-12-11-formal-completions/
```

It also supplies an explicit source allowlist and portable runner for the 26 unchanged public prerequisite modules. No private checker, gated task definition, original workspace path, or previously compiled project artifact is required.

## 1. Repository and pinned tools

Use a checkout containing this guide. For example:

```bash
git clone --branch pc3084-lean-verification-20261210 \
  https://github.com/WillyNilsson/open-math-agents.git
cd open-math-agents
```

For archival reproduction, check out the publication commit recorded with this package instead of following the moving branch. The prerequisite runner independently verifies the hashes of all 26 earlier source files; it does not require the repository HEAD to equal an older commit.

The commands below assume Linux x86-64, Python 3, Git, curl, tar, and zstd. Run them from the repository root. Choose a new runtime directory that does not contain a previous installation:

```bash
set -e
PC3084_REPO="$PWD"
PC3084_PACKAGE="$PC3084_REPO/research/physics/PC-003084/continuations/2026-12-11-formal-completions"
PC3084_RUNTIME="$PC3084_REPO/pc3084-verification-runtime"
mkdir "$PC3084_RUNTIME"
cd "$PC3084_RUNTIME"

curl -fL --retry 2 --max-time 600 \
  https://github.com/leanprover/lean4/releases/download/v4.35.0/lean-4.35.0-linux.tar.zst \
  -o lean-4.35.0-linux.tar.zst
sha256sum --check <<'EOF'
7289597a44543246c9227b8cae501767e095ce17f6d448b95fc4a8dc97268f6d  lean-4.35.0-linux.tar.zst
EOF
tar --zstd -xf lean-4.35.0-linux.tar.zst

git init -q mathlib
git -C mathlib remote add origin https://github.com/leanprover-community/mathlib4.git
git -C mathlib fetch --depth 1 origin 56a005855ea17e0b0958f73ec801ae140b0a1679
git -C mathlib checkout --detach FETCH_HEAD

export PATH="$PC3084_RUNTIME/lean-4.35.0-linux/bin:$PATH"
export LEAN_NUM_THREADS=1
PC3084_LEAN="$PC3084_RUNTIME/lean-4.35.0-linux/bin/lean"
PC3084_MATHLIB="$PC3084_RUNTIME/mathlib"
"$PC3084_LEAN" --version
(
  cd "$PC3084_MATHLIB"
  lake exe cache get
)
cd "$PC3084_REPO"
```

The expected compiler is Lean **4.35.0**, commit `eb6cafb7290e8bd5f2937522d8d804f58f02bafc`. Mathlib is pinned to `56a005855ea17e0b0958f73ec801ae140b0a1679`; its checked-in Lake manifest pins its own dependencies. The release archive checksum is checked before extraction. `lake exe cache get` downloads the compatible public Mathlib cache and package artifacts.

If the exact toolchain and cached Mathlib checkout already exist, skip the download block and set `PC3084_REPO`, `PC3084_PACKAGE`, `PC3084_LEAN`, and `PC3084_MATHLIB` to their actual absolute paths. All proof runners accept these paths explicitly.

## 2. Build the unchanged public prerequisites

```bash
python3 "$PC3084_PACKAGE/reproduction/rebuild_prerequisites.py" \
  --repository-root "$PC3084_REPO" \
  --lean-binary "$PC3084_LEAN" \
  --mathlib-root "$PC3084_MATHLIB"
```

The accompanying `reproduction/prereq_manifest.json` lists exactly 26 public source paths, SHA-256 hashes, and the 428 declarations recorded in the earlier published audit inventories. The runner checks every source hash, derives a dependency order from the imports, removes its own previous project outputs, rebuilds all 26 modules, and reruns the published axiom inventory. It leaves all earlier source packages untouched.

The compiled library is:

```text
reproduction/build/lib/lean/
```

The new receipt is `reproduction/prerequisite_verification.json`; the generated audit is `reproduction/PrerequisiteAxiomAudit.lean`; full logs are in `reproduction/logs/`. A `--build-root` override is available; if used, pass its `lib/lean` subdirectory to the next command.

The allowlist covers the original matrix/window results, operator Gibbs and transfer extensions, concrete density/CAR modules, and all four Majorana/static-quadratic modules. These are source dependencies of the new interaction witness and stability result, not newly claimed results in this package.

## 3. Check the interaction witness and response stability

```bash
python3 "$PC3084_PACKAGE/rank_formal/verify_stability.py" \
  --lean-binary "$PC3084_LEAN" \
  --mathlib-root "$PC3084_MATHLIB" \
  --prerequisite-build "$PC3084_PACKAGE/reproduction/build/lib/lean"
```

This compiles `QuenchAlgebra`, `InteractingWitness`, and `ResponseStability` and audits all **63** named new declarations. The resulting receipt is `rank_formal/stability_verification.json`. The narrower `verify_witness.py` is retained for reproducing the earlier two-module, 41-declaration receipt, but it is unnecessary when checking the complete three-module package.

## 4. Check the full thermal matrix theorem

```bash
python3 "$PC3084_PACKAGE/thermal_matrix/verify_thermal_matrix.py" \
  --lean-binary "$PC3084_LEAN" \
  --mathlib-root "$PC3084_MATHLIB" \
  --thermal-root "$PC3084_PACKAGE/thermal_formal"
```

This performs its own fresh eight-module build: the unchanged bundled `TraceBound`, the two scalar thermal modules, and all five new matrix modules. It does **not** import the prerequisite build from step 2. It audits **147** named declarations: 10 from `TraceBound`, 48 from the scalar package, and 89 from the matrix package. These counts include definitions and supporting lemmas and are audit coverage measures.

The main receipt is `thermal_matrix/thermal_matrix_verification.json`, with the complete generated `ThermalMatrixAxiomAudit.lean` and `.log`. The theorem covers the actual normalized matrix exponential Gibbs density, its canonical positive square root, the arbitrary-Hermitian moment bound, the unitary commutator-norm bound, and exact two-level saturation.

The scalar package can also be checked independently, without any older PC3084 prerequisite:

```bash
python3 "$PC3084_PACKAGE/thermal_formal/verify_thermal.py" \
  --lean-binary "$PC3084_LEAN" \
  --mathlib-root "$PC3084_MATHLIB"
```

This optional last command regenerates `thermal_formal/thermal_verification.json`; the same 48 scalar declarations are already included in the matrix audit.

## 5. Interpret the receipts

Every command must exit with status zero and its receipt must have `"passed": true`. The allowed foundational axiom dependencies are `propext`, `Classical.choice`, and `Quot.sound` only. No `sorryAx` dependency is accepted. The scalar/matrix runner also scans its source inventory for admitted proofs, new axioms, and `native_decide`.

The recorded successful snapshot has no compiler warnings in the new source modules. Receipts retain source hashes, output hashes, and complete axiom results. Regenerating a receipt will change paths and elapsed times, so its byte-level hash need not match the published receipt even when the proof sources are identical.

The finite interaction witness and thermal matrix theorem have different scope. Consult `rank_formal/README.md`, `rank_formal/STABILITY.md`, and `thermal_matrix/README.md` for the precise physical statements, assumptions, and limitations. The formal work does not by itself establish literature priority or an external challenge's acceptance.
