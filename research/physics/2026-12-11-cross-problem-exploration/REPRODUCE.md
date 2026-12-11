# Reproducing this exploration

## What the bounded replay verifies

The aggregate runner checks eight stages: exact reduced matrices of the quantum secret-sharing state; symbolic and high-precision billiard formulas; the phase-oracle diagnostic; exact Hamiltonian-lift identities; an independent area/billiard check; the new magnet operator's exact translated cancellation; a second independent magnet algebra check; and fresh Lean compilation with a complete named-declaration axiom audit.

It does not prove a grand-challenge statement or positivity of a magnet ground-state certificate. Floating-point spectral searches are separately labeled exploratory. The exact magnet algebra checks use only Python's standard library and do not require the prior submitter's reconstruction software.

## Pinned environment

- Lean 4.35.0, release commit `eb6cafb7290e8bd5f2937522d8d804f58f02bafc`.
- Mathlib commit `56a005855ea17e0b0958f73ec801ae140b0a1679`.
- Python dependencies are pinned in `requirements.txt`; the actual Python version is recorded in each aggregate receipt.
- The repository's existing `verification-2026-12-11/install_runtime.sh` downloads the Lean archive, checks its SHA-256, checks out the pinned Mathlib commit, and retrieves its build cache.

From the repository root, choose new runtime and output directories:

```bash
bash research/physics/verification-2026-12-11/install_runtime.sh /tmp/physics-cross-runtime
python3 -m venv /tmp/physics-cross-python
/tmp/physics-cross-python/bin/python -m pip install -r research/physics/2026-12-11-cross-problem-exploration/requirements.txt
/tmp/physics-cross-python/bin/python research/physics/2026-12-11-cross-problem-exploration/verify_exploration.py \
  --runtime-root /tmp/physics-cross-runtime \
  --output /tmp/physics-cross-replay
```

The runner first verifies the frozen file hashes. It copies the package to an isolated working directory for Python checks so that generated reports do not modify the published sources. The Lean module is compiled into a fresh output directory with no source-folder or prior build fallback. Every named declaration is checked for dependencies beyond `propext`, `Classical.choice` and `Quot.sound`; warnings or missing audit records fail the check. Assertion-based checkers reject Python's optimized mode.

## Individual checks

From this package directory:

```bash
python3 area_law/check_three_families.py
python3 billiards/check_billiard_linearization.py
python3 qcd_and_heat/diagnose_phase_oracle.py
python3 qcd_and_heat/fourier/check_lifts.py
python3 independent_review/audit_checks.py --package-root . --output /tmp/area-billiard-review.json
python3 magnet/verify_zero_orbit.py --output /tmp/magnet-orbit.json
python3 independent_review/check_zero_orbit_independent.py magnet/new_bulk_direction.json --output /tmp/magnet-independent.json
```

The first four commands regenerate their adjacent diagnostic JSON files. Use the aggregate runner to preserve the original files unchanged.

## External numerical-search inputs

The optional magnet search requires larger third-party public inputs. Their immutable repository paths, raw hashes, Git blob hashes and license are recorded in `magnet/search/input_manifest.json`. Use `magnet/search/fetch_inputs.py` and read [magnet/RESEARCH.md](magnet/RESEARCH.md) and [the optional reproduction guide](magnet/search/README.md) before attempting the search. Those inputs are not needed for either exact zero-orbit check and are not vendored into this package. The optional packet contains all selected directions, the final numerical constraint matrix and active spectral vectors, and has its own independent source manifest.

Primary research manuscripts were read from their original repositories and journal/arXiv locations. Their full source files are not redistributed here. The notes state which parts were inspected and which claims remain conditional on those papers.

## Reading the evidence

`evidence/local_lean/` records the observed initial fresh Lean build. Independent review notes distinguish mathematical review, exact arithmetic checks, and floating-point diagnostics. [Hosted run 48818521936](https://github.com/WillyNilsson/open-math-agents/actions/runs/48818521936), recorded in `evidence/hosted_validation.json`, passed all eight stages at source `c0a6e9fe7e24fc5859b845938b93bf34bf159597`. Its downloaded outputs are in `evidence/hosted_c0a6e9fe/`. The repository workflow is `physics-cross-problem-exploration.yml`. Later documentation and optional-search files are outside that fixed eight-stage validation scope.

The full quantum-entropy interpretation and the billiard/heat/QCD arguments remain written mathematics. The Lean module covers the finite matrix identities and scalar bookkeeping stated in its header. A green replay is not a Physics Commons acceptance, a human expert review, or evidence that the magnet candidate is positive semidefinite.
