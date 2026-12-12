# Factorial certificate counting and the second logarithmic crossover scale

12 December 2026. Project direction: Willy Nilsson. Mathematical derivation,
proof and verification: ChatGPT. This is a written theorem with exact
supporting checks. The new box-volume argument and the complete analytical
crossover below are not claimed to be Lean formalized.

The deterministic pruning, interval-growth methodology and factorial
entropy in East-model relaxation are established methodology. We credit
Chleboun, Faggionato and Martinelli, *Time scale separation and dynamic
heterogeneity in the low temperature East model*,
[arXiv:1212.2399v2](https://arxiv.org/abs/1212.2399v2), especially Section
5.2.2, Lemma 5.11, equation (5.19), and Theorem 2. The convention for rare
excitations is reversed relative to their vacancy convention. This note
refines the project's finite East-plus-excitation-exchange estimate; it
makes no mathematical-priority claim.

## 1. Statement and scope

Consider N physical bits with a fixed left excitation. An empty bit at i
is born at rate c eta_(i-1), an occupied bit dies at rate (1-c) eta_(i-1),
and unequal physical neighbors exchange at rate epsilon. The fixed
boundary does not exchange, and the original flip clocks are unchanged.
The equilibrium distribution is the product Bernoulli(c) law. Write
gamma_N for the full spectral gap and tau_N for the equilibrium integrated
total-count covariance divided by Nc(1-c).

For 0<c<=1/4 define

\[
\ell=\log(1/c),\quad a=\log2,\quad
m=\left\lfloor\frac{\ell}{a}\right\rfloor,\quad
s=2^{m-2},\quad
Q(c)=\frac{2^{m(m-1)/2}c^m}{(m-1)!}.
\tag{1}
\]

All logarithms without an indicated base are natural. The unconditional
finite estimate established in Sections 2--4 is

\[
\boxed{Nc^4\ge4\quad\Longrightarrow\quad
\tau_N(c,\epsilon)\ge\frac{c^8}{Q(c)+\epsilon},\qquad
\gamma_N(c,\epsilon)\le c^{-8}[Q(c)+\epsilon]}
\tag{2}
\]

for every epsilon>=0. A slightly stronger retained-constant estimate is

\[
\tau_N(c,\epsilon)\ge
\frac{c^8}{(13/256)Q(c)+(125/2048)\epsilon}.
\tag{3}
\]

The finite-volume condition is deliberately conservative. All bounds
refer to the actual finite generator, including both endpoints and the
exchanges crossing the witness's counting buffer.

Put

\[
F(\ell)=\frac{\ell^2}{2\log2}
       +\frac{\ell}{\log2}\log\ell.
\tag{4}
\]

Section 5 proves the explicit, universal estimate

\[
\boxed{F(\ell)-6\ell\le\log Q(c)^{-1}
       \le F(\ell)+\frac32\ell.}
\tag{5}
\]

To combine this new variational upper bound on the gap with a matching
lower bound, Section 6 uses the intrinsic finite East comparison proved
in the companion note `INTRINSIC_FACTORIAL_COMPARISON.md`. The exact
dependency is recorded there: for some constants A>=0, C>=1, c_0>0
independent of N,

\[
\gamma_N(c,0)\ge C^{-1}c^A Q(c)
\quad(0<c\le\min(c_0,1/4),\ N\ge1).
\tag{6}
\]

That companion proves (6) with C=128 and A=alpha'(3)+3, where
alpha'(3)>=0 is an admissible upper-error exponent in CFM Theorem 2 at
the fixed length constant d=3. Its direct proof gives a sufficiently
small c_0; an unspecified fixed enlargement of A extends (6) to all
0<c<=1/4. The crossover assertion only needs the small-density version.

With that comparison, define log_+(1/epsilon)=max(log(1/epsilon),0), with
value +infinity at epsilon=0. Uniformly over every epsilon>=0 and every
integer N with Nc^4>=4, for 0<c<=min(c_0,1/4),

\[
\boxed{
\begin{split}
H_F(c,\epsilon)-14\ell-\log2
&\le\log\tau_N\le\log\gamma_N^{-1}\\
&\le H_F(c,\epsilon)
  +\left(\max(A,2)+\frac32\right)\ell
  +\log\max(C,9216),\\
H_F(c,\epsilon)&=
\min\!\left\{F(\ell),\log_+(1/\epsilon)\right\}.
\end{split}}
\tag{7}
\]

This resolves the ell log ell correction with a uniform O(ell) error.
It does not establish a multiplicative asymptotic formula, a universal
prefactor, or a thermodynamic limit for either observable.

## 2. A factorial bound on all geometric growth certificates

The project uses the deterministic marker recursion

\[
a_0(i)=\eta_i,\qquad
a_t(i)=a_{t-1}(i)[1-a_{t-1}(i-t)].
\tag{8}
\]

Its complete causal input window for a facilitated birth at zero is
[-R_s,R_s], where R_s=s(s+1)/2. The established interval-growth theorem
has the following form. If the level-s retained-marker configuration
changes, there exists an ordered selection of
m_s=floor(log_2 s)+2 distinct original occupied sites. The first is the
facilitator -1; zero is never selected. Starting from the interval
[-1,0], each additional selected site lies outside the current interval
at distance at most its current span from the left or right endpoint.
The old input is zero-extended outside its complete causal window.

This deterministic existence statement is the one proved in
`ALL_ALGEBRAIC_BULK_CROSSOVER.md` and audited in the preceding project
reviews. The seed-barrier and causal-window ingredients have separate
Lean proofs; the counting argument that follows is written mathematics.

### Lemma 1: span-sequence count

Let k>=1, let l_0=1, and consider all integer sequences satisfying

\[
l_{j-1}+1\le l_j\le2l_{j-1}\qquad(1\le j\le k).
\tag{9}
\]

The number of such sequences is at most

\[
\frac{2^k}{k!}\,2^{k(k+1)/2}.
\tag{10}
\]

**Proof.** Set delta_j=2^(-j), y_j=l_j/2^j. The upper inequality in (9)
implies

\[
0<y_k\le\cdots\le y_1\le1.
\]

For each admissible integer tuple take the half-open box

\[
B_l=\prod_{j=1}^k[y_j,y_j+\delta_j).
\]

These boxes are pairwise disjoint: different tuples differ in at least
one coordinate, and the corresponding half-open lattice intervals have
disjoint interiors and disjoint endpoints by convention. Each box has
volume prod_j delta_j=2^(-k(k+1)/2).

Use the same coordinatewise translation for every box:

\[
z_j=x_j+S_j,\qquad S_j=\sum_{r=j+1}^k\delta_r.
\]

Since S_j=S_(j+1)+delta_(j+1), every point of the translated box obeys

\[
z_j\ge y_j+S_j
\ge y_{j+1}+S_{j+1}+\delta_{j+1}>z_{j+1}.
\]

Also z_k>0 and

\[
z_1<1+\sum_{j=1}^k2^{-j}=2-2^{-k}<2.
\]

Thus all the translated boxes, still pairwise disjoint and of equal
volume, lie in the ordered simplex

\[
\{(z_1,\ldots,z_k):0<z_k<\cdots<z_1<2\},
\]

whose volume is 2^k/k!. Comparing volumes proves (10). The excluded
diagonals have measure zero, and cause no loss in the comparison. The
case k=0 has one empty sequence and satisfies the same formula. QED.

### Lemma 2: complete certificate count

The total number of ordered geometric certificates with m>=1 selected
seeds is at most

\[
\boxed{C_m\le
\frac{4^{m-1}\,2^{m(m-1)/2}}{(m-1)!}.}
\tag{11}
\]

**Proof.** Put k=m-1. The certificate spans satisfy (9). In addition to
the span tuple, record one left/right bit for each recruitment. Given
these data, the interval and the recruited point are reconstructed
uniquely: if the previous interval is [L,R], its old span is l_(j-1),
and d=l_j-l_(j-1), a left recruitment is L-d and a right recruitment is
R+d. Thus the encoding by span tuple and orientation bits is injective,
and there are exactly 2^k orientation strings per allowed span tuple.
Multiplying (10) by 2^k proves (11). QED.

The argument bounds all geometric certificates, not only those produced
by a particular deterministic selection rule. It is consequently an
upper bound for any selection rule used to cover the pivotal event.
The coarser earlier estimate C_m<=2^{m(m-1)/2} can be retained as well;
taking the minimum only improves (11). Small m need not benefit from
the new bound. The factorial gain is an asymptotic gain.

## 3. Pivotal probability without a monotonicity assumption

Apply Lemma 2 with m=m_s. Each fixed certificate specifies m distinct
occupied sites, including the facilitator and excluding the birth site.
Together with an empty birth site, its product-measure probability is
c^m(1-c). All other bits are unrestricted. A union bound gives

\[
\mathbb P(\eta_{i-1}=1,\eta_i=0,
           \text{a level-s marker changes})
\le W_m(c),\qquad
W_m(c)=\frac{4^{m-1}\,2^{m(m-1)/2}c^m}{(m-1)!}.
\tag{12}
\]

Certificates may overlap, and a configuration may admit many certificates.
Neither disjointness of certificate events nor monotonicity of the
pivotal event is used. Certificates extending outside the complete input
window can be discarded. The bounded event remains measurable with
respect to that entire input window; the independent outside anchors
used in the energy estimate therefore remain independent. This point is
essential because pivotality itself need not be monotone under adding
occupied sites.

## 4. Inserting the factorial bound in the finite energy estimates

The preceding finite covariance and energy theorems use only the
pivotal probability bound W_m and sc<=1/4. They give a buffered witness
F_N^(s) with

\[
-\operatorname{Cov}(K,F_N^{(s)})\ge\frac{N}{4c}
\quad\text{if }Nc\ge27(s+1)^3+R_s,
\tag{13}
\]

and

\[
\frac{\mathcal E_A(F_N^{(s)})}{N}
\le\frac{832s^8W_m(c)}c,\qquad
\frac{\mathcal E_B(F_N^{(s)})}{N}
\le\frac{4000s^{10}}c.
\tag{14}
\]

Here B is the unit-rate exchange form; the full form is A+epsilon B.
Equations (13)--(14) are proved in
`FINITE_ALL_ALGEBRAIC_CROSSOVER.md` and
`GROWING_CUTOFF_CROSSOVER.md`. They include the actual finite endpoints
and every physical exchange bond. The witness is buffered so that its
actual fixed-reservoir increment vanishes; no bulk replacement of a
finite boundary term is being made.

The count variance is Nc(1-c). The inverse-Dirichlet variational bound
therefore yields

\[
\tau_N\ge
\frac1{16(1-c)c^2[832s^8W_m(c)+4000\epsilon s^{10}]}
\ge\frac1{16c^2[832s^8W_m(c)+4000\epsilon s^{10}]}.
\tag{15}
\]

For the dyadic choice in (1), m_s=m, sc<=1/4, and

\[
W_m(c)=4^{m-1}Q(c)\le\frac{Q(c)}{4c^2}.
\tag{16}
\]

Moreover s<=1/(4c). The finite volume hypothesis is sufficient because

\[
27(s+1)^3+R_s\le217s^3\le\frac{217}{64c^3}
<\frac4{c^3}\le Nc.
\tag{17}
\]

Substitution into the denominator of (15) gives

\[
\begin{split}
16c^2(832s^8W_m+4000\epsilon s^{10})
&\le c^{-8}\left[
\frac{16\cdot832}{4^9}Q+
\frac{16\cdot4000}{4^{10}}\epsilon\right]\\
&=c^{-8}\left[\frac{13}{256}Q+
                 \frac{125}{2048}\epsilon\right].
\end{split}
\tag{18}
\]

This proves (3), and hence (2), since both retained coefficients are
less than one. The inequality tau_N<=gamma_N^(-1) supplies the gap
upper bound in (2). All steps are uniform in epsilon>=0.

At fixed c and epsilon, taking the volume liminf and limsup gives the
same lower bound on liminf_N tau_N and upper bound on limsup_N gamma_N.
The finite result is stronger for joint N,c,epsilon choices; it requires
no existence of a thermodynamic limit.

## 5. The ell log ell correction with explicit remainder

Write t=ell/a, m=floor(t), theta=t-m, and k=m-1. Then t>=2, k>=1,
theta is in [0,1), and direct algebra gives

\[
\log Q^{-1}
=\frac{\ell^2}{2a}+\frac\ell2
 -\frac a2\theta(\theta+1)+\log(k!).
\tag{19}
\]

For k>=1, comparison of the increasing function log x with its integral
gives the elementary bounds

\[
k\log k-k\le\log(k!)\le k\log k.
\tag{20}
\]

Since 1<=t-k<2, the inequality log u<=u-1 gives

\[
\begin{split}
t\log t-k\log k
&=(t-k)\log t+k\log(t/k)\\
&\le2\log t+(t-k)\le2\log t+2\le2t.
\end{split}
\]

Consequently

\[
t\log t-3t\le\log(k!)\le t\log t.
\tag{21}
\]

Insert t log t=(ell/a)log ell-(ell/a)log a into (19). Since
0<=theta(theta+1)/2<1 and ell>=2a, this gives

\[
\begin{split}
\log Q^{-1}&\ge F(\ell)
 +\left[\frac12-\frac{\log a+3}{a}\right]\ell-a
 \ge F(\ell)-\frac{\log a+3}{a}\ell,\\
\log Q^{-1}&\le F(\ell)
 +\left[\frac12-\frac{\log a}{a}\right]\ell.
\end{split}
\]

The elementary integral bounds 1/2<=log2<=1 imply log a<=0 and
log a>=log(1/2)=-a. Thus (log a+3)/a<=6 and
1/2-(log a)/a<=3/2. Equation (5) follows.

In particular,

\[
\log Q(c)^{-1}
=\frac{\ell^2}{2\log2}
 +\frac{\ell}{\log2}\log\ell+O(\ell).
\tag{22}
\]

This conclusion follows from explicit inequalities, not a numerical
fit or an unquantified application of Stirling's formula.

## 6. Completing the uniform all-rate profile

Use the intrinsic comparison (6) from the companion proof, and the
previous all-size exchange-block lower bound

\[
\gamma_N(c,\epsilon)\ge
\min\left(\frac c{288},\frac{\epsilon c^2}{9216}\right).
\tag{23}
\]

Adding exchanges increases the Dirichlet form, so (6) also bounds the
mixed gap from below. Define

\[
H_Q(c,\epsilon)=
\min\{\log Q(c)^{-1},\log_+(1/\epsilon)\}.
\]

The dyadic definition implies 0<Q<=1/8. If 0<=epsilon<=1, then
Q+epsilon<=2 exp(-H_Q), and (2) gives the lower bound below. If
epsilon>1, H_Q=0 and the count trial bound tau_N>=N/[1+(N-1)c]>=1
gives it as well. Hence, uniformly over all rates,

\[
H_Q-8\ell-\log2\le\log\tau_N
\le\log\gamma_N^{-1}.
\tag{24}
\]

For epsilon<=Q, comparison (6) bounds log gamma_N^(-1) by
H_Q+A ell+log C. For Q<=epsilon<=1, the minimum in (23) is the
exchange term because epsilon c<=32, so the bound is
H_Q+2 ell+log9216. For epsilon>=1, monotonicity in epsilon and (23)
at epsilon=1 give 2 ell+log9216, while H_Q=0. Therefore

\[
\log\gamma_N^{-1}
\le H_Q+\max(A,2)\ell+\log\max(C,9216).
\tag{25}
\]

Taking the minimum with a fixed second argument is increasing and
1-Lipschitz. Thus (5) implies

\[
H_F-6\ell\le H_Q\le H_F+\tfrac32\ell.
\]

Combining this with (24)--(25) proves (7).

### Second-order critical-rate consequence

Suppose N(c)c^4>=4 for all sufficiently small c, and suppose an exchange
family satisfies, for a fixed real b,

\[
\log(1/\epsilon(c))
=\frac{\ell^2}{2\log2}+b\ell\log\ell
 +o(\ell\log\ell).
\tag{26}
\]

Then the rates are eventually below one, and (7) gives

\[
\boxed{
\begin{split}
\log\tau_{N(c)}(c,\epsilon(c))
&=\frac{\ell^2}{2\log2}
 +\min\!\left(b,\frac1{\log2}\right)\ell\log\ell
 +o(\ell\log\ell),\\
\log\gamma_{N(c)}(c,\epsilon(c))^{-1}
&=\frac{\ell^2}{2\log2}
 +\min\!\left(b,\frac1{\log2}\right)\ell\log\ell
 +o(\ell\log\ell).
\end{split}}
\tag{27}
\]

At zero exchange the same intrinsic second-order coefficient is
1/log2. Formula (7), unlike the illustrative consequence (27), makes no
convergence assumption on a rescaled exchange-rate family.

## 7. What the supporting program verifies

Run `python3 verify_factorial_crossover.py` to reproduce
`factorial_crossover_results.json`. It checks exact certificate counts
by an independent range-sum recurrence, the disjoint-box order relations
on complete short span trees, local pivotal certificate extraction,
rational energy constants, the dyadic logarithmic identity, and sampled
exact rational dyadic parameter inequalities. It uses no numerical gap
fit and no floating-point estimate of a logarithmic coefficient.

The universal proof is Sections 2--6 and the explicitly cited companion
theorems. Finite enumeration supports that proof; it does not prove a
statement at arbitrary recruitment depth, arbitrary density or arbitrary
volume. Neither this program nor the existing seed-barrier Lean modules
certify the entire stochastic-analytic theorem.
