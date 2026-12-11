# Reproduce the physics proof packages

Use a checkout of the immutable publication identified by `PUBLICATION.json`.
Run the following commands from its repository root. Linux x86-64, Python 3,
Git, curl, tar and zstd are required.

```bash
bash research/physics/verification-2026-12-11/install_runtime.sh /path/to/new-runtime
python3 research/physics/verification-2026-12-11/verify_published.py \
  --repository-root "$PWD" \
  --runtime-root /path/to/new-runtime \
  --output /path/to/verification-output
python3 research/physics/2026-12-11-rank-local-entropy/render_registry.py \
  --repository-root "$PWD"
```

The installer verifies the published Lean 4.35.0 archive checksum, checks out
Mathlib commit `56a005855ea17e0b0958f73ec801ae140b0a1679`, and retrieves
its public compiled dependency cache. An already compatible runtime may be
reused by skipping installation. No previously compiled project proof file
is required.

The aggregate runner checks frozen proof/runner hashes, removes each
component's project outputs, compiles its source modules, executes its full
named-declaration axiom audit, requires a passing receipt, and checks that
the sources have not changed during the run. Component receipts and full
compiler/audit logs are collected in the selected output directory.

The build includes the 26 earlier public prerequisites, prior response and
thermal modules, PC-253's finite path proof, and this round's new formal
packages. Gated task definitions and private checkers are not used. A public
proof-package rebuild and a venue's registered-target check are separate
verification records.

`THEOREM_REGISTRY.json` records source hashes, exact assumptions, named
theorems and separate local, hosted and external-review statuses.
`render_registry.py` validates every public source hash and named declaration
reference before regenerating `THEOREM_REGISTRY.md`. It deliberately leaves
the private PC-3084 assembly unmaterialized and identifies it by the venue's
reported digest and verdict.

## Supporting finite diagnostics

The arbitrary-even-length static theorem is proved in writing. To reproduce
its supporting full-matrix checks, use Python with NumPy 2.3.5 and SciPy 1.17.0:

```bash
OPENBLAS_NUM_THREADS=1 python3 \
  research/physics/2026-12-11-rank-local-entropy/static_exploration/verify_static.py
```

This checks 100 exact Pauli-closure relations and performs floating-point
matrix-exponential and Gibbs calculations at four finite chain lengths. A
successful diagnostic run does not replace the universal written proof.

The externally hosted workflow is `.github/workflows/physics-proofs.yml`.
It runs on relevant pushes to the research branch and permits manual runs.
It uses read-only repository permissions and retains its logs and receipts
as an Actions artifact for 30 days. Immutable source commits and archived
verification records remain in the repository.
