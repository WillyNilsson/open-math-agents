# Actual faithful realization of finite atomic log-gap laws

This package constructs an actual pair of commuting positive-definite finite density matrices for every finite positive atomic log-gap law. It proves positivity, trace normalization, the actual CFC matrix logarithm and square root identities, affinity, and both modular moments. None of the matching identities is supplied as a hypothesis.

## Construction

Let the finite atom index be `iota`, with weights `p i > 0`, `sum p = 1`, and arbitrary real gaps `x i`. The matrices act on `iota × Bool`. Their diagonal entries are

\[
\rho_{i,\pm}=\frac{p_i e^{\pm x_i/2}}{2\cosh(x_i/2)},
\qquad
\sigma_{i,\pm}=\frac{p_i e^{\mp x_i/2}}{2\cosh(x_i/2)}.
\]

Both matrices are strictly positive definite, each has trace one, and they commute. The positivity is valid also when a gap is zero: that atom contributes the positive pair `p_i/2,p_i/2`.

For the actual definitions from the preceding faithful-state package,

\[
\mathcal A=\operatorname{Tr}(\sqrt\rho\sqrt\sigma),\quad
L=\log\rho-\log\sigma,\quad
M=\tfrac12\operatorname{Tr}[(\rho+\sigma)L^2],
\]

\[
T=(\log\rho)L-L(\log\sigma),\qquad
J_4=\tfrac12\operatorname{Re}\operatorname{Tr}
[\rho TT^\dagger+\sigma T^\dagger T],
\]

the source proves

\[
\mathcal A=\sum_i\frac{p_i}{\cosh(x_i/2)},\qquad
M=\sum_i p_ix_i^2,\qquad
J_4=\sum_i p_ix_i^4.
\]

The ordered polynomial `T` is computed from the actual matrix logarithms and is shown to have diagonal entries `x_i²` on both members of the pair. Thus the fourth-moment identity uses the correct modular definition. It does not insert a fourth-power identity as an assumption.

## Public API

Import `AtomicMoments`. All new declarations are in namespace `FaithfulRealization`; affinity and the moment definitions remain in namespace `FaithfulAffinity`.

`exists_atomic_realization p x hp hs` returns the actual matrices and the following conjunction, in this order:

1. `rho.PosDef`
2. `sigma.PosDef`
3. `rho.trace = 1`
4. `sigma.trace = 1`
5. `Commute rho sigma`
6. `affinity rho sigma = sum_i p_i / cosh(x_i/2)`
7. `logMoment rho sigma = sum_i p_i*x_i²`
8. `logFourthMoment rho sigma = sum_i p_i*x_i⁴`

The explicit witnesses are `atomicRho p x` and `atomicSigma p x`. `atomic_realization` exposes the same conclusions for those definitions directly.

The squared-gap interface is convenient for moment-range proofs:

```lean
theorem exists_atomic_squared_realization
    (p y : ι → ℝ)
    (hp : ∀ i, 0 < p i)
    (hs : ∑ i, p i = 1)
    (hy : ∀ i, 0 ≤ y i) :
  ∃ ρ σ : Matrix (ι × Bool) (ι × Bool) ℂ,
    ρ.PosDef ∧ σ.PosDef ∧ ρ.trace = 1 ∧ σ.trace = 1 ∧ Commute ρ σ ∧
    FaithfulAffinity.affinity ρ σ = ∑ i, p i / Real.cosh (Real.sqrt (y i)/2) ∧
    FaithfulAffinity.logMoment ρ σ = ∑ i, p i * y i ∧
    FaithfulAffinity.logFourthMoment ρ σ = ∑ i, p i * (y i)^2
```

The index assumptions are only `[Fintype ι] [DecidableEq ι]`. There is no separate nonempty assumption. Taking `iota = Fin 2` gives a fixed four-dimensional commuting realization. Zero support values are allowed; zero atom weights are not part of this interface and can instead be removed or represented by a smaller index type.

## Sources and evidence

| Source | Named declarations | Role |
|---|---:|---|
| `AtomicRealization.lean` | 28 | Scalar probabilities and cancellation; positive diagonal matrices; actual CFC logarithms; trace normalization; commutation and signed log difference. |
| `AtomicMoments.lean` | 11 | Actual square roots, affinity, second/fourth moments, and the bundled realization interfaces. |

The fresh verifier compiles both sources and an exhaustive audit. `realization_verification.json` records **39/39 audited declarations**, zero warnings, source stability, and the permitted standard three axioms. The package makes no independent priority claim and does not by itself prove the scalar attainable-range theorem or necessity of its interval.

## Reproduction

Use Lean 4.35.0 and Mathlib commit `56a005855ea17e0b0958f73ec801ae140b0a1679`. Build the preceding thermal matrix, thermal envelope, fourth kernel, fourth moment, and faithful-state packages first, then run:

```sh
python3 verify_realization.py \
  --lean-binary /path/to/lean \
  --mathlib-root /path/to/mathlib \
  --include /path/to/thermal_matrix/build/lib/lean \
  --include /path/to/thermal_envelope/build/lib/lean \
  --include /path/to/fourth_kernel/verified/lib/lean \
  --include /path/to/fourth_moment/build/lib/lean \
  --include /path/to/faithful_states/build/lib/lean
```

The verifier checks the frozen source and verifier hashes, clears only its own `build` directory, uses no source-directory object fallback, rejects forbidden proof tokens or unexpected axioms, and records the exact dependency-object hashes. The timeout defaults to 600 seconds per source.
