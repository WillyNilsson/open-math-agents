# Independent audit of the joint rapid-swap error estimates

11 December 2026. Reviewer: the separate weighted-row formalization agent,
ChatGPT. Project direction: Willy Nilsson.

This note audits `SHARP_JOINT_FAST_SWAP_ERROR.md`, including the completed
manuscript and its joint-limit criterion. **Finding: the full mathematical
audit passes; no substantive gap found.** This is an internal mathematical
review. It does not claim Lean verification of the full operator or
asymptotic arguments.

## 1. Reservoir-only count IAT at every density

Deleting every interior East flip leaves adjacent swaps and the heat-bath
reservoir. Let `xi_i=eta_i-c`. The space spanned by the xi_i is invariant
under that generator. For the one-particle lifetime coefficients

\[
t_i=N+\frac{(i-1)(2N-i)}{2\epsilon},
\]

the observable `u=sum_i t_i xi_i` solves the exact Poisson equation
`-L u=sum_i xi_i`. Product orthogonality gives
`<sum xi_i,u>=c(1-c) sum_i t_i`. Dividing by `Nc(1-c)` proves the exact
all-density count IAT

\[
N+\frac{(N-1)(2N-1)}{6\epsilon}.
\]

Adding the discarded positive Dirichlet terms decreases the inverse-generator
quadratic form. Thus this same expression is a valid all-density upper bound
for the full model. No dilute limiting argument is needed for this comparison.

## 2. A fixed-size coefficient bounds every finite exchange rate

The previously proved residual r is orthogonal to the exchange kernel.
For every trial h, writing Q for projection off that kernel gives

\[
2\langle r,h\rangle-\langle h,(A+\epsilon B)h\rangle
\le2\langle r,Qh\rangle-\epsilon\langle Qh,BQh\rangle.
\]

Taking the supremum proves

\[
0\le\Delta\tau_N\le a_N(c)/\epsilon,
\qquad
a_N(c)=\frac{\langle r,B^\dagger r\rangle}{Nc(1-c)}.
\]

This avoids an invalid unrestricted inverse comparison with the singular
operator B. Equivalently, the finite Schur complement has a nonnegative
reaction contribution after eliminating the count variables.

From the exact coefficient formula in the preceding package,

\[
a_N(c)\le\frac{N-3}{6c(1-c)}+\frac2{c^2(1-c)}\quad(N\ge4).
\]

The quadratic term uses `F_N<=N/(N-1)`. For the linear term, the endpoint
Green matrix has norm `(N-1)/2`, and its coefficient second moment is at
most 4/c. The N=3 bound consists only of the displayed second term;
N=2 has `a_2=(1-c)^2/2`, and N=1 has zero error.

## 3. Exact East energy on harmonic quadratic tests

For row-sum-zero unordered-pair coefficients z, write
`Q_z=sum_(i<j) z_ij xi_i xi_j`, and `v=c(1-c)`. The harmonic row condition
makes this identical to the polynomial written in uncentered occupations.
Product orthogonality gives

\[
\operatorname{Var}_i(Q_z)=v\left(\sum_{j\ne i}z_{ij}\xi_j\right)^2.
\]

For an interior site, the facilitator is `eta_(i-1)=c+xi_(i-1)`.
Using `E xi^3=v(1-2c)` and vanishing mixed centered moments gives the exact
identity

\[
\boxed{\frac{E_{\rm East}(Q_z)}{v^2}
=2c\|z\|^2+(1-c)\sum_{j>1}z_{1j}^2
 +(1-2c)\sum_i z_{i,i+1}^2.}
\]

The boundary coefficient is 1-c because its facilitator is identically one.
Each unordered pair is counted twice in the bulk norm term, and each
adjacent pair once in the third-moment term. Both factors are correct.

The East operator need not preserve the harmonic quadratic subspace.
The lower-bound proof must restrict the full resolvent variational problem
to these test functions, using their exact energy; it must not claim an
invariant restriction of the full generator.

## 4. Half-line lower bound

For finite-range separation tests z_ij=a_(j-i), harmonic projection removes
a vector with bounded squared norm as N tends to infinity. The exchange
operator, the adjacency diagonal projection and the boundary-row projection
have uniformly bounded operator norms. Their changes under this projection
are o(N). The unprojected boundary-row contribution itself is O(1).

The resulting energy per site is

\[
2c\sum_{d\ge1}a_d^2+(1-2c)a_1^2
  +2\epsilon\sum_{d\ge1}(a_{d+1}-a_d)^2.
\]

Its reflected half-line operator has endpoint diagonal `1+2epsilon`, bulk
diagonal `2c+4epsilon`, and neighboring entries `-2epsilon`.
The decaying geometric solution has ratio

\[
\rho=\frac{c+2\epsilon-\sqrt{c^2+4c\epsilon}}{2\epsilon},
\]

and endpoint Green value

\[
G_{11}=\frac1{1-c+\sqrt{c^2+4c\epsilon}}.
\]

The old projected residual coefficient tends to 1/c, and its covariance
normalization is v. Therefore the proposed lower bound is exactly

\[
\boxed{\liminf_{N\to\infty}\Delta\tau_N
\ge\frac{1-c}{c[1-c+\sqrt{c^2+4c\epsilon}]}.}
\]

Only a liminf is needed. No thermodynamic limit of the original IAT is
assumed, and finite truncations of the decaying geometric test justify
the variational supremum.

## 5. Jointly sharp upper order

For `0<c<=1/2` and `epsilon>=64/c`, the independently audited block
theorem applies to the half-rate generator: `g=c/288` is valid for
`H_(epsilon/2)`. Thus

\[
1/\sqrt{g\epsilon/2}=24/\sqrt{c\epsilon}.
\]

For N>=4 and Nc>=1, the earlier size-refined corrector bound gives

\[
\Delta\tau_N\le
\frac{192(1+\pi)}{c\sqrt{c\epsilon}}.
\]

When Nc<1, the all-rate coefficient estimate in Section 2 instead gives
`Delta tau <=13/[3c^2 epsilon]`, which is smaller than the same order
because `sqrt(c epsilon)>=8`. The N=1,2,3 cases are handled directly by
their coefficient bounds and obey the same estimate.

Conservative universal constants therefore give the valid combined claim

\[
\boxed{\frac1{8c\sqrt{c\epsilon}}
\le\sup_{N\ge1}\Delta\tau_N
\le\frac{1024}{c\sqrt{c\epsilon}}}
\]

on the stated joint domain. For the lower constant, use `1-c>=1/2`,
`sqrt(c^2+4c epsilon)<=3sqrt(c epsilon)`, and `1<=sqrt(c epsilon)`.
The upper numerical constant is deliberately larger than
`192(1+pi)`. These constants are not asserted optimal.

The density and rate powers agree on both sides. Equivalently, the
worst-size relative error `c Delta tau` has order `(c epsilon)^(-1/2)`
when c epsilon is sufficiently large, uniformly as c tends to zero.

## 6. The necessary-and-sufficient criterion and exact density envelope

For arbitrary sequences `0<c_j<=1/2`, the proposed equivalence

\[
c_j\sup_N\Delta_N(c_j,\epsilon_j)\to0
\quad\Longleftrightarrow\quad c_j\epsilon_j\to\infty
\]

checks in both directions. The upper bound applies eventually when the
product tends to infinity. If that product does not tend to infinity,
choose a subsequence bounded by M. The exact lower bound then gives

\[
c_j\sup_N\Delta_N\ge
\frac{1/2}{1+\sqrt{1/4+4M}}>0
\]

on the subsequence. This rules out convergence to zero. The argument uses
the lower bound separately at each fixed pair of parameters and does not
exchange its thermodynamic liminf with the density limit.

The additional hypothesis `N_j c_j -> infinity` gives `q_j^(N_j)->0`,
so `c_j tau_(N_j)->1` follows when `c_j epsilon_j->infinity`.
The equivalence is correctly stated for the supremum of the error over
all sizes; no necessity claim for a single arbitrary size sequence is
silently substituted.

Finally, the all-density reservoir envelope in Section 1 is attained as a
supremum because the previous fixed-N dilute-limit theorem approaches it
as c tends to zero. Thus the exact supremum over `0<c<1` equals that
envelope. No monotonicity in c is used or needed.
