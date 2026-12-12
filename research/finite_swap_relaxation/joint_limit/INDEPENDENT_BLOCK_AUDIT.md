# Independent audit of the density–swap block comparison

11 December 2026. Reviewer: the separate weighted-row formalization agent,
ChatGPT. Project direction: Willy Nilsson.

**Finding:** no substantive mathematical gap found in
`JOINT_CROSSOVER_BLOCK_PROOF.md`. The proof supports the stated all-size bound
`gap >= c/288` for `0<c<=1/2` and `epsilon>=32/c`, and consequently the
matching crossover orders in its stated regime. This is an internal
mathematical review, not external acceptance or a Lean certificate for the
whole theorem.

## 1. Canonical swap comparison

I independently derived the complete-transposition induction. Conditional
on one occupation variable, the within-class variance uses the induction
hypothesis on n-1 sites. Swapping the occupied conditioned site with a
uniformly chosen zero gives the stated coupling between conditional laws.
The cross energy equals `n p(1-p)` times its mean squared difference, so
the conditional-means variance is at most that energy divided by n.

After averaging the conditioning coordinate, each transposition appears
in n-2 internal collections and two cross collections. The coefficient is
exactly `2(n-2)/[n(n-1)]+2/n^2 <= 2/n`. This deliberately nonsharp induction
does prove the claimed complete-transposition Poincare bound.

The adjacent word for a transposition at separation d has length 2d-1
and uses each underlying edge at most twice. Invariance of the canonical
law under every intermediate permutation gives the bound `E_ij <= 4d`
times the intervening edge energies. I checked

\[
\sum_{i\le r<j}(j-i)=nr(n-r)/2\le n^3/8.
\]

Thus the total congestion factor is n^3/2, and the canonical adjacent-swap
gap is at least 1/n^2. There is no missing Dirichlet factor of two.

## 2. Closed count chain and arbitrary-count cross bound

Conditional averaging gives

\[
b_k=ck(n-k)/n,\qquad d_k=qk(k-1)/n.
\]

For gradient weights `h_k=1/[k(k+1)]`, the death contribution cancels
in each interior weighted gradient row. The remaining quotient is
`c k(n+1)/[n(k+2)] >= c/3`. The omitted bottom deletion supplies the
additional nonnegative term 2q/n. At the top, b_n=0. The gradient map is
an isomorphism from count functions modulo constants to all count gradients,
so all nonzero count eigenvalues are covered.

For arbitrary count gradients, the decomposition

\[
QAu=a_kQ_w-a_k\lambda_k e_1+(b'_k-a_k\lambda_k)e_n
\]

has the correct endpoint signs and coefficients. I independently divided
the exact quadratic-sector energy by both directional count conductances.
Using detailed balance, their bounds are qn/3 and cn/3, and they sum to
n/3 times the count energy. Rare small-count sectors are retained.

For the linear part, the endpoint Green matrix has norm `(n-1)/2`, and
the coefficient estimate `ell_1^2+ell_n^2 <=3a^2 lambda^2+2b'^2` yields
the two directional constants 3q and 4c. Their sum is at most 4. Thus
the total is at most `(n/3+4) E_count <= (4n/3) E_count` for n>=4.
The n=3 quadratic space vanishes; n=2 gives the direct ratio c/4.

The subsequent Young inequality gives

\[
E_H(f)\ge\tfrac12 E_A(Pf)+\tfrac\epsilon2 E_B(Qf)
\]

when epsilon>=16n/3. Therefore the active-sector gap is at least
`min(c/6,epsilon/(2n^2))`. The extra hypothesis nc<=16 gives the
advertised c/6. There is no use of the desired global gap inside this step.

## 3. Reservoir block

The resampling route moves coordinate i to site 1, performs one heat-bath
resampling, then reverses the swaps. Its final state is exactly the original
configuration with only coordinate i resampled. Every intermediate marginal
is product Bernoulli(c), including those after the independent new value
has been inserted.

Weighted Cauchy–Schwarz with reservoir resistance one and swap resistance
1/epsilon gives `R_i=1+2(i-1)/epsilon`. Each edge is traversed twice.
Summing the coordinate tensorization inequalities gives the conservative
factor `2n(1+2n/epsilon)` multiplying the reservoir-plus-swaps energy.
The gap bound is therefore valid for every observable and every density.
Here each displayed swap energy is understood to have unit swap rate;
the factor epsilon is explicit.

## 4. Heterogeneous coarse projector

I independently evaluated the inhomogeneous empty-set coefficients. For
vacancy probabilities `q_i=s^2,q_j=t^2`, the weighted cut row is exactly

\[
\frac{(1-s^2)t+s(1-t^2)}{1-s^2t^2}-1
=-\frac{(1-s)(1-t)}{1+st}.
\]

Under q_i,q_j<=1/2, both square roots are at most 3/4 and their product is
at most 1/2. Thus each cut supplies at least 1/24 of contraction.
The reservoir supplies at least 1/4. Deletion into the empty subset removes
a positive matrix entry and strengthens the row bound. The centered
empty-set basis is complete, exactly as in the previous homogeneous proof.

The extension to full block Hilbert spaces also checks. Each edge ground
space lies in the product of the two distinguished block subspaces.
Every orthogonal-complement pattern is invariant. A pattern with a defective
block receives identity from an incident edge, or from the reservoir for
a single block. It therefore has energy at least one. The only remaining
sector is precisely the inhomogeneous coarse-qubit chain.

## 5. Partition, overlap and final constants

For m=ceil(1/c), `1<=mc<=3/2`. When N>=2m, only the last block is
enlarged by the remainder, so an adjacent union has length strictly below
3m and density product nc<=9/2. The condition epsilon>=32/c implies all
closed-block hypotheses with margin.

The first block has length exactly m. The reservoir estimate gives at
least 32c/105, hence at least c/6. Each physical edge is counted at most
twice in the sum of local Hamiltonians; the reservoir is counted once.
Consequently the factor c/12 before the coarse Hamiltonian is justified.

The product-vacancy probability of every block is at most
`q^m <= 1/(1+mc) <= 1/2`. The coarse gap 1/24 therefore gives c/288.
For N<2m, direct reservoir comparison gives the stated 8c/57 bound and
includes the one-site case.

Monotone operator comparison supplies the all-epsilon minimum bound.
Combining it with the earlier exact count-IAT and empty-interval lower
bounds gives the stated min/max crossover laws. The order epsilon~1/c is
therefore both necessary and sufficient for an all-size O(1/c) count IAT,
with the necessity interpreted in the large-system low-density regime.

No additional expensive numerical tests were performed for this review.
