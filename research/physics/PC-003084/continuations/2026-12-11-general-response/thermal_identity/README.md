# Finite thermal identity and matrix-trace continuation

This directory is a research continuation separate from the frozen PC-003084
submission. It contains no gated challenge definitions.

## What is established, and how

| Result | Scope | Evidence |
|---|---|---|
| Finite Gaussian affine bilinear identity | Full fermionic Fock space; Hermitian one-particle Hamiltonian; arbitrary complex observables; finite real inverse temperature and real density split | Complete occupation-basis proof in `finite_thermal_trace_identity.md`; independent numerical checks |
| Exact thermal density correlator | Number-conserving quadratic dynamics; actual half-density regularization; complex hopping and degenerate spectra allowed | Paper proof with every coefficient; direct finite-Fock diagnostics |
| Density-probe collective bound | Arbitrary density matrix; total at most 16 for a single density source under Gaussian dynamics, including pairing; at most 4k² for a source product of k normalized Majorana factors | Paper proof; targeted pairing diagnostics for the bilinear source |
| General matrix-trace upper bound | Every finite complex matrix D and Hermitian factor K; canonical square root of any positive semidefinite density matrix, including singular states | Lean 4.35.0 compilation and full nine-declaration axiom audit |
| Homogeneous-chain asymptotic window | Fixed nonzero nearest-neighbor bonds and logarithmic probe separation | Remains a separate analytical/formalization target; outstanding uniform estimates listed in the paper |

The Lean module in this directory does **not** prove the Gaussian thermal
identity, the fermionic constant 16, the general Majorana-degree bound, or
the homogeneous chain asymptotics. Separate collective-density Lean work
has compiled the constant-16 number-conserving result using this trace
module; consult its own exact statements and final audit receipt.

## Files

- `finite_thermal_trace_identity.md`: publishable mathematical draft, assumptions,
  full finite proofs, conventions, prior art, and remaining obligations.
- `TraceBound.lean`: independent generic matrix theorem, using the Euclidean
  operator norm.
- `TraceBoundAxiomAudit.lean` and `.log`: all nine exported theorem dependencies.
- `TraceBound.log` and `lean_verification_receipt.json`: clean compilation receipt.
- `verify_lean.py`: reproducible compiler/audit driver.
- `check_finite_identity.py`: deterministic independent numerical checks.
- `finite_identity_checks.json.gz`: all individual numerical results, compressed without changing the JSON bytes. The check script generates the uncompressed file.
- `numerical_verification_receipt.json`: numerical scope, versions, counts,
  error metrics, and hashes.

## Reproduce the checks

Numerical diagnostics require Python, NumPy, and SciPy:

```bash
OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python check_finite_identity.py
```

For Lean, use the same Mathlib revision and Lean 4.35.0 installation:

```bash
python verify_lean.py \
  --lean-binary /path/to/lean \
  --dependency-root /path/to/PhysLean/.lake/packages
```

The driver sets one Lean thread, compiles the source, audits every theorem,
and accepts only `propext`, `Classical.choice`, and `Quot.sound` as dependencies.
Its default paths identify the workspace installation used for this run;
the command-line arguments make those paths replaceable. This is a local
kernel compilation, not a new Physics Commons comparator submission or
an official-acceptance claim.

Numerical success does not prove a universal identity. The mathematical
proof is supplied independently, and its scope is narrower than arbitrary
interacting dynamics or arbitrary local spin probes.
