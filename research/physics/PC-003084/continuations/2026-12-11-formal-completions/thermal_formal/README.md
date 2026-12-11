# Formal thermal-overlap moment theorem

**11 December 2026.** This package formalizes the complete scalar and finite
Boltzmann-spectrum argument of the earlier written thermal-overlap theorem.
It uses Lean 4.35.0 and mathlib revision
`56a005855ea17e0b0958f73ec801ae140b0a1679`.

## The theorem

Let the finite, nonempty energy list be `E : ι → ℝ`, let the inverse
temperature `β` be any real number, and let every transition intensity
`d : ι × ι → ℝ` be nonnegative. Define the actual Boltzmann probabilities

$$p_i=\frac{e^{-\beta E_i}}{\sum_j e^{-\beta E_j}},\qquad
W_{ij}=\frac{p_i+p_j}{2}d_{ij},$$

$$R=\sum_{ij}W_{ij},\qquad V=\sum_{ij}W_{ij}(E_i-E_j)^2,\qquad
Q=\sum_{ij}\sqrt{p_i}\sqrt{p_j}\,d_{ij}.$$

For `R > 0`, `ThermalOverlap.gibbsOverlap_moment_lower` proves

$$\frac{R}{\cosh\left(\frac{|\beta|}{2}\sqrt{V/R}\right)}\le Q,$$

and `gibbsOverlap_upper` proves `Q ≤ R`. If `V ≤ K² R` and `K ≥ 0`,
`gibbsOverlap_of_moment_le` proves

$$\frac{R}{\cosh(|\beta|K/2)}\le Q.$$

The normalized corollary assumes `R = 1`, giving the sharp sech-shaped
lower bound. Zero intensity is handled separately, and
`symmetricMass_eq_zero_iff` proves that `R = 0` is equivalent to all
intensities vanishing. No symmetry of `d`, normality assumption, row-sum
condition or column-sum condition is used in the moment theorem.

## What Lean derives

1. `y ↦ 1 / cosh(sqrt y)` is convex on the complete closed half-line.
   The proof computes the first two derivatives on the positive interior.
   Its curvature numerator is nonnegative by an explicitly proved derivative
   inequality. Continuity handles zero, so no Taylor expansion is assumed.
2. The arbitrary finite weighted Jensen inequality gives the optimized
   second-moment bound. The proof does not assume convexity or Jensen's
   desired conclusion as a hypothesis.
3. The Gibbs identity is derived directly from exponential and square-root
   algebra. Positivity of the partition function and normalization of the
   probabilities are proved.
4. The complete finite Boltzmann-spectrum lower and upper bounds follow.
5. A two-level spectrum `±κ/2` and a swap intensity have exactly `R = 1`,
   `V = κ²`, and `Q = 1 / cosh(βκ/2)`. This is exact saturation at every
   finite real inverse temperature, including zero and degeneracies.

All 48 named declarations in the two source modules are included in the
axiom audit. The allowed transitive axioms are precisely `propext`,
`Classical.choice`, and `Quot.sound`. The source scan rejects `sorry`,
`admit`, new `axiom` declarations and `native_decide`.

## Scope and the matrix bridge

Taking `d_ij = ‖D_ij‖²` gives the energy-basis statement for an arbitrary
complex transition matrix. These two source modules themselves use finite
real spectra and intensities. They do not silently assume that a general
matrix has already been diagonalized, and they do not themselves identify
these spectral sums with a basis-independent `CFC.sqrt` trace.

Any companion matrix formalization has a separate source and audit for
that additional connection. The distinction matters when citing
which theorem has been checked. The formal theorem here is complete within
its stated finite spectral model; it is not a new Physics Commons problem
resolution or a literature-priority claim.

## Reproduce

With a compatible Lean binary and the pinned mathlib checkout and cached
dependencies, run

```bash
python3 verify_thermal.py --lean-binary /path/to/lean \
  --mathlib-root /path/to/mathlib
```

The runner compiles both source files into its own output directory,
generates the exhaustive axiom audit from the source inventory, compiles
that audit, and verifies all declared dependencies. It checks that the
source files remained unchanged throughout the run. No private checker or
network operation is required by the runner.

The machine-readable result is `thermal_verification.json`; the complete
axiom output is `ThermalAxiomAudit.log`.

## Provenance and credit

This formalizes the [previously published written argument](https://github.com/WillyNilsson/open-math-agents/blob/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-003084/continuations/2026-12-11-multiple-completions/thermal_overlap/THERMAL_OVERLAP_THEOREM.md).
The established symmetric/Wightman spectral relation is credited there to
Parker et al., *A Universal Operator Growth Hypothesis*, arXiv:1812.08657v5,
section VIII.1, equations (59)–(61). It is not cited as stating the optimized
moment inequality.

The formal convexity and Jensen APIs are from mathlib's
`Mathlib/Analysis/Convex/Deriv.lean` and
`Mathlib/Analysis/Convex/Jensen.lean` at the pinned revision. These primary
sources were read directly during development.

Willy Nilsson directed the research. ChatGPT performed the mathematics,
formalization and internal checks. Original formal code is Apache-2.0;
original explanatory text is CC BY 4.0; dependencies retain their licenses.
