# A finite-size weak-swap crossover with a uniform density-size threshold

12 December 2026. Project direction: Willy Nilsson. Mathematical derivation,
proof, exact verification code and writing: ChatGPT. This is a written
theorem for the specified kinetic model; it is not a full Lean formalization
or a claim of mathematical priority.

## 1. Result

Consider the N-site East chain with fixed excited left boundary eta_0=1,
creation rate c eta_(i-1), removal rate (1-c) eta_(i-1), and adjacent
exchanges at rate epsilon. The exchanges leave the original flip clocks
unchanged. Let gamma_N be the full spectral gap and tau_N the normalized
equilibrium integrated correlation of K=sum_i eta_i. The equilibrium law
is independent Bernoulli(c), and the variance of K is Nc(1-c).

For every positive integer N and parameters

\[
0<c\le\frac14,\qquad Nc\ge4,\qquad\epsilon\ge0,
\]

the cluster-start witness of the preceding note proves the **finite-size**
bounds

\[
\boxed{\tau_N(c,\epsilon)\ge
\frac1{312c^4+288\epsilon c^2},\qquad
\gamma_N(c,\epsilon)\le312c^4+288\epsilon c^2.}
\tag{1}
\]

In particular, when epsilon>=c^2,

\[
\boxed{\tau_N\ge\frac1{600\epsilon c^2},\qquad
\gamma_N\le600\epsilon c^2.}
\tag{2}
\]

Combining this with the already established all-size block lower bound and
the direct count-observable variational bound gives, under
`0<c<=1/4`, `epsilon>=c^2`, and **`Nc>=4`**,

\[
\boxed{\frac1{9216}\min(c,\epsilon c^2)
\le\gamma_N\le600\min(c,\epsilon c^2),}
\tag{3}
\]

\[
\boxed{\frac1{600}\max\{c^{-1},(\epsilon c^2)^{-1}\}
\le\tau_N\le9216\max\{c^{-1},(\epsilon c^2)^{-1}\}.}
\tag{4}
\]

Thus the new weak-swap range has a uniform finite-size threshold. These
statements apply directly to joint sequences in N, c and epsilon satisfying
the displayed conditions. There is no thermodynamic-limit assumption or
interchange of a density limit with a volume limit. The earlier bulk
constant 128 can still be preferable when only liminf/limsup bounds are
needed; the new universal finite constant is deliberately conservative.

## 2. The same witness, with finite rather than asymptotic estimates

Put q=1-c, p=cq, and d=q-c=1-2c. Define

\[
\sigma_i=\eta_i(1-\eta_{i-1}),\qquad
F_N=\sum_{1\le a\le b\le N}
\mathbf1\{\sigma_a=\cdots=\sigma_b=0\}.
\tag{5}
\]

The fixed boundary makes sigma_1=0. If the marked starts are
j_1<...<j_m, append j_0=0 and j_(m+1)=N+1. With g(r)=r(r-1)/2,

\[
F_N=\sum_{a=0}^m g(j_{a+1}-j_a).
\tag{6}
\]

The endpoints in (6) only count intervals; they add no physical transition.
The proof below establishes two explicit, uniform finite estimates:

\[
\boxed{-\operatorname{Cov}(K,F_N)\ge\frac{N}{3c}
\quad\text{when }0<c\le1/4,\ Nc\ge4,}
\tag{7}
\]

\[
\boxed{\mathcal E_A(F_N)\le32Nc+\frac{32}{3},\qquad
\mathcal E_B(F_N)\le\frac{32N}{c}
\quad\text{when }0<c\le1/4.}
\tag{8}
\]

A is the unit-clock East part and B is the unit-rate adjacent-exchange
part. We use the convention E(F)=<F,-LF>, counting one orientation of each
reversible transition. The full energy is E_A+epsilon E_B.

## 3. An explicit finite covariance bound

For r>=0, put

\[
h_r(c)=\sum_{k=0}^r c^kq^{r-k}.
\]

The exact finite mean from the monotone-word enumeration is

\[
\mathbb E F_N
=\sum_{r=1}^N\bigl[(N-r)h_{r+1}+h_r\bigr].
\tag{9}
\]

For c<1/2, each h_r is nonincreasing in c. One direct finite-polynomial
proof uses q=(1+d)/2 and c=(1-d)/2:

\[
h_r=2^{-r}\sum_{j=0}^{\lfloor r/2\rfloor}
\binom{r+1}{2j+1}d^{2j}.
\tag{10}
\]

All coefficients are nonnegative and d decreases with c. Hence
a_r=-h'_r>=0, with a_0=a_1=0.

The generating function is

\[
H(z)=\sum_{r\ge0}h_r z^r
=\frac1{(1-cz)(1-qz)}.
\]

At every fixed 0<c<1/2 its terms and first c derivatives decay geometrically
up to polynomial factors. Differentiating the convergent series at z=1 is
therefore justified locally in c. It gives the exact identities

\[
\sum_{r\ge1}a_{r+1}=\frac{d}{p^2},\qquad
\sum_{r\ge1}r a_{r+1}=\frac{d(2-3p)}{p^3}.
\tag{11}
\]

For completeness, the corresponding undifferentiated sums are
`sum h_(r+1)=1/p-2` and
`sum r h_(r+1)=1/p^2-3/p+1`, obtained from H(1) and H'(1).

The finite identity (9) and positivity of a_r now imply

\[
\begin{aligned}
-\frac{d}{dc}\mathbb E F_N
&=\sum_{r=1}^N[(N-r)a_{r+1}+a_r]\\
&\ge N\sum_{r\ge1}a_{r+1}
   -\sum_{r\ge1}r a_{r+1}.
\end{aligned}
\tag{12}
\]

Indeed, for r>N the omitted terms `(N-r)a_(r+1)` are nonpositive,
and the retained a_r terms are nonnegative. This step controls the whole
finite remainder by a positive series; no asymptotic boundary error is used.

Finite Bernoulli differentiation gives Cov(K,F_N)=p d(EF_N)/dc.
Substituting (11) into (12),

\[
-\operatorname{Cov}(K,F_N)
\ge\frac{Nd}{p}-\frac{d(2-3p)}{p^2}
=\frac{Nd}{p}\left[1-\frac{2-3p}{Np}\right].
\tag{13}
\]

If Nc>=4, then Np>=4q. Consequently

\[
\frac{-\operatorname{Cov}(K,F_N)}{N/c}
\ge\frac dq\left[1-\frac{2-3cq}{4q}\right]\ge\frac13.
\tag{14}
\]

The final inequality is exactly
`2-7c-7c^2+18c^3>=0` after multiplication by 12q^2.
To see it without optimization, put x=1-4c in [0,1]. That polynomial is

\[
\frac{3+57x+4x^2+9x^2(1-x)}{32}>0.
\]

This proves (7), with the negative sign of the covariance explicit.

## 4. Finite run lengths and elementary moment bounds

The energy proof uses stopped run lengths rather than a limit of bulk
energies. Let U,V be independent positive geometric(q) variables and Z,W
independent positive geometric(c) variables. Variables from the left and
right of a conditioned local pattern are independent. Standard geometric
moments give

\[
\mathbb E U=1/q,\quad\mathbb E U^2=(1+c)/q^2,
\qquad
\mathbb E W=1/c,\quad\mathbb E W^2=(2-c)/c^2.
\]

For 0<c<=1/4, the following convenient bounds hold:

\[
\begin{array}{ll}
\mathbb E(U+2)^2\le12,&
\mathbb E(U+1)^2\le6,\\
\mathbb E(W+1)^2\le3/c^2,&
\mathbb E(U+Z+1)^2\le5/c^2,\\
\mathbb E(V+W)^2=(2-3p)/(c^2q^2)\le4/c^2.&
\end{array}
\tag{15}
\]

For example, the first two bounds follow from q>=3/4, giving upper
bounds 104/9 and 53/9. The fourth follows from
`(U+1+Z)^2<=2(U+1)^2+2Z^2`, and
`12+4/c^2<=5/c^2`. We also retain the sharper relation

\[
q\,\mathbb E(V+W)^2
\le\frac{2}{c^2q}\le\frac{8}{3c^2}.
\tag{16}
\]

Here is why these variables dominate actual finite distances. Starting from
the conditioned local bits, scan the independent bits outward until the
required one or zero run ends. Reaching the right endpoint truncates the
distance at the fictitious mark N+1. On the left, a run may meet the
boundary before the required earlier cluster start is found. Suppression
of a start at position 1 replaces that start by the mark at 0, adding at
most one to the corresponding truncated distance. Extend the unused bits
with fresh independent Bernoulli variables to dominate each run by its
ordinary geometric length. The extra one is retained in the bounds below.

In particular:

- A left distance to a previous start after scanning a zero run and then
  a one run is at most U+Z+1.
- A left distance from a new start just to the right of a specified pair
  of ones is at most U+2.
- A right distance after a specified cluster start is at most V+W.
- A right distance after two specified zeros has the forced-site offset
  W+1 or W+2 stated in the corresponding jump below.

For the left-boundary correction, consider an interior birth at i with
eta_1=...=eta_(i-1)=1. Because sigma_1=0, its previous artificial start is
0, so its left gap is i+1. The capped occupied-run length would be i-1,
and merely adding one would incorrectly give i. The bound U+2 explicitly
retains the required extra unit. The checker verifies these all-one-prefix
increments separately as part of its exhaustive transition checks.

This domination holds uniformly in N and the location. It directly
includes a boundary-hit event, instead of treating its probability as an
asymptotically small error. Left/right independence is preserved because
the two scans use disjoint sets of independent bits and independent
extensions.

## 5. Uniform finite East energy, including the reservoir

An enabled birth at i<N changes F_N only for the pattern 101. It removes
the start at i+1. If L,R are its two adjacent gap distances, the triangular
identity (6) gives delta F=LR.

For 2<=i<=N-1, the pattern probability is c^2q and the birth rate is c.
The finite distances satisfy L<=U+2 and R<=V+W, with independent sides.
Thus (15)-(16) bound the contribution at each such site by

\[
c^3q\,\mathbb E(U+2)^2\,\mathbb E(V+W)^2
\le32c.
\tag{17}
\]

At the left reservoir i=1, the local event is eta_1=0, eta_2=1. Its
probability is qc, its birth rate is c, and its left gap is exactly 2.
Its energy is at most

\[
4c^2q\,\mathbb E(V+W)^2\le32/3.
\tag{18}
\]

At i=N the witness does not change: sigma_N is zero before and after an
enabled flip, and there is no sigma_(N+1). For N=1 the witness is constant.
Summing (17)-(18) proves E_A<=32Nc+32/3 for every N.

## 6. Uniform finite swap energy, including both end bonds

Count only the reversible orientation 10->01 at bond (i,i+1). For an
interior bond 2<=i<=N-2, put a=eta_(i-1), b=eta_(i+2). The possible
start changes are the same as in the bulk calculation, but all gap
distances below are finite and may reach an endpoint.

| a,b | Pattern probability | Exact finite increment | Conditional second-moment bound |
|---|---:|---|---:|
| 0,0 | cq^3 | Shift right: L-S | 16/c^2 |
| 0,1 | c^2q^2 | Merge: L+R-1 | 18/c^2 |
| 1,0 | c^2q^2 | Create: -LR | 36/c^2 |
| 1,1 | c^3q | Shift left: R-A | 10/c^2 |

In the first row L is the distance from the old start at i to the previous
start, while S is one less than its old right gap. They satisfy
`L<=U+Z+1`, `S<=W+1`. The square is bounded by 2L^2+2S^2.

In the second row L,R are the two exterior gaps at the old starts i and
i+2. They satisfy `L<=U+Z+1`, `R<=V+W`. Since L,R>=1,
`(L+R-1)^2<=2L^2+2R^2`.

In the third row L,R are the new gaps after inserting the start at i+1.
They satisfy `L<=U+2`, `R<=W+1`. Conditional left/right independence
bounds the product second moment by 12*(3/c^2).

In the fourth row A is the distance from the new start i+1 to the previous
start, and R is the old right gap at i+2. They satisfy `A<=U+2`,
`R<=V+W`. Thus the second moment is at most
`2*(12+4/c^2)<=10/c^2`.

Multiplying by the four pattern probabilities bounds each interior bond by

\[
\frac{16}{c}+18+36+10c
\le\frac{16+54/4+10/16}{c}
=\frac{241}{8c}<\frac{32}{c}.
\tag{19}
\]

The left end bond i=1 has a=1 fixed and requires its own calculation:

- If b=0, a new start at 2 has left gap exactly 2. The increment is -2R
  with R<=W+1. Its contribution is at most c*(12/c^2)=12/c.
- If b=1, the start at 3 shifts to 2, with increment R-2 and
  R<=V+W. Its conditional second moment is at most
  `2*(4/c^2)+8<=9/c^2`, and its pattern probability is c^2q.
  The contribution is at most 9<=9/(4c).

Thus this end bond contributes less than 15/c. If N=2, only the first
case exists, its right gap is 1, and its event probability is cq<=c;
the same bound applies.

For the right end bond i=N-1>=2, there is no site i+2 and the final dummy
mark stays fixed:

- When a=0, the old start shifts from N-1 to N, with increment L-1.
  Its contribution is at most c*(5/c^2)=5/c.
- When a=1, the newly inserted start at N has right gap 1, so its increment
  is -L. Its contribution is at most c^2*12<=3/(16c).

The right end bond therefore contributes less than 6/c. All actual bonds
are bounded by 32/c; there are N-1 such bonds. This proves E_B<=32N/c.
As throughout, the one-orientation convention already accounts for the
factor one half in the symmetric Dirichlet form.

## 7. Variational conclusion and finite crossover

The reversible Poisson variational inequality gives

\[
\tau_N\ge
\frac{\operatorname{Cov}(K,F_N)^2}
{Nc q\,[\mathcal E_A(F_N)+\epsilon\mathcal E_B(F_N)]}.
\tag{20}
\]

This is valid also at epsilon=0. For 0<c<1 the finite East chain alone is
irreducible: fill the sites with ones from left to right, then remove the
desired zeros from right to left. Every required creation or removal has
an excited left neighbor and a positive rate. Its centered generator
therefore has a genuine finite inverse, as required by the variational
formula.

When Nc>=4, equation (8) implies

\[
\mathcal E_A+\epsilon\mathcal E_B
\le\frac{104}{3}Nc+\frac{32\epsilon N}{c}.
\]

Together with (7), this yields the slightly stronger finite bound

\[
\tau_N\ge\frac1{312q c^4+288q\epsilon c^2}
\ge\frac1{312c^4+288\epsilon c^2}.
\]

Since tau_N<=1/gamma_N, equation (1) follows. If epsilon>=c^2,
the denominator is at most 600 epsilon c^2, proving (2).

The already proved block comparison gives, for every N,

\[
\gamma_N\ge\min\{c/288,\epsilon c^2/9216\}
\ge\frac1{9216}\min(c,\epsilon c^2).
\]

For the actual full generator, swaps conserve K and the East count energy is
`E(K)=cq[1+(N-1)c]`: the reservoir contributes cq and every interior
facilitated flip contributes c^2q. Testing the Poisson variational formula
with the centered count itself gives

\[
\tau_N\ge\frac{\operatorname{Var}(K)}{\mathcal E(K)}
=\frac{N}{1+(N-1)c}\ge\frac{N}{1+Nc}\ge\frac4{5c}
\quad\text{when }Nc\ge4.
\]

Consequently gamma_N<=5c/4. Taking the maximum of this IAT lower
bound and (2), and the minimum of the corresponding gap upper bounds,
establishes (3)-(4). The reciprocal of the block lower bound gives the
upper IAT estimate. For c^2<=epsilon<=1 the earlier graph comparison also
improves the lower gap and upper IAT constants to 1/12 and 12.

## 8. Verification and remaining scope

The companion exact checker passed 48 exact finite-configuration cases:
all sizes 1 through 10, plus 12 and 16 sites, at four rational densities.
It independently enumerates the witness, builds energy from actual allowed
transitions, and compares the finite mean/covariance and all conditional
energy bounds. Its integer geometry stage checked 296,960 enabled births
and 261,121 oriented exchanges before evaluating density weights. Of the
birth checks, 17,908 specifically include the all-one-prefix boundary case.

Twenty further cases check the finite covariance estimate by exact rational
recurrence through 256 sites, with Nc>=4. Three direct variational checks
at N=16,c=1/4 satisfy the theorem's finite-size threshold. These evaluate
the actual witness variational quotient and Rayleigh quotient; they are
not full-generator Poisson solves. Symbolic checks verify the generating
series, covariance polynomial, and nonnegative Bernstein-coefficient
certificates for the geometric moment bounds on 0<=c<=1/4. The checker
does not infer a uniform boundary estimate from a fit.

The proof of the new finite estimates uses only the explicit witness and
elementary finite/product calculations. The matching lower-gap and upper-IAT
parts depend on the earlier written block and graph comparisons. The
additional c-scale estimate is an elementary count-observable variational
bound for the actual full generator; no averaging limit is used here.
The new full finite-size theorem is not claimed to be formalized in Lean.

The regime epsilon much smaller than c^2 remains unresolved at matching
order by this witness. The finite estimate (1) remains valid there, but
its c^4 term dominates. A further improvement requires an additional
protected observable or a different comparison argument. Marking a
longer fixed pattern still permits low-cost two-seed bridges and does not
by itself establish another power improvement.
