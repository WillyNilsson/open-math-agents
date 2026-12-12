# Independent review of the finite protected-marker hierarchy

12 December 2026. Review by a separate ChatGPT research agent from the
finite theorem's author. Project direction: Willy Nilsson.

**Result: PASS within the stated scope.** The explicit finite hierarchy,
including its polynomial cutoff threshold, has no unresolved issue in this
review. This is an internal independent mathematical review and exact-check
reproduction, not external peer review or a complete Lean formalization.

## Frozen sources

The reviewed files are in `round9/finite_hierarchy/`.

| File | SHA256 |
|---|---|
| FINITE_ALL_ALGEBRAIC_CROSSOVER.md | 2d06f62953cb01c9c4e3b68e8667a51e6c404ecaf2e125bcf266054d3dc3e27c |
| verify_finite_all_algebraic.py | 36b1a9a5e36c71502ff8a94ca182a0b38d739cdb5284fdbcc110ed3a94df5465 |
| finite_all_algebraic_results.json | 53d4a6feef5c25c73adfa07eac81b0bb0d8ce13a01584b44f74235f300b72d00 |

## Universal influence and covariance argument

The differentiated no-marker event uses r+R bits. For each differentiated
coordinate, at most one disjoint 0^s1 block must be discarded. A successful
untouched block forces a marker in both forced-coordinate configurations,
regardless of exterior bits. Thus a nonzero coordinate difference requires
all the remaining blocks to fail. This proves the claimed influence bound
without monotonicity of the no-marker event and without an extra factor
c^(-1). Coordinates in the additional R input sites to the left require
discarding no block and satisfy the same upper bound.

The grouping r=k(s+1)+j, 1<=j<=s+1, correctly covers all positive lengths,
including the short intervals. The geometric-series calculation yields

\[
\sum_{r\ge1}r|v_r'(c)|\le
\frac{536(s+1)^3}{81c^3},\qquad sc\le1/4.
\]

In particular, the first term contributes 512(s+1)^3/81 and the second
24(s+1)^3/81 after the displayed rounding. The signed finite-tail
comparison uses absolute values only after the finite and infinite sums
are subtracted. Its tail weight ell+1 is at most r, so the first length
moment suffices. No positivity assumption on the individual v_r' is
introduced.

The factorization r_j=c h_j and retained-origin shielding justify
|r_j'|<=1+c(j-1). The resulting covariance density factor 95/144 exceeds
one half. Combining this with the finite-tail bound gives

\[
-\operatorname{Cov}(K,F_N)\ge N/(4c)
\quad\text{when}\quad
Nc\ge27(s+1)^3+R_s,\quad sc\le1/4.
\]

The threshold arithmetic is correct:
27(s+1)^3+R_s>=4[536(s+1)^3/81]+R_s. The theorem is genuinely finite,
with no unexplained boundary error or interchange of density and volume.

## Actual-transition and range audit

The counted window begins at R_s+2, so every counted marker depends only
on physical bits from site 2 onward. The physical reservoir flip has
exactly zero witness increment. The auxiliary random bit at position zero
does not replace the physical fixed excitation.

The common outside anchors are independent of the full pivotal input
window. Clipping them to the two counting endpoints shortens the relevant
gap lengths. The argument preserves the full pivotal probability when
bounding birth energy. Substituting any separately proved pivotal constant
is legitimate because the later estimates use only the displayed local
probability inequality.

For swaps, the unretained-source and retained-source cases are correctly
conditioned, including the backward Palm gap and independent next bit.
The retained destination controls all subsequent edits. Every bond whose
source lies outside the counted window is handled separately by the fixed
left endpoint; its bound is already covered by the first term of B_s.
All actual bonds, both physical ends and the orientation convention are
accounted for.

The variational denominator factor 16 follows from covariance N/(4c)
and Var(K)=Ncq. The high-density patch uses the actual finite count trial,
whose factor one half is carried into C_s. The stated matching constants
and the all-size block comparison have the correct parameter ranges.

This proof can be used at a density-dependent cutoff only when its explicit
conditions are checked. In particular, R_s<=s^2 and s+1<=2s imply
27(s+1)^3+R_s<=217s^3; this is the valid input used by the separately
derived growing-cutoff theorem.

## Reproduced exact checks

A byte-identical checker copy was run in the reviewer's owned directory
`round9/growing_cutoff/finite_hierarchy_review_run/`. It passed and
reproduced the frozen results file byte for byte, with the SHA256 above.
The run covers:

- 742400 configurations and 3261696 enabled births;
- 371200 reservoir births with exactly zero increment;
- 2890496 oriented swaps, including 2093120 crossing-buffer swaps;
- 44 rational finite mean, covariance and energy cases;
- 138348 no-marker words and 1023408 coordinate pairs;
- 174898 pivotal coordinate pairs and 82609 untouched-word exclusions;
- 48 exact influence and envelope comparisons;
- rational constant checks at sixteen cutoffs;
- three exact covariance checks at the actual finite theorem thresholds,
  through N=5856.

The universal proof is supplied by the coordinate argument, geometric
summation, signed finite-tail identity and conditional transition estimates.
The finite checks are not used to extrapolate those assertions. No revision
is requested for the frozen finite theorem.
