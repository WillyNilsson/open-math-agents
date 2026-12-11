# Homogeneous open XX-chain completion

The written theorem and all of its mathematical bridges are complete in
[HOMOGENEOUS_CHAIN_THEOREM.md](HOMOGENEOUS_CHAIN_THEOREM.md).

For arbitrary fixed coupling $g>0$, temperature $T>0$, and prescribed
positive rate $\lambda$, it constructs bulk Pauli-Z probes in one
homogeneous open XX chain. Every nearest-neighbor bond is fixed and
nonzero, every site participates, the energy norm is extensive, and
all one-site commutators have a size-independent bound.

The actual finite-chain half-density Gibbs correlator satisfies

\[
C_N(t)=a_Ne^{\lambda t}(1+o(1)),\qquad a_N=\Theta(N^{-1}),
\]

uniformly on the explicitly defined divergent intervals, with a maximum
signal that tends to zero. The proof supplies an explicit prefactor and
a finite error bound. No assumed propagation amplitude, thermodynamic
Gibbs approximation, or unproved uniform-asymptotic bridge remains.

## Status

This is a completed written mathematical proof with an internal model
audit and reproducible numerical diagnostics. It is not a new Lean
certificate, an external peer review, or an official checker result.
The numerical checks are not a proof of the universal theorem.

The same project had already published a different homogeneous-chain
proof using boundary Pauli-X probes. The new note reads and explicitly
compares that proof. It makes no priority claim for homogeneous
existence or for the underlying free-fermion methods.

## Proof contents

| Bridge | Where it is proved |
|---|---|
| Actual spin Hamiltonian, all sites active, extensive norm, all-probe local bound | Section 2 |
| Full-Fock finite-temperature trace identity and every correlator coefficient | Section 2 |
| Exact finite-path image formula from the sine spectrum | Section 3 |
| Holomorphic thermal strip and explicit geometric boundary bound | Section 4 |
| Uniform weighted-kernel decay by integration by parts | Section 4 |
| Uniform Debye remainder with an explicit constant | Section 5 |
| Relative boundary error at the small amplitude and positive actual correlator | Section 6 |
| Absolute-time prefactor, integer rounding, full window and small-signal limits | Section 7 |
| Sharp restriction on window width for this profile | Section 8 |
| Density-probe collective-response limitation | Section 9 |

The constants depend on the fixed parameters. No uniformity as
$T\to0$, $\lambda\to0$, or $\lambda\to\infty$ is asserted.

## Files and reproduction

- HOMOGENEOUS_CHAIN_THEOREM.md — full theorem and proof.
- NUMERICAL_VALIDATION.md — numerical scope, results, and precision limits.
- PRIMARY_SOURCES.md — verified primary sources and exact reading scope.
- validate_homogeneous.py — portable Python diagnostics.
- homogeneous_validation.json — complete recorded results.
- numerical_verification_receipt.json — versions, run time, summary and hashes.
- model_scope.json — machine-readable theorem and verification scope.
- artifact_manifest.json — hashes of the final deliverables.

From this directory, run Python with NumPy, SciPy, and mpmath installed:

    OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 python validate_homogeneous.py

The program performs 364 recorded numerical assertions and reports
54 sampled points from the finite-chain convergence study.

The convergence table uses $N=32d$ to test the full finite-chain local
profile. It is **not** the final inverse-$N$ calibrated sequence:
the floor/log-log calibration is checked separately and proved in
Section 7. The proof, not an extrapolation from that table, establishes
the final jointly calibrated family.

The original PC-003084 sources and earlier continuation directories
were not modified by this workstream.
