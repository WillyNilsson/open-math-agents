# Formal convexity of the fourth-moment thermal kernel

Project direction: Willy Nilsson. Mathematics and formalization: ChatGPT.

The two source modules establish convexity of

\[
h(y)=\frac{1-\operatorname{sech}\sqrt y}{y}\quad(y>0),
\qquad h(0)=\frac12,
\]

on the full closed half-line `[0,infinity)`. They also establish convexity of the scaled kernel

\[
h_c(y)=\frac{1-\operatorname{sech}(c\sqrt y)}{y},
\qquad h_c(0)=\frac{c^2}{2},\qquad c\ge0,
\]

including `c=0`. The definitions are total real functions; their claimed convexity and continuity domain is the nonnegative half-line.

## Stable public interface

All declarations are in namespace `ThermalOverlap`.

```lean
def fourthKernel (y : ℝ) : ℝ
def scaledFourthKernel (c y : ℝ) : ℝ

theorem continuousOn_fourthKernel :
  ContinuousOn fourthKernel (Set.Ici (0 : ℝ))

theorem convexOn_fourthKernel :
  ConvexOn ℝ (Set.Ici (0 : ℝ)) fourthKernel

lemma scaledFourthKernel_eq {c : ℝ} (hc : 0 ≤ c)
    {y : ℝ} (_hy : 0 ≤ y) :
  scaledFourthKernel c y = c^2 * fourthKernel (c^2*y)

theorem convexOn_scaledFourthKernel {c : ℝ} (hc : 0 ≤ c) :
  ConvexOn ℝ (Set.Ici (0 : ℝ)) (scaledFourthKernel c)
```

The simplification lemmas `fourthKernel_zero`, `fourthKernel_of_ne`, `scaledFourthKernel_zero`, and `scaledFourthKernel_zero_scale` expose the endpoint and formula cases.

## Proof structure

`FourthKernelCurvature.lean` differentiates an explicit hyperbolic expression four times. Its fourth derivative is nonnegative using `x <= sinh x` and `x^2 <= 2*(cosh x-1)`. Four derivative-monotonicity steps then establish nonnegativity of the original curvature numerator.

`FourthKernel.lean` proves the exact second-derivative identity on the positive half-line using the previously verified derivatives in `ThermalScalar`. It handles continuity at zero through the exact identity

\[
h(y)=\frac{\operatorname{dslope}(\sinh,0)(\sqrt y)^2}
{\cosh\sqrt y(\cosh\sqrt y+1)}\qquad(y\ge0).
\]

Here `dslope` fills in the derivative at the coincident arguments, so its numerator at zero is exactly one and its denominator is exactly two. This avoids an appeal to an unformalized asymptotic expansion. A standard second-derivative criterion then supplies convexity on the closed half-line. Scaling follows from `h_c(y)=c^2*h(c^2*y)` with an explicit zero-scale case.

The proof uses no probabilistic representation. The independent written Brownian proof and elementary proof appendix remain valid, but neither is imported as an assumption.

## Reproduction and audit

The pinned environment is Lean 4.35.0 and Mathlib commit `56a005855ea17e0b0958f73ec801ae140b0a1679`. The only project dependency is `ThermalScalar.olean`, built from the earlier published scalar development.

```bash
python3 verify_fourth_kernel.py \
  --lean-binary /path/to/lean-4.35.0/bin/lean \
  --mathlib-root /path/to/mathlib \
  --include /path/to/compiled/thermal_scalar
```

The verifier requires explicit toolchain and dependency paths. It checks `source_manifest.json` against the exact two-file source allowlist and their SHA256 hashes, clears its own `verified` output directory, compiles both new modules afresh, prints the axioms of every named definition/lemma/theorem in those modules, and rejects any dependency outside `propext`, `Classical.choice`, and `Quot.sound`. It records the source hashes, dependency hashes, compiler version, compilation logs, and per-declaration audit in `kernel_verification.json`. It rejects the source directory and the package's development/verification output directories as supplied import fallbacks. The per-module timeout defaults to 600 seconds and is adjustable with `--timeout`.

The completed local audit compiled both source modules with no warnings and audited all 35 named declarations. Their axiom union was exactly the standard three above, with no missing audits or source drift. The verifier's subsequent portability and manifest guards were checked separately without rerunning the expensive proof compilation; the proof sources themselves are unchanged.

`run_lean.py` is a development helper accepting a source filename and the same three required path options; use `verify_fourth_kernel.py` for the fresh build and axiom audit.
