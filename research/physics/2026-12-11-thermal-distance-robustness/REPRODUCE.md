# Reproduce this continuation

From a repository checkout of the source revision recorded in
`PUBLICATION.json`, run:

```bash
bash research/physics/verification-2026-12-11/install_runtime.sh /path/to/new-runtime
python3 research/physics/verification-2026-12-11/verify_published.py \
  --repository-root "$PWD" \
  --runtime-root /path/to/new-runtime \
  --output /path/to/verification-output
python3 research/physics/2026-12-11-rank-local-entropy/render_registry.py \
  --repository-root "$PWD"
```

The installer checks the Lean release checksum and pins Mathlib. The
aggregate runner checks frozen source and runner hashes, freshly rebuilds
the earlier project prerequisites, and builds the three new packages in
dependency order: thermal envelope, perturbed Gibbs dynamics, and exact
observable distances. The distance package uses the new Duhamel module.
No compiled project output from the checkout is required.

Each component clears only its generated `build` directory, compiles all
sources, and runs an audit of every named declaration. An admitted proof,
nonstandard axiom dependency, missing audit, compiler failure, or source
hash mismatch makes verification fail. The final receipts report exactly
which sources and dependencies were used. Compilation checks the stated
Lean mathematics; novelty and external scientific acceptance have separate
records.

The hosted workflow is `.github/workflows/physics-proofs.yml`, with read-only
repository permissions. It retains compiler logs and receipts for 30 days;
the publication additionally archives the hosted summary and full job log
in the repository.

To rerun the independent finite matrix diagnostics, install NumPy and SciPy
and run from this directory:

```bash
OPENBLAS_NUM_THREADS=1 python3 perturbation/verify_perturbed_numeric.py
OPENBLAS_NUM_THREADS=1 python3 written_diagnostics/verify_written_extensions.py \
  --output written_diagnostics/written_extensions_diagnostics.json
```

The diagnostics use a fixed seed and check actual matrix exponentials and
Gibbs states. They support, and do not replace, the mathematical and Lean
proofs. The written-extension diagnostics cover 668 deterministic cases,
including noncommuting states, general complex probes, and exact equality
families. The written arbitrary-size transfer and two additional thermal
extensions retain distinct status in the registry.
