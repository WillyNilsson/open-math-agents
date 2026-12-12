# A finite hierarchy covering every fixed algebraic exchange scale

12 December 2026. Project direction: Willy Nilsson. Mathematical derivation,
proof and verification: ChatGPT. This is a written finite theorem with
exact supporting checks, not a complete Lean formalization or a priority
claim. The pruning construction, arbitrary-cutoff seed barrier and renewal
identities are developed and credited in
`ALL_ALGEBRAIC_BULK_CROSSOVER.md`. The present continuation removes its
implicit volume limit by a buffered witness and a direct influence bound
for the derivative of a no-marker probability.

## 1. Statement

Consider the N-site East-plus-adjacent-excitation-exchange process with
fixed left excitation eta_0=1, birth rate c eta_(i-1), death rate
q eta_(i-1), q=1-c, and exchange rate epsilon for each unequal adjacent
pair. Exchanges exclude the fixed boundary and leave every flip clock
unchanged. Let gamma_N denote its spectral gap and let tau_N denote the
integrated equilibrium covariance of K=sum_i eta_i divided by Var(K)=Ncq.

For a positive integer cutoff s, define

\[
R=R_s=\frac{s(s+1)}2,\quad b=s+1,\quad
m=m_s=\lfloor\log_2s\rfloor+2,\quad
\delta_s=\frac1{4s},\quad M_s=27(s+1)^3+R_s.
\tag{1}
\]

Explicit positive rational constants A_s, B_s and C_s are specified in
Section 6. For every finite N with Nc>=M_s, every 0<c<=delta_s and every
epsilon>=0,

\[
\boxed{\tau_N\ge
\frac1{16(A_sc^{m_s+2}+B_s\epsilon c^2)},\qquad
\gamma_N\le16(A_sc^{m_s+2}+B_s\epsilon c^2).}
\tag{2}
\]

For every 0<c<=1/4 and epsilon>=c^(m_s), under the same explicit condition
Nc>=M_s,

\[
\boxed{\frac1{9216}\min(c,\epsilon c^2)
\le\gamma_N\le C_s\min(c,\epsilon c^2),}
\tag{3}
\]

\[
\boxed{\frac1{C_s}\max\{c^{-1},(\epsilon c^2)^{-1}\}
\le\tau_N\le9216\max\{c^{-1},(\epsilon c^2)^{-1}\}.}
\tag{4}
\]

For any fixed real alpha>0, take k=max(2,ceil(alpha)) and s=2^(k-2).
Then m_s=k and epsilon>=c^alpha implies epsilon>=c^k, so (3)-(4)
cover that scale with explicit constants and an explicit finite volume
threshold depending only on alpha. No thermodynamic limit is taken.
In particular these conclusions hold along every joint sequence satisfying
their finite hypotheses.

The earlier finite cutoff-two and cutoff-four theorems retain their much
smaller constants and thresholds in their original ranges. The present
purpose is completeness across every fixed algebraic scale, not optimized
numerical constants.

## 2. Buffered observable and actual dynamics

Use the level-s marker hierarchy

\[
a_0(i)=\eta_i,\qquad
a_t(i)=a_{t-1}(i)[1-a_{t-1}(i-t)],\quad 1\le t\le s,
\]

with a_t(0)=1 and negative-position marks zero. Its dependency radius is
R_s, and distinct level-s marks have separation at least s+1. Define

\[
F_N=\sum_{R+2\le u\le v\le N}
\mathbf1\{a_s(u)=\cdots=a_s(v)=0\},
\tag{5}
\]

and set F_N=0 when N<R+2. Its triangular-gap representation uses fixed
counting endpoints R+1 and N+1, with g(d)=d(d-1)/2. These endpoints are
counting devices, not added physical excitations.

Every counted marker depends only on physical bits eta_2,...,eta_N.
Thus the reservoir flip at site 1 has exactly zero witness increment,
although its actual clock and transitions remain in the process.

Couple the physical iid bits 1,...,N to an auxiliary two-sided iid
sequence. The auxiliary bit at zero is random and does not replace the
physical fixed eta_0. All counted markers agree with their auxiliary
counterparts. Every actual flip at i>=2 shares its facilitating bit
eta_(i-1) with that auxiliary sequence. The actual marker differences
are consequently restrictions of the auxiliary differences to the counted
window, including near either physical end.

## 3. Stationary covariance density on an explicit larger range

The preceding arbitrary-cutoff theorem proves that the stationary
level-s marks form a renewal process. If D_j is its level-j Palm gap and
r_j=P(D_(j-1)=j), then

\[
f_s(c):=\sum_{r\ge1}v_r(c)
=\frac{q}{c}+\sum_{j=1}^s\frac{jr_j(c)}{1-r_j(c)},
\tag{6}
\]

where v_r is the stationary probability that r consecutive sites contain
no level-s marker. The incoming-gap event defining r_j is a Boolean
event on j independent future bits, with a retained mark at zero. It
requires the last future bit to be one. Therefore

\[
r_j(c)=c h_j(c),\qquad 0\le h_j\le1,\qquad
|h_j'(c)|\le j-1,
\]

because h_j is a Boolean-event probability on the other j-1 bits.
This gives the improved derivative bound

\[
0\le r_j(c)\le c,\qquad |r_j'(c)|\le1+c(j-1).
\tag{7}
\]

For clarity, conditioning on a retained mark at zero does not condition
the future iid bits. During pruning level t, a positive site below t
is already unmarked by separation from zero; every other positive site
consults a nonnegative predecessor. Thus the relevant future event is
independent of the negative history, exactly as in the renewal proof.

Write S=sum_(j=1)^s j^2. Differentiating (6), and using q>=3/4, gives

\[
f_s'(c)\le-c^{-2}+\frac{16}{9}[R+c(S-R)].
\]

Since R<=s^2 and S-R=(s^3-s)/3, the condition sc<=1/4 gives

\[
\frac{16}{9}c^2[R+c(S-R)]
\le\frac{16}{9}\left[(sc)^2+\frac{(sc)^3}{3}\right]
\le\frac{13}{108}.
\]

Consequently

\[
\boxed{-cq f_s'(c)\ge\frac{95}{144c}>\frac1{2c},
\qquad 0<c\le\frac1{4s}.}
\tag{8}
\]

The same condition gives q^s>=(1-sc)>=3/4 by Bernoulli's inequality.
This uniform success-probability bound will make the finite threshold
polynomial in s.

## 4. A derivative tail bound without monotonicity

This section does not require the coefficients -v_r'(c) to be nonnegative.
The derivative is bounded by coordinate influences, avoiding the extra
factor c^(-1) that a crude Bernoulli-score estimate would introduce.

The no-marker event in [1,r] depends on the r+R bits in [1-R,r]. By
differentiating its finite product expectation,

\[
v_r'(c)=\sum_{k=1-R}^r
\mathbb E\,[\mathbf1_E(\eta_k=1)-\mathbf1_E(\eta_k=0)],
\tag{9}
\]

where each summand averages over every bit except k. Partition the first
b floor(r/b) sites in [1,r] into disjoint words of length b=s+1. Each
word equal to 0^s1 forces a retained level-s marker at its last site,
regardless of every exterior bit.

For a given differentiated coordinate k, discard the block containing
k if such a block exists. All remaining blocks are functions of untouched
independent bits. If one of them succeeds, both forced-coordinate
configurations have a marker in [1,r], so their two no-marker indicators
are equal to zero. A nonzero difference in (9) therefore requires every
remaining block to fail. At most one block is discarded, even when the
differentiated coordinate lies in the R extra input sites to the left.
For t=1-cq^s this proves

\[
\boxed{|v_r'(c)|\le(r+R)
t^{\max(\lfloor r/b\rfloor-1,0)}.}
\tag{10}
\]

No monotonicity or union bound over the two forced configurations is
needed: a successful untouched word rules out both of them simultaneously.
When r<b, the exponent is zero and the bound is simply r+R.

Put rho=3/4. For sc<=1/4, one has 1-t=cq^s>=rho c and t>=3/4.
Write every positive r uniquely as kb+j with k>=0 and 1<=j<=b. Then
r<=b(k+1), floor(r/b)>=k, and
t^max(k-1,0)<=t^(k-1), including k=0. The geometric identities
sum_(k>=0)(k+1)t^k=(1-t)^(-2) and
sum_(k>=0)(k+1)^2t^k=(1+t)/(1-t)^3 yield

\[
\begin{aligned}
\sum_{r\ge1}r|v_r'(c)|
&\le\frac1t\left[
\frac{b^3(1+t)}{(1-t)^3}+\frac{b^2R}{(1-t)^2}\right]\\
&\le\frac1{c^3}\left[
\frac{8b^3}{3\rho^3}+\frac{b^2R}{3s\rho^2}\right]
=\frac{D_s}{c^3},
\qquad D_s:=\frac{536}{81}(s+1)^3.
\end{aligned}
\tag{11}
\]

The second term uses c<=1/(4s), and the last equality uses R=s(s+1)/2.
The first group of short intervals and all R extra input coordinates
are included explicitly in this calculation.

Disjoint success words also give a geometric bound for v_r itself. On
a compact neighborhood of any fixed c in (0,1), (10) gives a common
summable derivative bound. Thus f_s'=sum_r v_r' is justified by termwise
differentiation, independently of any finite-size limit.

## 5. Exact finite covariance

Let ell=N-R-1 be the number of counted sites. The theorem's volume
condition ensures ell>=1. Every counted interval has exactly its
stationary probability, so

\[
\mathbb EF_N=\sum_{r=1}^{\ell}(\ell-r+1)v_r(c),
\qquad
\operatorname{Cov}(K,F_N)=cq\,\frac d{dc}\mathbb EF_N.
\tag{12}
\]

The derivative identity uses the full count of physical bits; the fixed
boundary contributes no derivative. Subtract (ell+1)cq f_s'(c) from the
second expression. Keeping the signed tail exactly gives

\[
\begin{aligned}
\left|\operatorname{Cov}(K,F_N)-(\ell+1)cq f_s'(c)\right|
&\le cq\left[\sum_{r\le\ell}r|v_r'|
+(\ell+1)\sum_{r>\ell}|v_r'|\right]\\
&\le cq\sum_{r\ge1}r|v_r'|
\le\frac{D_s}{c^2}.
\end{aligned}
\tag{13}
\]

Combining (8), (13), ell+1=N-R and c<=1/4,

\[
\frac{-\operatorname{Cov}(K,F_N)}{N/c}
\ge\frac12-\frac{D_s+Rc/2}{Nc}
\ge\frac12-\frac{D_s+R/8}{Nc}.
\]

Since M_s=27(s+1)^3+R_s>=4D_s+R_s, the condition Nc>=M_s implies

\[
\boxed{-\operatorname{Cov}(K,F_N)\ge\frac{N}{4c}.}
\tag{14}
\]

This bound has no unspecified boundary remainder, no assumption about
the sign of individual v_r', and no exchange of N and c limits.

## 6. Actual finite energies and explicit constants

The preceding deterministic seed theorem implies that an enabled birth
changing a level-s marker requires at least m_s original occupied sites
in its full input window. A universally valid pivotal constant is

\[
J_s=\binom{2R_s-1}{m_s-1},\qquad
\mathbb P(\eta_{i-1}=1,\eta_i=0,\text{a mark changes})
\le J_sc^{m_s}.
\tag{15}
\]

Any separately established smaller constant satisfying (15) may be
substituted throughout this section; all later estimates use only (15).
This observation does not assert such an improvement without its proof.

Set rho=3/4, b=s+1, a=R+1, w=2R+1, and L_s=2 ceil(s/2). Define

\[
C_U=4R^2+\frac{4Rs-s^2}{\rho}+\frac{2s^2}{\rho^2},
\]

\[
C_V=\frac{R^2}{16}+\frac{2Rb-b^2}{4\rho}
+\frac{2b^2}{\rho^2},\qquad
C_T=\frac{a^2}{16}+\frac{2ab-b^2}{4\rho}
+\frac{2b^2}{\rho^2},
\]

\[
C_{U,A}=w^2+\frac{2ws-s^2}{\rho}+\frac{2s^2}{\rho^2},
\qquad C_D=\frac43\left(2+\frac R6\right).
\tag{16}
\]

Every displayed coefficient is nonnegative. For H positive geometric(q^s)
and G positive geometric(cq^s), elementary second moments give

\[
\mathbb E(2R+sH)^2\le C_U,\quad
\mathbb E(R+bG)^2\le C_V/c^2,\quad
\mathbb E(R+1+bG)^2\le C_T/c^2,
\]

and E(2R+1+sH)^2<=C_(U,A). These inequalities use q^s>=rho and
c<=1/4. The renewal moment recurrences also give

\[
\mathbb E D_s^2\le\frac1{c^2q^s}
\left(2+\frac{2c^2R}{q}\right)\le\frac{C_D}{c^2}.
\tag{17}
\]

Define the finite energy constants

\[
\boxed{A_s=L_s^2J_sC_UC_V,}
\]

\[
\boxed{B_s=(R+2)^2C_{U,A}C_T+3C_D
+3(1+R^2)^2C_T+3/16.}
\tag{18}
\]

### Facilitated flips

For every actual i>=2 use the auxiliary iid extension. The complete
birth input window is [i-R,i+R], and at most L_s marks change in
i+1,...,i+R. Scan disjoint zero words of length s strictly before that
input window, and disjoint 0^s1 words strictly after it. The unchanged
facilitator supplies a common retained left anchor after the successful
zero word; the right successful word supplies a common retained right
anchor. Their scan indices H,G are independent of each other and of the
entire local pivotal event.

Every intermediate marker edit has gaps bounded by U=2R+sH and
V=R+bG, so its total magnitude is at most L_sUV. Restricting to the
counted window and replacing exterior anchors by the fixed counting
endpoints only shortens the corresponding gaps. The actual finite change
vanishes whenever the auxiliary pivotal event fails. Multiplying (15)
by the actual birth rate c proves a contribution at most A_s c^(m_s-1)
per interior site. The reservoir contribution is exactly zero.

### Exchanges whose source is inside the counted window

For an oriented physical exchange 10->01 at i>=R+2, the changed marks
lie in [i,i+R+1]. The common right anchor has distance at most
T=R+1+bG, also after clipping to N+1. If the source is unretained, the
common left anchor comes from the same zero-block construction. It is
strictly before i: otherwise the first excitation after s zeros would
force the source to be retained. At most R+2 edits, each with left gap
bounded by 2R+1+sH, give the first term of B_s.

If the source is retained, the destination i+1 is retained after exchange
at every pruning level. At level one this follows from 01. At level t>=2
its possible predecessor i+1-t is unchanged and was absent by minimum
separation from the original retained source. Move the source mark first.
The triangular-gap increment is exactly L-(r_0-i)+1, where L is its old
backward gap. The common destination mark then bounds the left gaps of
the remaining at most R edits by R. Therefore

\[
|\Delta F_N|\le L+(1+R^2)T+1.
\]

The clipped L is at most the stationary Palm gap D_s. Conditioning the
next physical bit to zero does not alter this backward-gap law. Keeping
the retained-source indicator until this pointwise bound, then discarding
it within nonnegative expectations, gives the last three terms of B_s.
The actual oriented source probability is cq<=c, yielding B_s/c per bond.

### Every crossing-buffer exchange

For bonds i=1,...,R+1, every counted changed mark lies between R+2 and
i+R+1<=2R+2. The fixed counting endpoint R+1 therefore bounds each
edit's left gap by R+1. There are at most R+2 edits, so

\[
|\Delta F_N|\le(R+2)(R+1)T.
\]

Their energy per bond is at most (R+2)^2(R+1)^2 C_T/c. Since
C_(U,A)>=(2R+1)^2>=(R+1)^2, this is already bounded by the first
term of B_s/c. This includes bond (1,2), which may change the first
counted marker even though the witness is independent of eta_1.

All actual transitions, both physical endpoints, and all crossings are
covered. Counting one reversible orientation gives exactly the usual
Dirichlet form, with no missing factor one half. Summing proves

\[
\boxed{\mathcal E_A(F_N)\le A_sNc^{m_s-1},\qquad
\mathcal E_B(F_N)\le B_sN/c.}
\tag{19}
\]

## 7. Variational conclusion and the remaining density range

The actual finite East process is irreducible for 0<c<1 even at epsilon=0.
By (14), the witness is nonconstant under the theorem's small-density
hypotheses. The finite covariance variational inequality and (19) give

\[
\tau_N\ge
\frac{\operatorname{Cov}(K,F_N)^2}
{Ncq[\mathcal E_A(F_N)+\epsilon\mathcal E_B(F_N)]}
\ge\frac1{16q(A_sc^{m_s+2}+B_s\epsilon c^2)}.
\]

Dropping q<=1 proves (2), and tau_N<=1/gamma_N gives its gap upper
bound. If epsilon>=c^(m_s), the denominator in (2) is at most
16(A_s+B_s) epsilon c^2.

The actual count trial also gives

\[
\tau_N\ge\frac{N}{1+(N-1)c}
=\frac1c\frac{Nc}{Nc+q}\ge\frac1{2c},
\tag{20}
\]

because Nc>=M_s>=1. For delta_s<=c<=1/4, if epsilon>=c^(m_s),
then epsilon c>=delta_s^(m_s+1). The count trial alone implies
tau_N>=delta_s^(m_s+1)/(2 epsilon c^2). Thus the explicit constant

\[
\boxed{C_s=\max\{2,\ 16(A_s+B_s),\ 2(4s)^{m_s+1}\}}
\tag{21}
\]

covers both density intervals and both lower bounds on tau_N. Taking
reciprocals yields the upper bound in (3). Finally the preceding all-size
block theorem gives
gamma_N>=min(c/288,epsilon c^2/9216), and hence the opposite bounds
in (3)-(4). The proof uses no averaging limit.

## 8. Verification and scope

Run `python verify_finite_all_algebraic.py` with SymPy installed. The saved
`finite_all_algebraic_results.json` records a successful exact run covering:

- 742400 actual finite configurations at cutoffs one through five and
  selected chain lengths from eight through eighteen;
- 3261696 enabled births, including 371200 reservoir increments verified
  to be exactly zero;
- 2890496 oriented exchanges, including 2093120 crossing-buffer exchanges;
- 44 rational finite mean, covariance and energy cases, with independent
  no-marker sequences computed from the renewal generating function;
- 138348 stationary no-marker input words and 1023408 coordinate pairs,
  including 174898 pivotal coordinate pairs and 82609 explicit untouched
  success-word exclusions;
- 48 exact derivative/influence/envelope comparisons, including short
  intervals and the extra left input coordinates;
- symbolic universal identities for the weighted derivative constant,
  covariance factor and threshold margin, and rational constant checks
  at sixteen cutoffs;
- exact covariance checks at the actual finite theorem thresholds
  (s,N,c)=(1,868,1/4),(1,1736,1/8),(2,5856,1/8).

The large exact normalized covariances are saved as complete numerator
and denominator integers in hexadecimal notation; their comparisons
with one quarter use exact rational arithmetic. The checker uses no
floating-point inequality tests. It checks the pivotal-coordinate block
exclusion itself, not only a grid evaluation of the resulting bound.

The universal proof is the influence estimate (10), its summation (11),
the signed finite comparison (13), and the actual conditional transition
bounds. Finite tests alone do not prove this hierarchy. The explicit
threshold is polynomial in the cutoff and can be evaluated for a cutoff
chosen as a function of c provided sc<=1/4. A sharper pivotal constant
may be substituted only after separately proving (15) for that constant.
The theorem does not claim optimal constants or a full Lean formalization.
