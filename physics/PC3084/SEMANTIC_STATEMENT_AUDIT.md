# Semantic mapping to the registered PC-003084 statement

This is a source-level audit of the concrete construction and the registered
definitions. It is separate from the final compiler/comparator result.

## Explicit family

Let the experiment index be `m`, so the registered number of sites is `N=m+2`.
All sites have dimension two. Set

\[
c=\log 2+\pi/2,\qquad
n_m=2\left\lfloor\frac{\log(m+2)}{2c}\right\rfloor+1.
\]

`ChainIndexFit.chain_le_available_edges` proves `n_m ≤ m+1` for every m, including
m=0, so no small-size exception is required. `TransferIndex.oddRound_positive`
and `oddRound_odd` prove that every active separation is strictly positive and
odd. The selected sites are 0 and `n_m`; both probes are the concrete Pauli X.

On edge k between sites k and k+1, use

\[
w_{m,k}=\frac4{n_m}\sqrt{(k+1)(n_m-k)},
\]

where the subtraction inside the square root is natural-number subtraction.
Consequently every edge with `k≥n_m` has exactly zero weight. The physical
Hamiltonian is

\[
H_m=-\frac12\sum_{k=0}^{m}w_{m,k}
  (X_kX_{k+1}+Y_kY_{k+1}).
\]

The first `n_m+1` sites form the active path; all later sites are spectators.

## Registered admissibility conditions

| Registered condition | Concrete witness and checked interface |
|---|---|
| Every local dimension is positive | Constant dimension 2 in `OfficialFamily.weightedChainFamily`. |
| Distinct selected sites | `ChainIndexFit.endpoint_ne_zero`; the initial site is 0. |
| Local probes have L2 operator norm 1 | `AdmissibilityBounds.norm_local_X`; the module uses `Matrix.Norms.L2Operator`. |
| A fixed locality order and Hermitian Hamiltonians | Order 2; `chainHamiltonian_isHermitian` and `OfficialLocality.chainHamiltonian_isTwoLocal`. |
| Uniform extensive upper bound | `‖H_m‖ ≤ 4(m+1) ≤ 4(m+2)`, with positive constant 4. |
| Uniform microscopic local-commutator upper bound | Constant 16, through `chain_local_commutator_le_sixteen`, for every local complex matrix of norm at most one. |

`OfficialLocality.official_onSite_eq` identifies the concrete tensor embedding
with the actual registered `onSite`. `official_embed_tensor` and
`chainHamiltonian_isTwoLocal` use the actual finite-subset `IsKLocal` definition.
The norm bounds do not silently substitute an entrywise, Frobenius, or different
operator norm. The local commutator quantifier includes non-Hermitian local
matrices, exactly as the registered definition does.

## Dynamics and thermal normalization

The registered Heisenberg convention is `exp(+itH) * A * exp(−itH)`.
`DynamicsBridge` and `ChainThermal` use this same convention. For the concrete
Jordan–Wigner annihilators the commutator closure is negative, so their coefficient
propagator is `exp(−itK)`. `ChainMatrix.quadratic_coefficient` proves that this
quadratic Hamiltonian is exactly the displayed negative XX+YY spin Hamiltonian.

The coefficient matrix is supported on indices at most `n_m`. The spectator
block is therefore preserved by exponentiation; `propagator_zero_after` proves
the required zero entries instead of assuming they stay zero.

The endpoint probe commutator is derived as

\[
D_m(t)=(\overline{u_m(t)}-u_m(t))P_m,
\]

where `P_m` is active-segment parity. It is unitary and commutes with H. The
standalone weighted-path amplitude is proved by `DickeCompression` from actual
hypercube/layer matrices:

\[
u_m(t)=(-i)^{n_m}\sin(4t/n_m)^{n_m}.
\]

Since `n_m` is odd, this amplitude is purely imaginary. Thus the exact Gibbs
correlator is

\[
C_m(t)=4\sin(4t/n_m)^{2n_m}.
\]

The thermal argument uses the registered factors
`exp((-(2*(T:ℂ))⁻¹) • H)` and `exp((-(T:ℂ)⁻¹) • H)` with their exact complex
coercions. `GibbsThermal` proves the half-factor square identity, conservation
through exponentiation, and positivity/nonzeroness of the actual partition trace.
It then cancels that trace exactly. No infinite-temperature approximation or
assumed normalization is involved. The final choice is the strictly positive
temperature T=1; totalized division at T=0 is not used by the counterexample.

## Quantitative early-window conditions

The scalar response in `ScalarWindow` is the same sine-power expression, with

\[
a_m=4e^{-cn_m},\qquad
t_m=n_m\pi/16,\qquad
\Delta_m=n_m^{1/4}/4,\qquad \lambda=8.
\]

The interval is `[t_m−Δ_m,t_m+Δ_m]`. The completed scalar theorem proves exactly
the registered quantifier order: for every positive tolerance, eventually in m,
both inequalities hold at every time in that entire interval. It includes:

- Positive fixed rate 8.
- Fixed positive constants bounding `a_m` above and below by constants times
  `1/(m+2)`, not `1/n_m`.
- A fixed positive microscopic time below every eventual left endpoint.
- Ordered endpoints and interval length tending to infinity.
- Uniform relative exponential-fit error tending to zero.
- Uniform absolute correlator size tending to zero on the same intervals.

The rate comparison at T=1 is strict: `2π < 8`, using `π<4`.

## Scope of the resulting claim

The registered statement asks for growth of one selected pair of single-site
probes. It does not require that a positive fraction of sites participate, that
all probe pairs have the same behavior, that all two-site couplings are nonzero,
or that the energy norm have an extensive lower bound. Its locality definition
permits supports anywhere; it does not demand nonzero interactions at every
pair. Therefore the short active path with spectators is within those exact
hypotheses.

The resulting mathematical claim is a counterexample to that registered
quantitative formulation. It does not establish extensive many-body scrambling
or failure of a stronger formulation with additional dynamical or factorization
assumptions. The active subsystem is only of logarithmic size in the total site
count, and the window is an engineered endpoint-transfer window.

## Final assembly review

`EngineeredTransfer.inclusion_intertwining` now proves the spectator inclusion,
and `engineered_chain_correlator` identifies the actual larger-chain Gibbs
correlator with the stated scalar response. The inspected `FullCounterexample`
source selects the explicit family, T=1, and rate=8; proves equality of correlator
functions at every experiment and real time; and applies the exact quantitative
window predicate. No substantive mismatch was found in that statement mapping.

The completed modular theorem and generated standalone registered theorem both
compile under the exact Lean 4.35.0 pins. Their axiom closure contains only
`propext`, `Classical.choice`, and `Quot.sound`; neither unfinished target
declaration imported during development is used by the completed proof.

The original, unmodified task checker has also completed successfully in the
local environment on the standalone source with SHA-256
`b8f7b863d0917b8917ba3ba0bcfc7a848d4a3f7264568ce3f11844145049c38a`.
It accepted the registered counterexample alternative and returned `valid: true`,
level `A`, milestone `L3`, and score `1`, after the definition/statement comparison,
axiom check, and exported-proof kernel replay. The actual command, literal verdict,
and execution receipt are recorded in [CHECKER_STATUS.md](CHECKER_STATUS.md).
This successful local checker execution is distinct from a hosted Judge run,
Physics Commons acceptance, or independent human peer review.
