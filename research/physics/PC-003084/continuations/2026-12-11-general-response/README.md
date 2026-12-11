# All-state density bounds and general exponential windows

**11 December 2026.** This continuation contains 66 newly checked Lean lemmas and theorems, complete written finite-dimensional identities, and a general scalar window-extraction theorem. It extends the research behind [Physics Commons issue 483](https://github.com/OpenRSI-Foundation/physics-commons/issues/483). It does not replace the submitted counterexample snapshot or claim an additional official checker verdict.

## Main formal result

For every finite number of fermion modes, every Hermitian complex one-particle matrix \(h\), every real time, every source site, and every density matrix \(\rho\) on the full Fock space,

\[
\sum_{j=1}^N\operatorname{Re}\operatorname{Tr}
\left(\sqrt\rho\,D_{ij}(t)^\dagger\sqrt\rho\,D_{ij}(t)\right)\le16,
\qquad
D_{ij}(t)=[e^{it d\Gamma(h)}Z_i e^{-it d\Gamma(h)},Z_j].
\]

Thus the mean over the selected density probes is at most \(16/N\), at every time. The state may be singular, non-Gaussian, nonthermal, or nonstationary. The hopping matrix may be complex and need not be spatially local. The formalized Hamiltonian conserves particle number; pairing terms belong to the separate written extension below.

The proof uses the concrete Jordan–Wigner matrices, actual matrix-exponential evolution, Euclidean operator norm, and canonical positive density-matrix square root. It derives the normalized propagator row and identifies the density operator with the actual on-site Pauli-Z operator. A quadrature factorization improves the initial coefficient 64 to 16. The strongest declaration is `PC3084.CollectiveDensity.quadratic_density_all_targets_bound_sixteen` in [QuadratureStrengthening.lean](collective_density/QuadratureStrengthening.lean).

The bound concerns this density-probe family. It does not bound an average over arbitrary local spin probes or establish a universal interacting scrambling theorem. The original engineered counterexample uses endpoint Pauli-X probes; the homogeneous-chain continuation uses Pauli-Z probes.

## Results and verification status

| Result | Scope | Status |
|---|---|---|
| Collective density response at most 16; average at most 16/N | Actual number-conserving quadratic dynamics and arbitrary density matrices | Lean checked; 57 declarations across five new modules, including the general trace inequality |
| General finite tangent estimates and logarithmic calibration | Smooth scalar profiles, explicit analytic hypotheses | Lean checked; nine declarations |
| Affine bilinear thermal trace identity | Arbitrary finite Hermitian h, complex K and L, finite real inverse temperature and real split exponent | Complete written proof and numerical diagnostics; not Lean formalized |
| Collective bound for pairing and time-dependent Gaussian dynamics | Majorana bilinears and arbitrary density matrices; finite-degree source extension | Complete written argument; not Lean formalized |
| Explicit floor/log-log window extraction | General smooth rate profiles with a uniform remainder | Complete written proof; finite analytic ingredients are formalized, complete sequence assembly is not |
| Homogeneous connected XX-chain growth window | Fixed nonzero bonds, all sites active, bulk density probes | Analytical construction with remaining uniform asymptotic work; no full Lean theorem claimed |

All 66 formal declarations use only `propext`, `Classical.choice`, and `Quot.sound` or subsets. The compiler and complete axiom-audit receipts are included. Lean is pinned to 4.35.0 and Mathlib to `56a005855ea17e0b0958f73ec801ae140b0a1679`. These are ordinary local proof checks, not new registered Commons target checks or external review.

## Why the scalar generalization matters

For a profile with logarithm

\[
\log C_N(t)=d_N f(t/d_N)+b(t/d_N)-p\log d_N+r_N(t),
\]

suppose \(f(\tau)<0\), \(f'(\tau)=\lambda>0\), and the remainder is uniformly small. Put \(J=\lambda\tau-f(\tau)\). Choosing

\[
d_N=\left\lfloor\frac{\log N-p\log\log N}{J}\right\rfloor,
\qquad w_N=d_N^a,\quad 0<a<1/2,
\]

produces an inverse-size prefactor and a vanishing relative exponential-fit error on a window whose duration diverges. The response itself tends to zero there. This is a general Taylor-estimate mechanism, and its window occupies a vanishing fraction of the propagation time. It does not identify a chaotic Lyapunov exponent. See [the full theorem and proof](general_windows/general_window_theorem.md).

## Where to start

- [Physical theorem, scope and reproduction](collective_density/README.md).
- [Finite thermal identities, pairing extension and prior-art discussion](thermal_identity/finite_thermal_trace_identity.md).
- [General scalar extraction theorem](general_windows/general_window_theorem.md).
- [Curated work record](WORK_LOG.md) and [machine-readable status](CONTINUATION_STATUS.json).

The full per-case numerical output is included as `thermal_identity/finite_identity_checks.json.gz`; decompress it to obtain the exact JSON whose hash appears in `numerical_verification_receipt.json`. The executable script regenerates the uncompressed output. Floating-point diagnostics are identified separately from proofs.

## Dependencies and reproduction

The original public sources are pinned at [commit 59ac4e4084cba843a5591224c73bc580f4380b82](https://github.com/WillyNilsson/open-math-agents/tree/59ac4e4084cba843a5591224c73bc580f4380b82/research/physics/PC-003084/lean-verification-2026-12-10). Rebuild those public modules using their supplied `PC3084Extension/verify_all.py`, then use the continuation runners with the documented paths. The density runner checks the source hashes against that frozen public build receipt. The scalar runner separately rebuilds its pinned `TransferWindow` prerequisite.

No gated task files or compiled private interfaces are redistributed. The previously submitted original theorem and its comparator evidence remain unchanged. The official hosted check and the maintainer preparation route are tracked in issue 483.

## Credit and prior art

ChatGPT performed the mathematical development, formalization, implementation and internal checks. Willy Nilsson directed the project. Original code is Apache-2.0 and original explanatory text is CC BY 4.0, consistently with the existing project. Established fermionic trace methods and the distinction between individual response fronts and collective operator growth are credited in the research note. No novelty or priority determination is claimed.
