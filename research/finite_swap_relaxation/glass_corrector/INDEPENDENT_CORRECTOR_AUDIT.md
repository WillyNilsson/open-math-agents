# Independent audit of the size-uniform fast-swap corrector

**Date:** 11 December 2026. **Reviewer:** the separate Yang–Mills / uniform-gap
research agent. **Object:** `UNIFORM_FAST_SWAP_CORRECTOR.md`, with independent
exact checks of the pair-space identities and half-line resolvent.

**Verdict:** no substantive error found. The written proof establishes the
stated size-uniform upper bound and the thermodynamic lower bound, conditional
on the separately supplied uniform spectral-gap theorem. Together they give
the claimed optimal square-root exponent for the worst-size total-count
correlation error at fixed density. This is not formal proof-assistant
verification or external expert acceptance.

The audit specifically targeted hidden powers of N, canonical-sector
normalizations, factors of two in the graph energy, and invalid exchanges of
limits. The checks below were done independently of the author's verifier.

## 1. Residual and sector decomposition

The enabled birth count is
\(K+1-\eta_1-\eta_N-\sum_i\eta_i\eta_{i+1}\). Applying the full East
generator to \(NH_K\) therefore gives exactly

\[
r=K-\alpha_K\left(\eta_1+\sum_i\eta_i\eta_{i+1}\right)
  -\beta_K\eta_N.
\]

The coefficient definitions in the note are correct. Every count sector has
zero residual mean. Since exchanges annihilate the count Poisson solution,
expanding \(f=H_\epsilon u_0+r\) yields the exact error identity without
an approximation or a missing cross term.

For the pair coefficients
\(w_{ij}=\mathbf1_{j=i+1}-(t_i+t_j)/(N-2)\), I checked the row sums and
the identity

\[
\sum_{i<j}(t_i+t_j)\eta_i\eta_j
=(K-1)\sum_it_i\eta_i.
\]

These give precisely the linear coefficients \(\ell_1,\ell_N\) in the
note. The row-zero pair space is orthogonal on every slice to the constants
and linear functions. Adjacent transpositions preserve it, so the exchange
resolvent has no hidden cross term between the two displayed degrees.

## 2. Canonical covariances and binomial factors

For the pair covariance, the ordered coefficient sums for coincident,
one-site-overlapping, and disjoint pairs are respectively
\(z\cdot z'\), \(-2z\cdot z'\), and \(z\cdot z'\).
Combining the three falling-factorial occupancy probabilities gives exactly

\[
\sigma_2(k)=\frac{(k)_2(N-k)_2}{(N)_4}.
\]

There is no missing factor of two from using unordered pairs. The linear
factor \(\sigma_1=k(N-k)/[N(N-1)]\) also has the correct normalization.

The bound \(\alpha_k^2\sigma_2(k)\leq N/(N-1)\) holds pointwise on
the only nonzero sectors, \(2\leq k\leq N-2\), before taking a binomial
expectation. For the endpoint coefficients, the note's estimates
\(|\ell_1|,|\ell_N|\leq N/k\), \(\sigma_1\leq k/N\), and
\(N\mathbb E[K^{-1}\mathbf1_{K>0}]\leq2/c\) give the advertised
\(4/c\) bound. In particular, rare small-count sectors have not been
discarded.

A minor completeness convention was requested: summands involving
\(\alpha_K\sigma_2(K)\) or \(\alpha_K^2\sigma_2(K)\) at \(K=0\)
should explicitly be defined as zero, or the sums should start at \(K=1\).
The residual vanishes at \(K=0\); this is a notation issue, not a change to
any estimate.

## 3. Pair-space corrector and path-flow estimate

The exact pair-distance identity

\[
B_2d=-2q+b
\]

has the correct sign and boundary terms. The boundary vector b is additive
and is removed by the harmonic projection. Thus

\[
\langle w,B_2^\dagger w\rangle
=\frac{(N-1)(N-3)}6,
\qquad \|w\|^2=N-3.
\]

For the local spreading construction, paths in the left half keep the
first particle fixed and move the second; paths in the right half keep the
second particle fixed and move the first. Distinct paths therefore use
distinct exclusion-graph edges, including at the midpoint. A target pair
can receive mass from at most one source of each type, giving multiplicity
at most two. The path length restriction keeps every target inside the
finite graph.

The exact squared flow is

\[
(N-1)\sum_{j=1}^{m-1}\left(\frac{m-j}{m}\right)^2
=\frac{(N-1)(m-1)(2m-1)}{6m}.
\]

The pair Laplacian energy counts each undirected edge once, so this is the
correct normalization for the flow Cauchy–Schwarz inequality. Pairing its
two terms against \(s\langle z,B_2z\rangle\) and \(g\|z\|^2\)
before applying Cauchy–Schwarz produces the stated sum of constants. No
extra factor two is needed.

I also checked the parameter split. When \(s>g\) and
\(m=\lceil\sqrt{s/g}\rceil\) fits inside half the chain, the constant
4 follows. If it does not fit, \(N<4\sqrt{s/g}\) and the exact
pseudoinverse energy supplies a stronger bound than required. When
\(s\leq g\), the elementary norm bound suffices. Thus the proof covers
every positive g,s and does not silently assume N is large.

### Independent exact computation

I built the two-particle exclusion graph from particle moves, separately
from the author's formulas, for N=4,5,8. For every allowed spreading length
in those examples I verified, using exact rational arithmetic:

- The distance identity and norm \(N-3\).
- The pseudoinverse energies \(1/2,4/3,35/6\), respectively.
- Every path edge exists and is used by only one source.
- Flow divergence equals the adjacent-source vector minus its spread vector.
- The exact flow energy and the target squared-norm bound.

All assertions passed. The general proof, rather than these examples,
establishes size uniformity.

## 4. Endpoint resolvents and the upper theorem

The reflected path eigenvectors have endpoint weight at most \(2/N\),
and the nonconstant eigenvalues obey
\(2(1-\cos(\pi j/N))\geq4j^2/N^2\). The decreasing-summand integral
bound consequently gives exactly \(\pi/(2\sqrt{gs})\).

Cauchy–Schwarz on the two endpoint columns introduces the factor two
accounted for in the note's \(4\pi\) term. Combining the coefficient
expectations with the pair-space bound yields
\(4N/\sqrt{gs}+4\pi/(c\sqrt{gs})\), before division by the count
variance \(Nc(1-c)\). The separate N=1,2,3 treatments are valid.

The use of the companion gap theorem is logically sound:
\(H_\epsilon=H_{\epsilon/2}+(\epsilon/2)B\geq gI+(\epsilon/2)B\).
Its g is independent of N and tends to a positive constant at fixed c as
\(\epsilon\to\infty\). There is no circular dependence on the corrector
theorem.

## 5. Thermodynamic lower bound

The Dirichlet-form ordering \(A\leq A_{\rm hb}\) is valid for this East
generator, and inversion has the direction used in the note. Under product
measure a harmonic pair polynomial is a pure degree-two polynomial in
\(\eta_i-c\), with norm \(v^2\|z\|^2\) and heat-bath eigenvalue two.
This establishes the projected residual coefficient

\[
\theta_N=\frac{\mathbb E[\alpha_K\sigma_2(K)]}{v^2}
\]

and every factor in the lower bound. The pointwise bound
\(0\leq\alpha_k\sigma_2(k)\leq1\) and the law of large numbers justify
\(\theta_N\to1/c\); this does not rely on treating the count as
deterministic inside an unbounded integrand.

For finite-range separation coefficients, the additive Gram matrix is
exactly \((N-2)I+\mathbf1\mathbf1^T\). Bounded row sums therefore give
an O(1) squared norm for the removed additive component. The pair graph has
maximum degree four, so \(\|B_2\|\leq8\). Harmonic projection commutes
with the Laplacian, making the corresponding energy correction O(1).
These estimates justify all three normalized variational limits.

The count \(2(N-d-1)\) of edges between separations d and d+1 is correct.
The limiting variational problem therefore has mass two and separation
jump rate \(2\epsilon\). Its endpoint Green function is

\[
\frac1{1+\sqrt{1+4\epsilon}}.
\]

I independently substituted the geometric candidate into both its endpoint
and bulk resolvent equations and checked the identities symbolically.
Finite truncations converge in both required norms, validating its use in
the supremum. The resulting lower constant is
\((1-c)/\{c[1+\sqrt{1+4\epsilon}]\}\), as stated.

Only a liminf in N is needed. The proof does not assume existence of a
thermodynamic limit of the original correlation integral. Combining this
liminf with the all-N upper bound proves the square-root order of the
supremum; it is not an unsupported interchange of limits.

## 6. Fixed-size coefficient and scope

The off-count Schur complement gives the stated leading fixed-N coefficient
\(\langle r,B^\dagger r\rangle/[Nv]\). The endpoint pseudoinverse
entries and pair energy agree with the preceding calculations.
\(F_N\to(1-c)^2\), while the linear contribution stays bounded, giving
\(a_N(c)/N\to(1-c)/(6c)\). This independently excludes a uniform
O(1/\epsilon) estimate.

The conclusions are correctly restricted to the total-count equilibrium
correlation integral at fixed density. They do not give a process-level
count approximation uniform in size, a bound uniform as c tends to zero,
or a result about molecular glass formation. Within those stated limits,
the new quantitative completion passes this review.
