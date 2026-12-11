# Bounded adjacent-terminology priority search

**Date:** 11 December 2026. **Public manuscript reference:** commit `218e918a72199090028be41cbbe7aad8a7308823`. No manuscript changes were made.

## Result

**A concrete exact scalar predecessor was found.** The scalar lemma is a consequence of Furuta's 2004 generalized Kantorovich results, not just related to that literature. The full Hilbert-distance statement is consequently a short combination of previously published inequalities. I did not locate an inspected primary paper explicitly presenting that combination as a quantum Chernoff/Hilbert theorem, or explicitly stating the log-difference-width strengthening. This bounded search does not establish priority for either quantum formulation.

| Target | Finding |
|---|---|
| Minimum of the optimized scalar constant at order one half | Explicit in Furuta (2004), Theorem 1 and Remark 1, printed p.322. |
| General-measure scalar lemma in the manuscript | Direct consequence of Furuta (2004), Theorem 3(ii), printed p.327, applied to a multiplication operator. |
| Quantum Hilbert-distance Chernoff bound | Follows by combining that predecessor with the established Petz/maximal-overlap comparison; this is our deduction, not an assertion that Furuta's paper names this quantum consequence. |
| Quantum log-difference-width bound | Follows by combining the same predecessor with Stahl and Golden–Thompson; no separately explicit prior statement was located in the inspected sources. |

## Exact parameter mapping

Use `κ` for the multiplicative endpoint ratio, reserving `h=log κ` for Hilbert distance. Furuta defines the constant

\[
K(\kappa,s)=\frac{\kappa^s-\kappa}{(s-1)(\kappa-1)}
\left[\frac{s-1}{s}\frac{\kappa^s-1}{\kappa^s-\kappa}\right]^s.
\]

His Theorem 1 establishes the minimum at `s=1/2`; Remark 1 gives

\[
K(\kappa,s)\ge K(\kappa,1/2)
=\frac{2\kappa^{1/4}}{1+\sqrt\kappa}
=\operatorname{sech}\!\left(\frac{\log\kappa}{4}\right).
\tag{A}
\]

Theorem 3(ii) gives, for a positive invertible bounded operator `aI≤T≤bI`, a unit vector `v`, and `0<s<1`,

\[
\langle T^s v,v\rangle\ge K(b/a,s)\langle Tv,v\rangle^s.
\tag{B}
\]

**Our specialization to the manuscript:** on `L²(μ)`, take multiplication by `e^u` as `T` and the constant function `1` as `v`. Probability normalization makes `v` a unit vector, and the exponential-mean hypothesis gives `⟨Tv,v⟩=1`. The bounds are `a=e^m`, `b=e^M`. Equations (A)–(B) give the entire general-measure scalar lemma, including continuous measures. There is no finite-support restriction in the operator theorem.

The manuscript's intermediate hyperbolic factor is the same constant. Setting `κ=e^(2x)` and expanding the exponentials gives

\[
K(e^{2x},s)=
\frac{[\sinh((1-s)x)/(1-s)]^{1-s}
      [\sinh(sx)/s]^s}{\sinh x}.
\tag{C}
\]

Thus the AM–GM/convexity argument independently derives the known scalar estimate. It is not evidence that the estimate itself is new.

## What this yields for the quantum statements

For `T=σ^(-1/2)ρσ^(-1/2)`, diagonalize `T` with eigenvalues `t_i`, set `q_i=⟨u_i|σ|u_i⟩`, and apply (B) to the diagonal matrix of `t_i` and the unit vector with entries `sqrt(q_i)`. Since `Σq_i=Σq_it_i=1`, it gives

\[
\operatorname{Tr}(\sigma T^s)\ge K(b/a,s).
\]

The known comparison in Hiai–Mosonyi (2017), Example 4.5, or the elementary preparation construction plus Lieb, then gives

\[
Q_s(\rho,\sigma)\ge K(e^h,s)\ge\operatorname{sech}(h/4).
\]

For the log-width route, the Stahl measure has `κ=e^D`, so the same reasoning yields the stronger order-dependent intermediate bound

\[
Q_s(\rho,\sigma)\ge Z(s)\ge K(e^D,s)
\ge\operatorname{sech}(D/4).
\]

These combinations are mathematical deductions from the cited prior results. Whether either combination has already appeared under other terminology remains unresolved by this search.

## Primary sources inspected

1. **Takayuki Furuta (2004)**, *Basic properties of the generalized Kantorovich constant … and its applications*, Acta Sci. Math. (Szeged) **70**, 319–337. [Journal-hosted primary PDF](https://acta.hu/download.phtml?id=2785). Exact matches: Theorem 1/Remark 1, p.322; Theorem 3(ii), p.327. The printed publication year is 2004; search-index crawl timestamps are not publication dates.

2. **Jadranka Mićić, Josip Pečarić, Jurica Perić (2013)**, *Refined converses of Jensen's inequality for operators*, J. Inequal. Appl. **2013:353**, published 29 July 2013. [Primary article](https://link.springer.com/article/10.1186/1029-242X-2013-353). Appendix 1, Lemma 14(iv), repeats the lower bound by the half-order constant and credits the 2005 Mond–Pečarić monograph, Theorem 2.54(iv). This led to the earlier primary source above.

3. **Masaru Tominaga (2022)**, *Log-convexity of generalized Kantorovich function*, Mathematical Inequalities & Applications **25**, 647–657, DOI `10.7153/mia-2022-25-40`. [Primary PDF](https://files.ele-math.com/articles/mia-25-40.pdf). Equations (1.3)–(1.5) reproduce the reverse power inequalities; the paper attributes the symmetry `K(h,p)=K(h,1−p)` to Furuta and studies log-convexity. This is corroborating operator-inequality provenance, not an explicitly named Chernoff result.

4. **Masatoshi Fujii, Yuki Seo, Masaru Tominaga (2002)**, *Golden–Thompson type inequalities related to a geometric mean via Specht's ratio*, MIA **5**, 573–582. [Primary PDF](https://files.ele-math.com/articles/mia-05-57.pdf). Theorem 4.1 controls exponential means using a common spectral interval for the two input operators. That hypothesis differs from controlling only the width of their difference; the inspected statements are not the manuscript's `D` theorem.

5. **Igal Sason (2015)**, *Tight Bounds for Symmetric Divergence Measures and a Refined Bound for Lossless Source Coding*. [Author-hosted primary manuscript](https://webee.technion.ac.il/people/sason/symmetric_divergence_measures.pdf). Proposition 2 and Corollary 1, printed p.4, give a sharp **lower** bound on classical Chernoff information at fixed total variation. This is a different constraint and direction from the desired upper bound at fixed likelihood-ratio span.

6. **Frank Nielsen (2022)**, *Revisiting Chernoff Information with Likelihood Ratio Exponential Families*, [primary arXiv PDF](https://arxiv.org/pdf/2207.03745). The retrieved material concerns exponential-family geometry and Gaussian examples. Targeted in-document searches did not locate Hilbert or Kantorovich terminology. I did not identify an exact width-bound match there; this is not a comprehensive exclusion of every equivalent consequence of the paper.

The already inspected Hiai–Mosonyi, Stahl, and Rey-Bellet sources retain the roles described in the manuscript review. The quantum comparison and the log-width representing measure are established inputs.

## Unresolved lead and search limits

The search also located **Yuki Seo (2022), *The quantum ♮α-Rényi divergence of real order*, J. Math. Phys. 63, 072203**, DOI `10.1063/5.0076889`, and a 2023 erratum. The primary article and erratum were inaccessible through the retrieval tool. Their full statements were **not inspected**, and they are not being cited as an exact match or ruled out. This is a concrete remaining lead because the indexed abstract mentions generalized Kantorovich constants and divergence bounds.

This was a bounded search of 28 queries, plus targeted primary-source reads, across these groups:

- Generalized Kantorovich constant + `1/2`, minimum, Furuta, Theorem 2.54, and log-convexity.
- Kantorovich + Chernoff, Chernoff information, quantum, Rényi, Golden–Thompson, and BMV.
- Chernoff information + bounded likelihood ratio, ratio range, and upper bound.
- Hilbert/projective + Rényi bound, Chernoff bound, and cosh/sech.
- Quantum Chernoff + spectral width, spectral diameter, log-width, and log cosh.
- Exact title search for the Seo divergence paper and direct publisher retrieval attempts.

## Recommended attribution

The manuscript should replace “adjacent generalized Kantorovich literature” with a precise acknowledgment: **the scalar lemma is a corollary of Furuta's generalized Kantorovich inequality and the minimum formula in his 2004 paper; the displayed hyperbolic proof is an alternative derivation.** The quantum results can still be presented with their complete proofs and sharpness, while identifying them as consequences of established inputs and leaving publication priority unestablished. It would be inaccurate to describe the scalar estimate as a new theorem or to infer that no previous quantum proof exists from this search.
