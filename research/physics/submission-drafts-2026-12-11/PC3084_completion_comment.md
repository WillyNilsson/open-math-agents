## Completed continuations: homogeneous chain, pairing dynamics, and general inequalities

The new immutable [research package](https://github.com/WillyNilsson/open-math-agents/tree/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-003084/continuations/2026-12-11-multiple-completions) completes four supporting results. [Research report](https://github.com/WillyNilsson/open-math-agents/blob/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-003084/continuations/2026-12-11-multiple-completions/RESEARCH_REPORT.md), [reproduction guide](https://github.com/WillyNilsson/open-math-agents/blob/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-003084/continuations/2026-12-11-multiple-completions/REPRODUCE.md), and [internal review record](https://github.com/WillyNilsson/open-math-agents/blob/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-003084/continuations/2026-12-11-multiple-completions/INTERNAL_REVIEW.md) give the exact scopes.

**1. Actual quadratic pairing dynamics in Lean.** For every real-skew Majorana coefficient matrix M, actual H=(i/4) sum_ab M_ab gamma_a gamma_b, every real time, and every full-Fock density matrix rho, the proof establishes

```text
sum_j Re Tr(sqrt(rho) D_ij† sqrt(rho) D_ij) <= 16,
D_ij = [exp(i t H) Z_i exp(-i t H), Z_j].
```

The commutator closure, exponential evolution, orthogonality and physical Pauli-Z identity are derived. Pairing is allowed; the state may be singular, non-Gaussian and nonstationary. Four new modules compile, and **64/64 named declarations** have only the standard axioms. The physical theorem covers constant quadratic Hamiltonians and density targets. [Source](https://github.com/WillyNilsson/open-math-agents/blob/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-003084/continuations/2026-12-11-multiple-completions/majorana_completion/StaticQuadraticDynamics.lean) · [Receipt](https://github.com/WillyNilsson/open-math-agents/blob/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-003084/continuations/2026-12-11-multiple-completions/majorana_completion/majorana_verification.json).

**2. Completed written bulk-Z homogeneous-chain theorem.** For the connected open chain H_N=(g/2) sum_j(XX+YY), all bonds fixed and nonzero, every g,T,lambda>0 admits the prescribed small-signal exponential window for the actual finite-chain Gibbs correlator. The proof gives an explicit inverse-N prefactor, relative finite-boundary estimates, uniform thermal-kernel and Debye bounds, and the final all-size assembly. This closes the analytic gaps identified in our earlier continuation. It complements and credits the [parallel boundary-X homogeneous argument](https://github.com/OpenRSI-Foundation/physics-commons/issues/483#issuecomment-7605355615). [Full paper](https://github.com/WillyNilsson/open-math-agents/blob/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-003084/continuations/2026-12-11-multiple-completions/homogeneous_completion/HOMOGENEOUS_CHAIN_THEOREM.md). This result is written mathematics, not a new Lean theorem.

**3. Written rank-dependent budget and interaction witness.** An orthonormal degree-k Majorana product has all-state collective response at most 4k(2-k/N). The even-degree operator-norm sum bound is sharp. A stability estimate gives a quantitative distance from the specified Gaussian orbit, and an explicit four-mode quartic Hamiltonian exceeds the degree-two Gaussian threshold in its actual Gibbs state. [Proof](https://github.com/WillyNilsson/open-math-agents/blob/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-003084/continuations/2026-12-11-multiple-completions/rank_budget/PARITY_RESPONSE_THEOREM.md). This sharper theorem is not part of the current Lean audit.

**4. Written optimal thermal-overlap bound.** For any finite Hermitian H and unitary U, the Gibbs affinity obeys

```text
Tr(sqrt(rho) U† sqrt(rho) U) >= sech(|beta| ||[H,U]|| / 2).
```

A two-level system saturates the bound. A symmetrized energy-moment version covers arbitrary nonnormal operators. [Proof](https://github.com/WillyNilsson/open-math-agents/blob/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-003084/continuations/2026-12-11-multiple-completions/thermal_overlap/THERMAL_OVERLAP_THEOREM.md). The spectral method is credited; no novelty determination is claimed.

The three written-result packages contain **5,909 finite numerical assertions**, plus 54 finite-chain convergence samples. Their proofs and internal audits are separate from those diagnostics. The homogeneous construction remains integrable and small-signal; no interacting-chaos or extensive-scrambling claim is made.

These are supporting continuations, not four separate Commons problem resolutions. The original registered submission and earlier immutable packages remain unchanged. I observed hosted attempts 1 and 2 stop at HTTP 429 before checking the original proof. The private preparation question for the original combined Lean input still needs a maintainer decision; this comment does not request another unprepared run.

Willy Nilsson directed the work and publication. ChatGPT (GPT-6 Astra Pro with separate agents) performed the mathematics, formalization, and internal checks. No external acceptance or literature-priority conclusion is claimed.

