# Independent semantic review of the finite cluster witness

12 December 2026. Separate internal ChatGPT mathematical review. Project
direction: Willy Nilsson. This note is a review of a written proof; it is
not a Lean compilation receipt, external peer review, or a novelty claim.

Reviewed source: `weak_swap/FINITE_CLUSTER_START_CROSSOVER.md`, SHA-256
`500b41833f971d0674ee2153dacfdfecb06a78b192c0bb3f986fbc71f7121e90`.
I also inspected its exact finite checker to understand the claimed
verification coverage. I did not rerun or expand that enumeration in this
review. In this note N denotes the physical number of sites, as in the
written source; the full-East Lean modules use N+1 for that number.

## Verdict

**Semantic review: PASS for the new finite covariance and energy
estimates and their variational consequence.** I found no missing finite
boundary correction or unjustified conditional independence in the run
bounds. The written proof supplies an argument for arbitrary N; the
enumerated cases are supporting evidence, not its logical substitute.

The matching lower-gap and upper-IAT inequalities in the final crossover
statement continue to depend on the earlier block and graph comparisons.
Those comparison proofs were not re-audited here. This review checks the
new upper-gap and lower-IAT witness argument and the algebra used when
combining it with the stated prior comparison bounds.

## Conditional run lengths and boundary stops

The product law remains independent outside a conditioned local pattern.
A positive geometric(q) variable counts an occupied run starting from a
specified occupied bit; a positive geometric(c) variable counts a zero
run starting from a specified zero bit. Successive complete runs have
independent geometric lengths by the independent-bit construction. The
left and right scans use disjoint bits, and their fresh extensions can
also be chosen independently.

Truncation at the right dummy mark N+1 never increases a right distance.
On the left, the only special point is the suppression of a cluster start
at site 1 because the physical boundary is excited. Replacing such a start
by the dummy mark at 0 can increase the distance by one. The displayed
bounds retain that increase:

| Actual finite distance | Dominating full-run expression | Why the offset is sufficient |
|---|---|---|
| Left of an existing start after a specified zero | U+Z+1 | Z scans zeros, U scans the preceding occupied run, and the final 1 covers suppression at site 1. |
| Left of the start removed by an enabled birth, or left of a newly inserted start after the specified pair of ones | U+2 | U begins at the specified left occupied neighbor; one unit crosses the changed site and the other covers suppression at site 1. |
| Right of a specified start | V+W | The following occupied and zero runs lead to the next start; the finite right endpoint can only shorten it. |
| Right after the forced zero in the swap insertion case, or the shifted-gap quantity after two specified zeros | W+1 | The specified local pattern accounts for the one forced-site offset. |

For the delicate birth event with all sites 1 through i-1 occupied, the
removed mark is i+1 and the previous dummy mark is 0. Its left gap is
i+1. The truncated occupied run has length i-1, so U+1 would fail on a
boundary-hitting continuation. U+2 is present in the source and does
bound this event. This is a substantive finite-boundary check.

## Local increments and moment constants

The triangular gap formula gives the enabled-birth increment LR for a
101 pattern. Conditioning on that pattern leaves the left and right
distances independent. The moment estimates

\[
 \mathbb E(U+2)^2\le12,\qquad
 q\mathbb E(V+W)^2\le\frac8{3c^2}
\]

therefore give at most 32c per interior birth site. The reservoir has
deterministic left gap 2 and contributes at most 32/3; an enabled flip
at the final site leaves this witness unchanged. N=1 is constant.

For an interior oriented exchange 10 to 01, the four outside-bit patterns
give increments `L-S`, `L+R-1`, `-LR`, and `R-A`. The run bounds yield,
respectively, conditional second moments at most

\[
 16/c^2,\quad18/c^2,\quad36/c^2,\quad10/c^2.
\]

Only the product case requires left/right independence; it has that
independence after conditioning on the four local bits. The other three
use the elementary bound `(x+y)^2 <= 2x^2+2y^2` and do not assume any
extra independence. Multiplying by the exact pattern probabilities and
using c<=1/4 gives at most 241/(8c)<32/c per interior bond.

Both end-bond calculations are valid. At the left end the new left gap
is exactly 2, giving the source's bounds 12/c and 9 for its two cases.
N=2 has only the first case, with right gap 1. At the right end, the dummy
mark stays fixed, giving increments L-1 and -L with bounds 5/c and
12c^2. No interior pattern probability is incorrectly used at an endpoint.
Counting only the reversible orientation 10 to 01 correctly absorbs the
one-half factor of the symmetric exchange Dirichlet form.

These checks justify the stated finite estimates

\[
 \mathcal E_A(F_N)\le32Nc+32/3,\qquad
 \mathcal E_B(F_N)\le32N/c.
\]

## Covariance and final variational algebra

The finite mean correctly counts one boundary interval and N-r interior
intervals of each length r. The even polynomial expression for h_r has
nonnegative coefficients in d=1-2c, proving a_r=-h'_r>=0. The infinite
series used to bound the finite remainder are legitimate at each fixed
0<c<1/2: their terms and first derivatives have geometric decay locally
in c. The omitted `(N-r)a_(r+1)` terms for r>N are nonpositive, which
establishes the inequality in the required direction.

The finite Bernoulli differentiation identity, the two generating-series
sums, and Nc>=4 then give

\[
 -\operatorname{Cov}(K,F_N)\ge N/(3c).
\]

The polynomial certificate in the source proves the final scalar
inequality on the entire interval 0<c<=1/4, not only at tested densities.

Finite East dynamics alone is irreducible for 0<c<1: fill from left to
right, then remove the desired zeros from right to left. Thus the written
Poisson variational argument also applies at epsilon=0. With Nc>=4, the
boundary constant is absorbed as
`32Nc+32/3 <= (104/3)Nc`. Substitution gives

\[
 \tau_N\ge\frac1{312q c^4+288q\epsilon c^2}
 \ge\frac1{312c^4+288\epsilon c^2}.
\]

The normalized spectral inequality `tau_N <= 1/gamma_N` gives the
corresponding gap upper bound. When epsilon>=c^2 the denominator is at
most `600 epsilon c^2`. The count trial additionally gives
`tau_N >= N/[1+(N-1)c] >= 4/(5c)` under Nc>=4. Combining these bounds
with the stated prior lower-gap comparison produces the displayed
minimum/maximum crossover statements with constants 600 and 9216.

The conclusions concern the specified kinetic model and the displayed
parameter range. This witness does not give a matching order for
epsilon much smaller than c^2, and the new cluster argument remains a
written proof rather than a complete Lean formalization.
