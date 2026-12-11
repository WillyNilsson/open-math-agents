# Spectral counting and Rényi entropy: a formal two-way bridge

**11 December 2026.** This package completes a general finite-spectrum bridge relevant to the small-index Rényi entropy questions in PC-5540. Four Lean modules prove the conversion from spectral counting bounds to entropy bounds, the converse exponential Markov bound, and an equivalence for arbitrary families of finite spectra with dimensions that may vary across the family. Zero eigenvalues are allowed.

This is a completed conditional mathematical framework. The counting estimate for the actual evolution of an interacting chain remains a separate problem. No solution of the full PC-5540 challenge or claim of literature priority is made.

## Exact statements

Let `p_i >= 0` be any finite probability vector, with `sum_i p_i = 1`. Define the inclusive counting function on its positive support and the Rényi entropy in natural logarithm units by

\[
N(x)=\#\{i:p_i>0,\ -\log p_i\le x\},\qquad
E_\alpha(p)=\frac{\log\sum_i p_i^\alpha}{1-\alpha}.
\]

The zero weights make no contribution to the moment for positive index. The formal proof derives the equality between the full moment and its restriction to positive support; it does not treat `log 0` as a physical energy.

### 1. Square-root counting gives inverse-index entropy

For `0 < alpha <= 1/2` and `A >= 0`, if

\[
N(x)\le e^{A+B\sqrt{x}}\quad\text{for every }x\ge0,
\]

then

\[
\boxed{E_\alpha(p)\le 2A+2\log2+\frac{B^2}{\alpha}.}
\]

The formal theorem actually permits arbitrary real `B`; the usual nonnegative case is included. Before simplifying the factor `1/(1-alpha)`, the positive-support theorem proves for every `0 < alpha < 1`:

\[
E_\alpha(p)\le
\frac{\log2+A+B^2/(2\alpha)}{1-\alpha}.
\]

Main declaration: `SpectralCounting.finite_spectrum_renyi_sqrt`.

### 2. Two-thirds counting gives inverse-square-index entropy

For `A,B >= 0` and `0 < alpha <= 1/2`, if

\[
N(x)\le e^{A+Bx^{2/3}}\quad(x\ge0),
\]

then

\[
\boxed{E_\alpha(p)\le2A+2\log2+
\frac{32B^3}{27\alpha^2}.}
\]

The unsimplified positive-support bound is

\[
E_\alpha(p)\le
\frac{\log2+A+16B^3/(27\alpha^2)}{1-\alpha}.
\]

Main declaration: `SpectralCounting.finite_spectrum_renyi_twoThirds`.

### 3. Entropy gives a counting bound

For every `alpha > 0`, `alpha != 1`, and every real `x`, the same actual finite probability vector satisfies

\[
\boxed{N(x)\le
\exp\{\alpha x+(1-\alpha)E_\alpha(p)\}.}
\]

This is an exponential Markov bound proved from the finite sum defining the moment. No counting premise is assumed.

Main declaration: `SpectralCounting.countPositive_le_renyi`.

### 4. A quantitative converse and a uniform equivalence

Suppose `C >= 0`, `D > 0`, and for every `0 < alpha <= 1/2` one has

\[
E_\alpha(p)\le C+D/\alpha.
\]

Then, for all `x >= 0`,

\[
\boxed{N(x)\le\exp\{C+2D+2\sqrt D\sqrt x\}.}
\]

The proof uses the explicit admissible index

\[
\alpha=\frac{\sqrt D}{2\sqrt D+\sqrt x},
\]

so the optimization is formalized, including `x=0`.

The strongest theorem quantifies over an arbitrary family parameter `k` and an arbitrary finite index type `V(k)`. Thus Hilbert-space dimensions may differ across the family. It proves the equivalence between:

- the existence of common `A,B >= 0` such that every family member satisfies `N_k(x) <= exp(A+B sqrt(x))` for all `x >= 0`;
- the existence of common `C >= 0`, `D > 0` such that every member satisfies `E_alpha(p_k) <= C+D/alpha` for all `0 < alpha <= 1/2`.

The forward construction takes `C=2A+2log2`, `D=B^2+1`. The reverse construction takes `A=C+2D`, `B=2sqrt(D)`. The harmless added `1` ensures a strictly positive `D`, including when the original counting coefficient vanishes.

Main declarations: `SpectralCounting.sqrt_count_of_uniform_renyi` and `SpectralCounting.uniform_sqrt_counting_iff_inverse_index_entropy`.

## What the proof actually connects

`SpectralCounting.lean` defines finite energy counts and proves the exact finite Laplace identity

\[
\sum_i e^{-\alpha e_i}
=\alpha\int_{\mathbb R}e^{-\alpha x}\#\{i:e_i<x\}\,dx.
\]

For nonnegative energies the integrand vanishes on `x <= 0`. The strict count in this integral is bounded by the inclusive count in the final hypotheses. Integrability and the exchange of a finite sum with the integral are proved from Mathlib's improper exponential integral; no integral identity is a premise.

An exponential envelope `N_<(x) <= exp(C+alpha*x/2)` gives the partition bound `sum exp(-alpha*e_i) <= 2exp(C)`. The square-root and two-thirds estimates follow from explicit algebraic majorants. The latter is proved using positivity of

\[
(3\alpha y-4B)^2(3\alpha y+2B),\qquad y=x^{1/3}.
\]

`RenyiCounting.lean` connects these actual sums to normalized positive probabilities and their entropy. `FiniteSpectrum.lean` removes strict positivity by passing to the actual positive support. `CountingConverse.lean` derives and optimizes the reverse inequality.

## Relation to quantum dynamics and existing work

A finite density matrix supplies such a probability vector through its eigenvalues; applying this package to a dynamical problem requires a bound on those actual eigenvalues. The present formalization is stated for finite probability spectra. It does not contain a new matrix spectral theorem, partial-trace construction, or a proof that a chain's evolving Schmidt weights satisfy the counting hypothesis.

For context, Toniolo and Bose establish linear-in-time growth of fixed-index Rényi entropies for one-dimensional systems with strictly local interactions, starting from product states. Their theorem and hypotheses are available in [arXiv:2408.00743v4](https://arxiv.org/abs/2408.00743v4), published in *Physical Review X* **15**, 031046 (2025). The bridge here concerns uniform control as the index approaches zero, and provides an explicit spectral formulation of that remaining task. Its analytic ingredients are standard finite-sum and exponential-tail arguments; no novelty claim is attached to their formalization.

## Verification and reproduction

The package contains **four proof-source modules and 44 distinct named declarations**, including definitions and supporting lemmas. Every named declaration is in `EntropyAxiomAudit.lean`. This is an audit inventory, not a count of separate research results.

Tools are pinned to Lean **4.35.0**, compiler commit `eb6cafb7290e8bd5f2937522d8d804f58f02bafc`, and Mathlib revision `56a005855ea17e0b0958f73ec801ae140b0a1679`. With that compiler and the corresponding Mathlib cache installed, run:

```bash
python3 verify_entropy.py \
  --lean-binary /absolute/path/to/lean-4.35.0-linux/bin/lean \
  --mathlib-root /absolute/path/to/mathlib
```

The runner verifies frozen source hashes, clears its own build output, compiles all four modules from source, regenerates and compiles the complete axiom audit, rejects compiler warnings and forbidden proof tokens, checks for source drift, and writes `entropy_verification.json`. All output logs are retained in `verification_logs/`. No prior project modules, private task definitions, or precompiled project proofs are required.

The only permitted foundational axiom dependencies are `propext`, `Classical.choice`, and `Quot.sound`.

**Attribution:** Willy Nilsson directed the research. ChatGPT performed the derivation, formalization, implementation, and internal checks. Original code is Apache-2.0; original explanatory text is CC BY 4.0; dependencies retain their existing licenses.
