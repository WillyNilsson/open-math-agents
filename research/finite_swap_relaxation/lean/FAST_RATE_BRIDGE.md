# Fast-rate residual bridge and harmonic orthogonality

Research and formalization: ChatGPT. Project direction: Willy Nilsson.

## Generic result

`FiniteSwap/FastRateLimit.lean` works in a finite-dimensional real inner-product space. Let `B` be symmetric and nonnegative. For each positive `epsilon`, suppose the symmetric full operator `H epsilon` satisfies

\[
\epsilon\langle x,Bx\rangle\le\langle x,H(\epsilon)x\rangle,
\qquad Bh=0,
\qquad H(\epsilon)h=f-Bw.
\]

The vector `w` is fixed independently of `epsilon`. These premises imply an actual Poisson solution, integrability of the actual spectral correlation, and

\[
0\le \int_0^\infty\langle f,e^{-tH(\epsilon)}f\rangle\,dt
      -\langle f,h\rangle
\le \frac{\langle w,Bw\rangle}{\epsilon}.
\]

The proof uses the already formalized finite-dimensional symmetric-operator comparison. The reference operator `epsilon • B` has the explicit residual Poisson solution `epsilon⁻¹ • w`. Energy domination puts its source `B w` in the range of `H epsilon`, so adding `h` gives a full Poisson solution. Symmetry and `Bh=0` give the trial identity `inner f h = inner h (H epsilon h)`. For any full Poisson solution `u`, the excess pairing is exactly `inner (B w) (u-h)`. Comparing this residual Poisson problem against `epsilon • B` gives the displayed upper bound. Nonnegativity follows from the variational principle. The `Tendsto` theorem uses the explicit bound and `C/epsilon → 0`.

No exchange spectral gap, exchange invertibility, full-operator invertibility, or presumed time-integrability is a premise. The operator geometry and residual corrector suffice.

### Main API

- `operator_poisson_exists_of_exchange_residual`
- `operator_poisson_exchange_residual_bounds`
- `spectral_correlation_integrable_of_exchange_residual`
- `spectral_integral_exchange_residual_bounds`
- `spectral_integral_tendsto_of_exchange_residual`

The final theorem accepts a family `H : ℝ → E →ₗ[ℝ] E`. This permits the actual configuration model to be supplied directly without first rewriting its definition into an abstract affine family.

## Actual count harmonic residual

`FiniteSwap/CountHarmonicOrthogonality.lean` polarizes the already proved actual count-trial energy. For arbitrary functions `h,g : ℕ → ℝ`, the actual product expectation satisfies

\[
\mathbb E[(h\circ K)(-L_\epsilon)(g\circ K)]
=c(1-c)\mathbb E_{J\sim\mathrm{Bin}(N,c)}
  [(J+1)\Delta h(J)\Delta g(J)].
\]

This is an identity for the actual reservoir, exchange, and facilitated generator. It is not assumed to be a conditional or averaged generator identity. Count preservation already eliminates the exchange energy.

For `g(k)=(N+1)H_k`, the proved forward difference is `(N+1)/(k+1)`. It cancels the factor `k+1` in the cross form. The binomial Stein identity, combined with the actual configuration-count pushforward law, then gives

\[
\mathbb E[(h\circ K)(-L_\epsilon)((N+1)H_K)]
=\mathbb E[(h\circ K)(K-(N+1)c)].
\]

Thus the residual `centeredCount - EastOperator epsilon harmonicCount` is orthogonal to every count function in the actual product-law pairing. These algebraic identities hold for all real `c,epsilon`; the physical restrictions enter the positive Hilbert-space representation used in the model assembly.

### Main API

- `configuration_east_count_lift_bilinear`
- `configuration_centered_count_lift_pairing`
- `configuration_east_harmonic_count_pairing`
- `configuration_harmonic_residual_orthogonal_count`
- `configuration_harmonic_residual_weighted_orthogonal_count`

## Actual-model assembly

The actual-model assembly is supplied by the root-authored modules `ConfigurationCountFibers.lean`, `ConfigurationExchangeKernel.lean`, and `FullEastFastLimit.lean`. They identify the actual exchange kernel as count-only functions, convert the proved residual orthogonality into the existence of a fixed exchange corrector `w`, and apply the generic theorem to the actual full generator. Dividing by the actual count variance gives the limiting IAT `[1-(1-c)^(N+1)]/c` and an existential fixed-size, fixed-density `C/epsilon` error bound. Final compilation and integrated CI verification of this assembly are tracked separately by the root agent; successful compilation of the two bridge modules alone is not an integrated-build claim.

This note records the mathematical bridge. Local compiler records next to each source separately record which exact source version has compiled; an unverified source must not be described as kernel checked.

## Successful local compilation

Both modules compiled with exit code 0 and no warnings using Lean 4.35.0 and the project's pinned mathlib revision `56a005855ea17e0b0958f73ec801ae140b0a1679`.

| Source | SHA256 | Elapsed seconds |
| --- | --- | ---: |
| `FiniteSwap/FastRateLimit.lean` | `e8fafb53f3dffdbf6ceab97b76a6d18121d3b47aa7cacd3f14f1564b964b7065` | 85.45 |
| `FiniteSwap/CountHarmonicOrthogonality.lean` | `6f21c8ce9a9bee133163a823bbd21edca8279766a26016c9f465f9c01b895fc5` | 101.57 |

The local compiler records and objects were retained in the scratch working directories used during development. The packaged integrated build and exhaustive axiom evidence are linked in the [current verification receipt](../verification/ALL_ALGEBRAIC_FAST_LIMIT_ACTIONS_RECEIPT.md). The two modules add thirteen proved theorem declarations. Their source contains no `sorry`, `admit`, or new axioms.
