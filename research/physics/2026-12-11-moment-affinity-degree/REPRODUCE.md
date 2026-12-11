# Reproduce the formal and written results

## Formal build

The public workflow `.github/workflows/physics-proofs.yml` runs the aggregate driver at `research/physics/verification-2026-12-11/verify_published.py`. It installs checksum-verified Lean 4.35.0 and pins Mathlib at commit `56a005855ea17e0b0958f73ec801ae140b0a1679`. The checkout action and artifact-upload action are pinned to immutable revisions.

In a clean checkout of the research branch, run:

```bash
bash research/physics/verification-2026-12-11/install_runtime.sh /path/to/physics-proof-runtime
python3 research/physics/verification-2026-12-11/verify_published.py \
  --repository-root "$PWD" \
  --runtime-root /path/to/physics-proof-runtime \
  --output /path/to/physics-verification-output
```

The driver checks all frozen source and runner hashes before building, rebuilds every published dependency stage in order, and checks for source drift afterward. The four stages added in this continuation follow the earlier eleven:

| Stage | Fresh sources | Fresh dependencies |
|---|---|---|
| `fourth_moment_kernel` | `FourthKernelCurvature`, `FourthKernel` | Earlier thermal matrix build, which includes `ThermalScalar` |
| `fourth_moment_matrix` | `FourthMomentMatrix` | Earlier thermal matrix and envelope builds; new verified kernel |
| `faithful_state_affinity` | `FaithfulAffinityAll`, `FaithfulFourth` | Earlier thermal matrix and envelope builds; new kernel and fourth-moment matrix |
| `clifford_tail_distance` | `CliffordTailDistance` | Earlier `TraceBound` and `TraceSeparation` builds |

The six new proof modules contain **159 named declarations**, including definitions and supporting lemmas. Audit modules are excluded from that count. The component totals are 35, 39, 75 and 10. Every named declaration is checked by `#print axioms`; only `propext`, `Classical.choice` and `Quot.sound` are allowed. The runners reject unfinished-proof tokens, enforce their source manifests and use freshly cleared output folders without source-folder object fallback.

Component receipts and logs are checked into this package as local evidence. Hosted evidence is archived separately under `evidence` after the exact published source has completed its build. `PUBLICATION.json` identifies the source commit and distinguishes a pending build from a passed build. The generated registry links to that immutable source identity.

The current aggregate frozen manifest contains **103 proof, runner and configuration files**. Numerical scripts and written notes are not claimed to be Lean-checked merely because the formal workflow succeeds. They have their own manifests and diagnostics.

## Numerical and plotting work

The exploratory scripts use Python, NumPy and SciPy. The plot additionally uses Matplotlib. The saved JSON receipts record the deterministic data used by the run; floating-point calculations are diagnostics and visualizations, not interval certificates.

```bash
cd research/physics/2026-12-11-moment-affinity-degree/exploration
OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python3 verify_degree_tail.py
OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python3 verify_centered_affinity.py
OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python3 plot_degree_tail.py
```

The first script compares the actual full 2^N matrices with the N-dimensional Clifford reduction for N=2,4,6,8, checks exact binary Pauli/Jordan–Wigner data, the full-complex-space truncation and normalized-orbit formulas, Schmidt coefficients, and same-Hamiltonian Gibbs response. Its larger Jacobi calculations extend through N=128. The second script checks arbitrary noncommuting states, literal weighted blocks, Gibbs comparisons and sharp binary examples. The plot computes the proven coefficient reduction for a uniform 64-site chain and saves PNG, PDF and CSV.

The tests do not prove the all-size physical identification, time-density theorem, centered-log extension or exact attainable state-affinity range. Complete written arguments are provided for those claims; the specific statements included in Lean are listed in the component READMEs.

## Independent reviews and provenance

`review_fourth_moment_matrix.md`, `review_faithful_affinity.md`, `review_integration.md`, and the exploratory `INTERNAL_REVIEW.md` record internal checks by separate research agents and the root agent. These are not human refereeing or external acceptance.

The related private repositories were inspected at the immutable revisions named in `exploration_manifest.json`. Their private source snapshots are excluded from this publication. The resulting derivations, which state and prove the required mathematical bridges, are included here. Primary public literature is linked in the research reviews. Literature priority is not inferred from a search failing to locate an identical formula.
