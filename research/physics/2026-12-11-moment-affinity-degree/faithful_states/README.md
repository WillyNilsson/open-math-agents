# Arbitrary faithful-state quantum affinity

This package formalizes lower and upper bounds on quantum affinity for arbitrary positive-definite finite density matrices. It uses Mathlib's actual CFC matrix logarithm and canonical positive square root. No common eigenbasis, spectral formula, transition weights, or moment matching is supplied as a hypothesis.

The package contains **two proof modules and 75 named declarations**. `faithful_verification.json` records a fresh build and an exhaustive standard-axiom audit of the frozen sources. Mathematical novelty is not asserted.

## Main lower bound

For positive-definite complex matrices `rho` and `sigma`, each with trace one, define

\[
L=\log\rho-\log\sigma,\qquad
M=\tfrac12\operatorname{Tr}[(\rho+\sigma)L^2],\qquad
A=\operatorname{Tr}(\sqrt\rho\sqrt\sigma).
\]

`FaithfulAffinity.faithful_state_affinity` proves

\[
A\ge \frac1{\cosh(\sqrt M/2)}
\ge \frac1{\cosh(\|L\|/2)},\qquad A\le1.
\]

The norm is the Hilbert-space operator norm on finite complex matrices. The Lean trace expressions use their real parts. Separate declarations prove that both traces have zero imaginary part, so this is exactly the real-valued mathematical statement. This quantity is quantum affinity; it is distinct from the trace norm used in the definition of Uhlmann fidelity.

The final theorem takes an arbitrary finite index type with decidable equality. It does not impose a separate nonempty-dimension hypothesis: trace-one normalization excludes the empty case inside the proof. The two positivity hypotheses are actual `Matrix.PosDef` statements. The states need not commute.

## Fourth modular-moment upper bound

Write `P = log rho` and `Q = log sigma`, and define the ordered product

\[
T=PL-LQ=P^2-2PQ+Q^2,
\qquad
W=\tfrac12\operatorname{Tr}[\rho TT^\dagger+\sigma T^\dagger T].
\]

`FaithfulAffinity.faithful_state_affinity_fourth_bounds` proves the two-sided interval

\[
\frac1{\cosh(\sqrt M/2)}
\le A\le
1-\frac{M^2}{W}
\left[1-\frac1{\cosh\left(\frac12\sqrt{W/M}\right)}\right].
\]

The package also proves `W >= 0` and `M² <= W`. This is the fourth **modular** moment derived from the ordered logarithmic products. It is not replaced by `Tr[(rho+sigma)L⁴]/2`, which would generally be a different expression for noncommuting states.

The upper formula includes vanishing moments using Lean's totalized real division. When `M = 0`, its deficit term is zero and the upper bound is `A <= 1`. There is no positive-moment hypothesis in the final two-sided theorem. The package does not formalize an equality classification or the complete range of affinities at fixed moments.

## Explicit matrix reduction

On the doubled index type, define

\[
H=\begin{pmatrix}-\log\rho&0\\0&-\log\sigma\end{pmatrix},
\qquad
U=\begin{pmatrix}0&I\\I&0\end{pmatrix}.
\]

The source proves the following identities from the actual positivity and normalization hypotheses:

1. `H` is Hermitian and `U` is an actual permutation unitary.
2. At inverse temperature one, the partition function is exactly two and the Gibbs density is `diag(rho,sigma)/2`.
3. The actual half-Gibbs exponential is `diag(sqrt rho,sqrt sigma)/sqrt 2`.
4. The ordinary symmetric response of `U` is exactly one.
5. The first commutator is `diag(-L,L) U`. Both squared moduli equal `diag(L²,L²)`, and its symmetric Gibbs moment is exactly `M`.
6. The regularized Gibbs overlap of `U` is exactly `A`.
7. The double commutator is `diag(T,T†) U`. Both squared moduli equal `diag(TT†,T†T)`, and its symmetric Gibbs moment is exactly `W`.

The previously checked Gibbs moment theorem gives the first lower bound. Independently, the package proves `0 <= M <= norm L ^ 2` using the two actual density matrices and the established matrix trace-response estimate. Monotonicity of cosh gives the norm lower bound. The Gibbs upper theorem gives `A <= 1`. The new checked fourth-moment matrix theorem gives the more informative upper bound and the feasibility constraint `M² <= W`.

## Sources and principal declarations

The lower proof is consolidated into one source to avoid repeated imports of the full pinned Mathlib environment. It contains five documented sections.

| Source | Content |
|---|---|
| `FaithfulAffinityAll.lean` | 58 declarations: actual log/root identities; direct-sum and swap algebra; moment positivity and norm comparison; all Gibbs matching identities; lower/norm/ordinary-upper bounds; reality of traces. |
| `FaithfulFourth.lean` | 17 declarations: ordered `T`, double commutator and fourth-moment matching, fourth-moment upper bound, nonnegativity, feasibility, trace reality, and the final two-sided theorem. |

| Declaration | Exact role |
|---|---|
| `FaithfulAffinity.exp_half_log_eq_sqrt` | Proves `exp((1/2) log rho) = sqrt rho` for actual positive-definite matrices. |
| `FaithfulAffinity.logHamiltonian_gibbs` | Derives the actual block Gibbs density from the matrix exponential and traces. |
| `FaithfulAffinity.logHamiltonian_trace_moment` | Derives the first commutator's actual trace response `M`. |
| `FaithfulAffinity.logHamiltonian_overlap` | Derives the actual affinity as the swap's regularized Gibbs overlap. |
| `FaithfulAffinity.logMoment_le_norm_sq` | Proves `M <= norm L ^ 2` directly from the actual states. |
| `FaithfulAffinity.faithful_state_affinity` | Complete lower-chain theorem and ordinary upper bound. |
| `FaithfulAffinity.orderedLogSecond_expanded` | Exposes `T=P²-2PQ+Q²` without commuting the logarithms. |
| `FaithfulAffinity.logHamiltonian_trace_fourthMoment` | Derives the double commutator's actual trace response `W`. |
| `FaithfulAffinity.logMoment_sq_le_fourthMoment` | Proves actual-state moment feasibility `M² <= W`. |
| `FaithfulAffinity.faithful_state_affinity_fourth_bounds` | Complete actual-state second/fourth-moment interval. |

## Reproduction

Use Lean 4.35.0 and Mathlib commit `56a005855ea17e0b0958f73ec801ae140b0a1679`. Build the existing thermal-matrix and thermal-envelope packages, followed by the new fourth-kernel and fourth-moment packages. Supply their compiled object folders through repeated `--include` arguments:

```sh
python3 verify_faithful.py \
  --lean-binary /path/to/lean \
  --mathlib-root /path/to/mathlib \
  --include /path/to/thermal_matrix/build/lib/lean \
  --include /path/to/thermal_envelope/build/lib/lean \
  --include /path/to/fourth_kernel/verified/lib/lean \
  --include /path/to/fourth_complete/build/lib/lean
```

The verifier checks the frozen source manifest, clears only this package's generated build directory, compiles both sources and an exhaustive declaration audit, checks the audit against `propext`, `Classical.choice`, and `Quot.sound`, and writes `faithful_verification.json`. It records the dependency-object hashes and does not use this source directory's old object files as an import fallback.

`MATHEMATICAL_REVIEW.md` explains the assumptions, factors of two, operator-norm convention, and exact limits of the results. The independent collaborator review is maintained separately at the continuation level.
