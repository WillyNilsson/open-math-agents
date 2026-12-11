# Centered affinity bounds for actual quantum states

**11 December 2026. Formal status: four proof modules, 51 named declarations, fresh build and exhaustive standard-axiom audit PASS, zero warnings.**

This package formalizes the weighted-block extension that was written in the preceding round. The statements concern actual finite complex density matrices, their canonical positive square roots and Hermitian logarithms, and actual normalized matrix Gibbs states. No simultaneous diagonalization of the two states is assumed.

## Main state theorem

For positive-definite matrices rho and sigma of trace one, let

\[
L=\log\rho-\log\sigma,\qquad
\mathcal A(\rho,\sigma)=\operatorname{Re}\operatorname{Tr}(\sqrt\rho\sqrt\sigma).
\]

The preceding faithful-state package proves that the trace is real, so this is the usual quantum affinity. For every real c, the new theorem proves

\[
\boxed{\mathcal A(\rho,\sigma)\ge
\cosh(c/2)\operatorname{sech}(\|L-cI\|_{\rm op}/2).}
\]

The declaration is `CenteredAffinity.faithful_affinity_centered_norm_bound`. `centeredLog` is literally `FaithfulAffinity.logDifference rho sigma - (c : Complex) • I`; the norm is the Hilbert-space L2 operator norm. The main state theorem permits an arbitrary finite index type and eliminates the empty case using trace one.

The proof constructs the literal Hermitian matrix

\[
H_c=\operatorname{diag}(-\log\rho+cI/2,-\log\sigma-cI/2)
\]

and the actual block-swap unitary. It proves its exponential and half exponential, partition function `2 cosh(c/2)`, and regularized swap overlap `A/cosh(c/2)`. It also proves

\[
\|[H_c,U]\|_{\rm op}=\|L-cI\|_{\rm op}.
\]

That norm identity comes from an explicitly defined injective duplicate-block star-algebra map and the matrix C* identity. It is not a hypothesis. The final inequality applies the previously verified actual Gibbs-unitary theorem to these matrices.

## Actual spectral endpoints

The package defines `spectralMin` and `spectralMax` as the minimum and maximum of the actual finite Hermitian eigenvalues. Their average is `spectralCenter`; their difference is `spectralWidth`. These definitions require nonempty dimension. The source proves the exact norm identity

\[
\|A-\operatorname{spectralCenter}(A)I\|_{\rm op}
=\operatorname{spectralWidth}(A)/2
\]

using the isometric continuous functional calculus, bounds on every spectral value, and an actual extremal eigenvalue. No spectral endpoint or norm formula is supplied as an assumption.

For the logarithmic difference L, the formal consequences are

\[
\mathcal A(\rho,\sigma)\ge
\frac{\cosh((\lambda_{\max}(L)+\lambda_{\min}(L))/4)}
{\cosh((\lambda_{\max}(L)-\lambda_{\min}(L))/4)}
\ge \operatorname{sech}(\operatorname{osc}(L)/4).
\]

The corresponding declarations are `faithful_affinity_spectral_ratio_bound` and `faithful_affinity_spectral_width_bound`.

## Actual Gibbs-state comparison

For arbitrary Hermitian H and K on the same nonzero finite-dimensional space, and **every real inverse temperature beta**, the package uses

\[
\rho_{H,\beta}=e^{-\beta H}/Z_H.
\]

It proves positive definiteness and the exact CFC logarithm

\[
\log\rho_{H,\beta}=-\beta H-\log(Z_H)I.
\]

For every real scalar r it then proves

\[
\mathcal A(\rho_{H,\beta},\rho_{K,\beta})
\ge\operatorname{sech}(|\beta|\|H-K-rI\|_{\rm op}/2).
\]

The stronger `gibbs_centered_ratio_bound` retains the additional numerator
`cosh((log Z_K-log Z_H-beta r)/2)`. Choosing the actual spectral midpoint of H−K gives

\[
\boxed{\mathcal A(\rho_{H,\beta},\rho_{K,\beta})
\ge\operatorname{sech}(|\beta|\operatorname{osc}(H-K)/4).}
\]

This is `CenteredAffinity.gibbs_spectral_width_bound`. The spectral width is computed from the actual Hermitian matrix H−K. Zero temperature parameter, scalar perturbations, and negative beta are included without a separate limiting argument.

## Source map and exact scope

| Module | What it proves |
|---|---|
| `CenteredAffinity.lean` | Literal weighted block construction, exponentials, partition function, exact commutator operator norm |
| `CenteredAffinityMain.lean` | Actual overlap, any-center state theorem, and its numerator-free consequence |
| `GibbsCentered.lean` | Actual Gibbs logarithm and positive definiteness, normalization shift, scalar-centered Gibbs comparison |
| `SpectralCentered.lean` | Actual spectral extrema, exact midpoint norm, faithful-state endpoint bounds, Gibbs spectral-width bound |

The preceding written note supplies sharp two-level examples and the trace-distance consequence through Fuchs–van de Graaf. **This package does not formalize those sharpness examples or the trace-distance inequality.** It also does not extend the logarithm theorem to singular density matrices, assert a bound for every Petz order, or establish novelty. Its earlier finite numerical checks are supplementary evidence; the formal results above follow from these Lean proofs.

Some exponential identity proofs use a local alternative matrix-norm instance solely to access Mathlib's exponential API. Every norm in the stated bounds and the duplicate-block isometry is explicitly the Hilbert-space L2 operator norm.

## Reproduction

The toolchain is Lean 4.35.0 with Mathlib commit `56a005855ea17e0b0958f73ec801ae140b0a1679`. Build the earlier prerequisite, thermal-matrix, and faithful-state packages first. The only imported research module is the frozen `FaithfulAffinityAll`, which transitively imports `ThermalUnitaryBound`; no other round-nine research package is needed.

Run the portable verifier with your installed paths:

```bash
python3 verify_centered.py \
  --lean-binary "$LEAN_BINARY" \
  --mathlib-root "$MATHLIB_ROOT" \
  --include "$PREREQUISITE_OLEANS" \
  --include "$THERMAL_MATRIX_OLEANS" \
  --include "$FAITHFUL_STATE_OLEANS" \
  --timeout 600
```

The verifier pins its own source and all four proof sources, clears its own build output, compiles all four modules in order, and generates an exhaustive `#print axioms` audit. It rejects forbidden proof tokens, hash changes, incomplete audits, unexpected axioms, and warnings. Its import path does not use this source directory or development outputs as a fallback. The parent aggregate verifier is responsible for fresh-building prerequisite packages.

`centered_verification.json` records **51/51 declarations audited**, no missing audits, no unexpected axioms, and zero warnings. Every audited declaration uses only `propext`, `Classical.choice`, and `Quot.sound` or a subset of them. `source_manifest.json` pins the reusable proof inputs; `artifact_manifest.json` pins this completed package, including documentation, the local receipt, and logs. Historical dependency paths in the receipt identify that run, not fixed requirements for reproduction.

Willy Nilsson directed the research. ChatGPT performed the derivation and formal implementation. These results have not been independently refereed and no priority claim is made.
