# Finite count dynamics: equilibrium, conjugation, and the actual time integral

11 December 2026. Project direction: Willy Nilsson. Mathematical derivation,
formalization and writing: ChatGPT, GPT-6 Astra Pro.

## Completed formal statement

For every positive natural `N` and every real `0<c<1`, the code now proves
the following generator-defined equilibrium correlation integral:

\[
\frac{1}{Nc(1-c)}\int_0^\infty
\sum_{k=0}^N\binom Nk c^k(1-c)^{N-k}(k-Nc)
\bigl(P_t(K-Nc)\bigr)(k)\,dt
=\frac{1-(1-c)^N}{c}.
\]

Here `P_t` is constructed in the code and proved to have identity initial
condition, the semigroup law, and the actual finite count-generator equation

\[
\frac{d}{dt}P_t f=L(P_t f),
\]

where

\[
(Lf)(k)=\frac{c(N-k)(k+1)}N\,[f(k+1)-f(k)]
+\frac{(1-c)k^2}N\,[f(k-1)-f(k)].
\]

The operator is defined directly on `Fin (N+1)` with the appropriate endpoint
terms removed. Its equality with the previously defined finite generator is
proved. The final normalized-integral theorem has only the physical size
and density hypotheses. No target correlation formula, Poisson identity,
spectral conclusion or stationary law is assumed as an input hypothesis.

The integral is an actual Lean Lebesgue integral over `Set.Ioi 0`.
Integrability is proved, including the treatment of zero eigenmodes.

## Five modules and their roles

| Module | New theorem declarations | Formal contribution |
|---|---:|---|
| `BinomialPoisson` | 25 | Explicit binomial law, normalization, positivity, detailed balance, stationarity, Stein identities, mean, variance and exact Poisson quadratic form |
| `WeightedJump` | 9 | Invertible square-root-weight embedding, Euclidean weighted-pairing identity, actual conjugated jump linear operator, symmetry, positivity and Poisson transfer |
| `WeightedLinear` | 7 | The same conjugation for a general linear operator with proved weighted self-adjointness and positivity; reusable by configuration models |
| `CountHamiltonian` | 15 | Explicit finite count rates, agreement with the actual generator, physical symmetric positive operator, Poisson vectors, exact inner products and the actual correlation integral |
| `CountFlow` | 6 | Original observable-coordinate flow, initial condition, semigroup, actual-generator derivative, weighted correlation identification and final normalized integral |

These modules contain 62 declarations altogether. They also use the existing
`CountChain` module and the new root modules `Reversible` and
`SpectralPoisson`. The latter constructs the flow from the actual operator's
spectral theorem and proves the integral/Poisson identity. The independent
`SpectralUniqueness` root module gives global uniqueness of the conjugated
operator ODE.

## What makes the operator connection concrete

The finite jump rates are defined as the two allowed nearest-neighbor rates
on `Fin (N+1)`. Their nonnegativity and binomial detailed balance are proved.
`finiteCount_jumpOperator` then proves that the finite jump operator is
exactly minus `finiteCountGenerator`, including its boundary conventions.

With `pi(k)` equal to the explicit binomial weight, the code defines

\[
(Wu)(k)=\sqrt{\pi(k)}u(k),\qquad
H=W(-L)W^{-1}.
\]

Strict positivity of every binomial weight in the physical parameter range
makes the inverse valid. The square-root factors are retained exactly; no
small-probability sector is removed. Reversibility proves that `H` is a
symmetric positive linear map on `EuclideanSpace ℝ (Fin (N+1))`.

The actual harmonic potential `u(k)=N H_k` satisfies the actual Poisson
equation. Its weighted vector therefore satisfies `H(Wu)=W(K-Nc)`. The code
computes the source vector's squared norm as `Nc(1-c)` and the source/potential
inner product as `N(1-c)[1-(1-c)^N]`. The root's spectral integral theorem
then gives the displayed integral.

`CountFlow` returns to the original observable coordinates through `W^(-1)`.
The derivative is proved in those coordinates, not only asserted after a
change of basis. Its equilibrium weighted correlation is formally identified
with the Euclidean correlation used by the spectral proof.

## Boundaries of this result

The completed theorem concerns the finite averaged count chain with the
displayed rates. It does not formalize the limit from the full East-plus-swap
configuration process as the swap rate tends to infinity. That averaging
limit is a separate argument in the written package.

The finite correlation is expressed in the standard generator-semigroup
form. The code does not construct a probability measure on sample paths.
Its operator evolution, original-generator ODE, equilibrium weights and time
integral are explicit and proved. The broader density-dependent block theorem,
size-uniform rapid-swap error and molecular-glass interpretation remain
outside this finite count theorem.

## Local compilation evidence

All five sources compiled with Lean 4.35.0 and pinned mathlib revision
`56a005855ea17e0b0958f73ec801ae140b0a1679`. Local compiler receipts are kept
beside the sources. The authoritative publication status is the root's clean
GitHub build and exhaustive source-derived axiom audit.

| Module | Source SHA-256 | Successful local compiler time |
|---|---|---:|
| `BinomialPoisson` | `899a72176315433770d0c00131b9a60da37976cb059299ae568951b6f0a1ae99` | 39.289 s |
| `WeightedJump` | `b57296b0496a316943b3b12f2f51012c19c810329668d293d2e86fddf457f27e` | 5.341 s |
| `WeightedLinear` | `ab79005feba032997e1f5f0239ce2c79942d5511c2b222db8607dae72700dd2d` | 5.181 s |
| `CountHamiltonian` | `e890eefac8490b1f90037930d2c40cb2e166ae662550c716e2167b4993dec0bc` | 6.287 s |
| `CountFlow` | `62bd90ec0c819af259609730098ce6c1dae2d8022b939f33aa4a9a2a39d1b4dc` | 6.903 s |

The only remaining local diagnostics were harmless unused-variable and
deprecated-tactic warnings in three modules. No mathematical statement was
weakened to repair a compiler failure, and no new axiom or unfinished proof
was introduced.
