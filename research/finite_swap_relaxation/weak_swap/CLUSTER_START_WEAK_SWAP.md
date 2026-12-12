# A cluster-start witness for genuinely weaker excitation swaps

11 December 2026. Project direction: Willy Nilsson. Mathematical derivation,
research, code and writing: ChatGPT. This is a written theorem for the
stipulated kinetic model. Priority and external review are not established;
the result is not yet a full Lean formalization.

## 1. Statement

Use the existing N-site East chain with fixed eta_0=1, birth and death rates
c eta_(i-1) and q eta_(i-1), q=1-c, and adjacent exchanges at rate epsilon.
Let gamma_N be its full spectral gap and tau_N the normalized equilibrium
integrated autocorrelation of K=sum_i eta_i. The equilibrium measure is
product Bernoulli(c), and the original flip clock is unchanged.

Define the bulk witness-energy coefficients

\[
e_A(c)=\frac{c(q^2+q+2)(2-3cq)}{q^3},\qquad
e_B(c)=\frac2{cq}+4.
\tag{1}
\]

For every fixed 0<c<1/2 and epsilon>=0,

\[
\boxed{\liminf_{N\to\infty}\tau_N(c,\epsilon)
\ge \frac{(1-2c)^2}
{c^3q^3[e_A(c)+\epsilon e_B(c)]},}
\tag{2}
\]

\[
\boxed{\limsup_{N\to\infty}\gamma_N(c,\epsilon)
\le \frac{c^3q^3[e_A(c)+\epsilon e_B(c)]}{(1-2c)^2}.}
\tag{3}
\]

No existence of a thermodynamic limit is assumed. The finite-N variational
inequality below gives both statements directly. The c=1/2 count covariance
vanishes, so that density is deliberately excluded from this witness bound.

For 0<c<=1/4 and c^2<=epsilon<=1, combining (2)-(3) with the previously proved
all-size gap comparison gives the uniform-constant thermodynamic bounds

\[
\boxed{\frac{\epsilon c^2}{12}
\le\liminf_N\gamma_N\le\limsup_N\gamma_N
\le128\epsilon c^2,}
\tag{4}
\]

\[
\boxed{\frac1{128\epsilon c^2}
\le\liminf_N\tau_N\le\limsup_N\tau_N
\le\frac{12}{\epsilon c^2}.}
\tag{5}
\]

More generally, the preceding block theorem and rapid-swap lower bound
extend the full crossover laws to **all epsilon>=c^2**, at 0<c<=1/4:

\[
\boxed{\frac1{9216}\min(c,\epsilon c^2)
\le\liminf_N\gamma_N\le\limsup_N\gamma_N
\le128\min(c,\epsilon c^2),}
\tag{4b}
\]

\[
\boxed{\frac1{128}\max\{c^{-1},(\epsilon c^2)^{-1}\}
\le\liminf_N\tau_N\le\limsup_N\tau_N
\le9216\max\{c^{-1},(\epsilon c^2)^{-1}\}.}
\tag{5b}
\]

Thus the matching epsilon*c^2 gap and 1/(epsilon*c^2) count-IAT orders extend
from the previous threshold epsilon>=c down to epsilon>=c^2. In particular,
epsilon=c^a with 1<a<=2 lies in a genuine epsilon/c ->0 regime as c ->0.
These are thermodynamic liminf/limsup bounds at each c and epsilon, with
universal constants. This note does not assert an explicit joint finite-size
threshold such as Nc>=4 for the new witness.

## 2. Excitation clusters and their empty intervals

Put

\[
\sigma_i=\eta_i(1-\eta_{i-1}),\qquad 1\le i\le N.
\]

The sigma variables mark starts of occupied clusters. Since eta_0=1, sigma_1
is identically zero. Define

\[
F_N(\eta)=\sum_{1\le a\le b\le N}
\mathbf1\{\sigma_a=\cdots=\sigma_b=0\}.
\tag{6}
\]

If the marked positions are j_1<...<j_m, append the fictitious endpoints
j_0=0 and j_(m+1)=N+1. With g(d)=d(d-1)/2,

\[
F_N=\sum_{r=0}^{m}g(j_{r+1}-j_r).
\tag{7}
\]

The fictitious endpoints are only a way to count finite empty intervals;
they do not introduce a transition or change the physical boundary.

An enabled East flip changes eta_i while eta_(i-1)=1. Consequently sigma_i
is zero both before and after the flip. The only possible change to a
cluster start is sigma_(i+1), and it changes only if eta_(i+1)=1. Therefore
the witness ignores all enabled interior flips except the bridge/split
transitions 101 <-> 111. This is the additional factor of c missing from
the earlier ordinary-empty-interval witness.

## 3. Exact expectation and the count covariance

Define the finite homogeneous polynomials

\[
h_r(c)=\sum_{k=0}^{r}c^kq^{r-k}.
\]

The absence of a cluster start on [a,b] means that the underlying word
(eta_(a-1),...,eta_b) contains no 0-to-1 transition: it is a prefix of ones
followed by zeros. For a>=2 and interval length r, its probability is h_(r+1).
For a=1, the initial bit eta_0=1 is fixed, and the probability is h_r. Hence
the exact finite expectation is

\[
\boxed{\mathbb E_c F_N
=\sum_{r=1}^{N}\{(N-r)h_{r+1}(c)+h_r(c)\}.}
\tag{8}
\]

For any observable on this finite Bernoulli product space,
Cov(K,F)=cq d(E F)/dc. This follows by differentiating each configuration
weight c^K q^(N-K). Thus (8) gives the finite covariance explicitly.

At each fixed 0<c<1, both h_r and its derivative have a polynomial times
geometric bound, uniform on a sufficiently small compact interval about c.
One may therefore differentiate and pass to the limit in the absolutely
convergent sums. The terms weighted r/N and the boundary sum divided by N
vanish, including their derivatives. We obtain

\[
\frac{\mathbb E F_N}{N}\to
\sum_{r\ge1}h_{r+1}
=\frac qc+\frac cq,
\tag{9}
\]

\[
\boxed{\frac{\operatorname{Cov}(K,F_N)}N
\to cq\frac{d}{dc}\left(\frac qc+\frac cq\right)
=\frac{2c-1}{cq}.}
\tag{10}
\]

For example, the sum in (9) follows from
h_r=(q^(r+1)-c^(r+1))/(q-c) when c!=1/2 and continuity at c=1/2. All finite
expressions are polynomials, so no artificial singularity is introduced.

## 4. Bulk East energy

The Dirichlet convention is E(F)=<F,-L F>, with one orientation of each
reversible transition counted. For a bulk birth at the center of 101, let
U be the occupied-run length ending at the left 1, V the occupied-run
length starting at the right 1, and W the following zero-run length.
Conditional on 101, U and V are independent geometric variables with
success probability q, W is geometric with success probability c, and
the three variables are independent. All geometric variables here take
values 1,2,... .

Removing the right cluster start merges its two adjacent empty gaps.
Their distances between marked endpoints are U+1 and V+W. Identity (7)
gives the exact increment

\[
\Delta F=(U+1)(V+W).
\tag{11}
\]

The pattern has equilibrium probability c^2 q and the birth rate is c.
The bulk East-energy contribution per site is consequently

\[
e_A=c^3q\,\mathbb E(U+1)^2\,\mathbb E(V+W)^2.
\]

The geometric moments give

\[
\mathbb E(U+1)^2=\frac{q^2+q+2}{q^2},\qquad
\mathbb E(V+W)^2=\frac{2-3cq}{c^2q^2},
\]

which proves the first formula in (1). In particular e_A(c)=8c+O(c^2).

## 5. Bulk swap energy: all four neighborhoods

Count the orientation 10 -> 01 at a fixed bond (i,i+1). Set
a=eta_(i-1), b=eta_(i+2). The possible changes in cluster starts and (7)
give the following increments. All U,V below have geometric(q) laws; all
Z,W have geometric(c) laws; variables appearing in one row are independent.

| a,b | Pattern probability | Increment | Distributional form |
|---|---:|---|---|
| 0,0 | c q^3 | Shift one start right: L-R+1 | (U-1)+(Z-W) |
| 0,1 | c^2 q^2 | Merge two starts: L+R-1 | U+Z+V+W-1 |
| 1,0 | c^2 q^2 | Create a start: -L R | -(U+1)(W+1) |
| 1,1 | c^3 q | Shift one start left: R-L | V+W-(U+1) |

For clarity, in the first row the right zero run contains the two specified
zeros at i+1 and i+2, and therefore has length 1+W. In the third row the
left occupied run has length 1+U and the right zero run has length 1+W.
Those forced extra sites account for the shifts in the table.

Write M_00,...,M_11 for the conditional second moments. Directly,

\[
M_{00}=\frac{c(1+c)}{q^2}+\frac{2q}{c^2},
\]
\[
M_{01}=2\left(\frac c{q^2}+\frac q{c^2}\right)
 +\left(\frac2{cq}-1\right)^2,
\]
\[
M_{10}=\frac{(q^2+q+2)(c^2+c+2)}{c^2q^2},
\]
\[
M_{11}=\frac{2c}{q^2}+\frac{q(1+q)}{c^2}.
\]

Multiplying by the four pattern probabilities and summing yields the
particularly simple exact bulk coefficient

\[
\boxed{e_B=cq^3M_{00}+c^2q^2M_{01}+c^2q^2M_{10}+c^3qM_{11}
=\frac2{cq}+4.}
\tag{12}
\]

This is the unit-rate swap energy. The full generator contributes epsilon
times (12). There is no additional factor of two: the reverse orientation
already supplies the other half of the symmetric Dirichlet sum.

## 6. Why finite boundaries do not contaminate the bulk coefficients

Fix c strictly between zero and one, and put rho=max(c,q)<1. An interval
of length r with no cluster start has probability at most
(r+2) rho^r, up to a fixed factor for the physical left endpoint, by the
monotone-word calculation in Section 3. Conditioning on any specified local
pattern multiplies this bound by at most the reciprocal of that pattern's
positive probability, a constant depending on c. Thus distances to the
nearest cluster starts, or to the fictitious endpoints when a start is
absent, have polynomial times geometric tails uniformly in i and N.

Equivalently, away from the boundary these distances are sums of at most
two geometric occupied/empty-run lengths and at most two forced sites.
The finite right boundary truncates a distance. The fixed left spin can
suppress a start at position 1, replacing it by the fictitious endpoint 0,
which extends a truncated distance by at most one. These descriptions give
the same bounds. All distance moments, in particular those through degree
eight, are bounded by constants depending on c but independent of i and N.

For positions whose distances from both endpoints tend to infinity, couple
the finite configuration to the same product bits on a doubly infinite
chain. With probability tending to one, all the occupied and zero runs
that determine the increment end before hitting either boundary. The
increment then equals the bulk increment above. Its square is a polynomial
of degree at most four in those distances. The degree-eight moment bound
and Cauchy-Schwarz bound the expected contribution of the boundary-hit event
by a fixed constant times the square root of that event's probability.
This tends to zero and proves convergence of the local expected energy to
the displayed bulk contribution.

The exceptional reservoir flip at site 1 and the end bonds have uniformly
bounded expected squared increments at fixed c, by the same run-length
bound. Their O(1) number does not affect energy divided by N. For all other
sites, use a fixed-width boundary strip, convergence in the bulk, and then
the uniform moment bound to take the width to infinity. This is the
elementary Cesaro argument for a bounded array with a common interior
limit. It gives

\[
\boxed{\frac{\mathcal E_{A+\epsilon B}(F_N)}N
\longrightarrow e_A(c)+\epsilon e_B(c).}
\tag{13}
\]

This passage is at each fixed c,epsilon. No density-uniform boundary-error
estimate or interchange of c-down-to-zero with N-up-to-infinity is assumed.

## 7. Variational conclusion and explicit constants

For every finite N with nonzero covariance, the Poisson variational
inequality gives

\[
\tau_N\ge
\frac{\operatorname{Cov}(K,F_N)^2}
{Nc q\,\mathcal E(F_N)}.
\tag{14}
\]

The finite-size gap satisfies gamma_N<=1/tau_N, so the reciprocal of the
right side is also an upper bound on gamma_N. Equations (10) and (13)
give (2)-(3). Since the limiting covariance is nonzero for c<1/2, it is
nonzero for all sufficiently large finite N, as needed in (14).

For 0<c<=1/4,

\[
e_A\le\frac{512}{27}c,\qquad
e_B\le\frac{11}{3c},\qquad
\frac{q^3}{(1-2c)^2}\le4.
\]

For the first bound use q>=3/4, q^2+q+2<=4, and 2-3cq<=2. For the
second use 2/q<=8/3 and 4<=1/c. Thus the reciprocal in (2) is at most

\[
\frac{2048}{27}c^4+\frac{44}{3}\epsilon c^2.
\tag{15}
\]

If epsilon>=c^2, this is less than 128 epsilon c^2. The previously proved
uniform comparison gives gamma_N>=epsilon c^2/[4(1+2epsilon)], which is
at least epsilon c^2/12 for epsilon<=1, and tau_N<=12/(epsilon c^2).
This establishes (4)-(5).

For the unrestricted upper rate range in (4b)-(5b), the previous block
theorem gives, for every finite N,

\[
\gamma_N\ge\min\{c/288,\epsilon c^2/9216\}
\ge\frac1{9216}\min(c,\epsilon c^2).
\]

Its reciprocal bounds tau_N above. The previous exact rapid-swap comparison
gives tau_N >=[1-q^N]/c, whose N-up-to-infinity limit is 1/c; hence
limsup gamma_N<=c and liminf tau_N>=1/c. Combine those bounds with
(15), which is at most 128 epsilon c^2 whenever epsilon>=c^2.
Taking the appropriate minimum for the gap and maximum for the count time
proves (4b)-(5b) without assuming either thermodynamic limit exists.
The block spectral input is the included
`joint_limit/JOINT_CROSSOVER_BLOCK_PROOF.md`.

## 8. Scope, verification and next obstruction

The improvement is the suppression of the East witness energy from order
one per site to order c per site, while retaining a count covariance of
order 1/c and swap energy of order 1/c. The proof does not extrapolate a
small-chain dilute plateau into a bulk exponent.

The companion exact verifier passed 32 finite expectation, covariance and
energy cases through N=8, at four rational densities. It checks every local
increment in those cases, including end bonds and the physical left
boundary: 4096 birth increments and 3076 oriented swap increments. Twenty-four
additional exact full-generator Poisson solves through N=5 check the
variational inequality at weak and moderate swap rates. The checker also
verifies the symbolic geometric moments and the sum of all four swap cases.
These are finite and symbolic checks supporting the all-size written
reasoning, rather than a Lean certificate of this theorem.

For epsilon much smaller than c^2, the new East contribution again dominates
this witness. Obtaining matching orders there needs a further protected
observable or another argument. Naively forbidding starts preceded by a
fixed longer zero window still admits a two-seed bridge event and does not
automatically provide the next factor of c. No hierarchy theorem is claimed.

The spectral lower inputs are the already included
`glass_uniform/UNIFORM_GAP_COMPARISON.md` and the stated block theorem for
the full crossover corollary. The standard reversible Poisson
variational method and product-measure differentiation are used explicitly
above. This note makes no priority claim for the resulting model bound.
