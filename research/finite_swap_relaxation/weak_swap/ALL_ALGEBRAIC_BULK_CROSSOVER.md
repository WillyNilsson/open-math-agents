# Protected markers at every fixed algebraic exchange scale

12 December 2026. Project direction: Willy Nilsson. Mathematical derivation,
proof and verification: ChatGPT. This is a written theorem with an exact
computational cross-check. Its arbitrary-cutoff argument is proved below;
finite enumeration is not being substituted for that argument. This note
is not a Lean formalization.

The pruning construction and the method of growing an interval to find
successive excitations have established East-model antecedents. We credit
Chleboun, Faggionato and Martinelli, *Time scale separation and dynamic
heterogeneity in the low temperature East model*,
[arXiv:1212.2399v2](https://arxiv.org/abs/1212.2399v2), Section 5.2.2,
Remark 5.6, Lemma 5.11 and its subsequent interval-growing construction.
Their convention calls the facilitating state zero. The symmetric-buffer
lemma below is a self-contained fixed-cutoff version in our convention.
No mathematical-priority claim is made for this methodology or for the
resulting excitation-exchange bounds.

## 1. Statement and scope

Use the same N-site East-plus-adjacent-excitation-exchange process, with
fixed left excitation eta_0=1, birth rate c eta_(i-1), death rate
q eta_(i-1), q=1-c, and exchange rate epsilon for each unequal adjacent
pair. The exchange process leaves the original flip clocks unchanged.
Let gamma_N be its spectral gap and let tau_N be the integrated equilibrium
covariance of K=sum_i eta_i divided by Var(K)=Ncq.

For every positive integer cutoff s define

\[
R=R_s=\frac{s(s+1)}2,\qquad
m=m_s=\lfloor\log_2s\rfloor+2,\qquad
S=S_s=\frac{s(s+1)(2s+1)}6,\qquad
\delta_s=\frac1{4S}.
\tag{1}
\]

Explicit positive rational constants A_s, B_s and C_s are specified in
Section 6. For 0<c<=delta_s and epsilon>=0, the level-s witness gives

\[
\boxed{\liminf_{N\to\infty}\tau_N\ge
\frac1{4(A_sc^{m_s+2}+B_s\epsilon c^2)},\qquad
\limsup_{N\to\infty}\gamma_N\le
4(A_sc^{m_s+2}+B_s\epsilon c^2).}
\tag{2}
\]

For every fixed 0<c<=1/4 and **epsilon>=c^{m_s}**, it follows that

\[
\boxed{\frac1{9216}\min(c,\epsilon c^2)
\le\liminf_N\gamma_N\le\limsup_N\gamma_N
\le C_s\min(c,\epsilon c^2),}
\tag{3}
\]

\[
\boxed{\frac1{C_s}\max\{c^{-1},(\epsilon c^2)^{-1}\}
\le\liminf_N\tau_N\le\limsup_N\tau_N
\le9216\max\{c^{-1},(\epsilon c^2)^{-1}\}.}
\tag{4}
\]

Therefore every fixed algebraic lower scale is covered. For a fixed real
alpha>0, take k=max(2,ceil(alpha)) and s=2^(k-2). Then m_s=k and
epsilon>=c^alpha implies epsilon>=c^k, so (3)-(4) apply with constants
depending only on alpha. The constants are intentionally conservative.
The sharper constants and finite-size ranges from the earlier fixed-cutoff
theorems remain useful.

These are bulk liminf/limsup statements. The limit N->infinity is taken
separately at each fixed c and epsilon; existence of a thermodynamic limit
is not assumed. This theorem does not supply a uniform finite Nc threshold,
uniform constants as alpha grows, or a conclusion for exchange rates
smaller than every fixed power of c.

## 2. A deterministic barrier and the exact pivotal seed count

For a configuration eta on the integers, set

\[
a_0(i)=\eta_i,\qquad
a_t(i)=a_{t-1}(i)[1-a_{t-1}(i-t)],\quad t\ge1.
\tag{5}
\]

Marks are only removed. An induction gives separation at least t+1
between level-t marks: pairs closer than t are already absent, and a
pair at separation exactly t loses its right mark. The same induction
shows that a_t(i) depends only on eta in [i-R_t,i]. Thus a birth at zero
can change level-s marks only in [0,R_s], and their collective input is
contained in [-R_s,R_s].

### Isolation lemma

Let two initial configurations agree outside an integer interval I=[a,b]
of span ell=b-a>=1. Assume their left endpoint a is occupied in both and
both configurations are zero on

\[
[a-\ell,a-1]\ \cup\ [b+1,b+\ell].
\tag{6}
\]

Then their level-ell marker configurations agree everywhere.

**Proof.** The mark at a survives every level t<=ell, because there was no
initial mark within ell sites on its left. At level ell, separation
ell+1 therefore leaves a as the only possible mark in I. Positions left
of a have identical trajectories by causality. Positions in the right
zero buffer stay zero. For a position y>=b+ell+1, an update of level
t<=ell consults only y and y-t>=b+1, so induction gives identical
trajectories to the right as well. This proves agreement on all of Z.
All subsequent levels also agree, since they apply the same deterministic
map to identical marker configurations. QED.

### Pivotal birth theorem

Suppose eta_(-1)=1 and eta_0=0, and let eta^+ be obtained by adding the
excitation at zero. If a_s(eta) differs from a_s(eta^+), then eta has at
least

\[
\boxed{m_s=\lfloor\log_2s\rfloor+2}
\tag{7}
\]

occupied sites in the causal window [-R_s,R_s], including the facilitator
at -1 and excluding the new birth.

**Proof.** First set every initial bit outside [-R_s,R_s] to zero. This
preserves every possibly changed level-s marker in [0,R_s]. The truncated
pair still has a discrepancy, and its original occupied sites all lie in
that window.

Start an interval I_1=[-1,0] of span ell_1=1, with the facilitator as its
first selected occupied site. Its left endpoint is common and occupied.
Whenever a current interval I_j=[a_j,b_j] has span ell_j<=s, the isolation
lemma shows that some original occupied site must occur outside I_j
within ell_j sites of one of its endpoints. Otherwise the two outputs
would agree by level ell_j and hence at level s, a contradiction.
Adjoin any such site and enlarge to its convex hull with I_j. This selects
a new original occupied site, keeps a common occupied left endpoint, and
gives

\[
\ell_{j+1}\le2\ell_j,\qquad \ell_j\le2^{j-1}.
\tag{8}
\]

For each j<=floor(log_2 s)+1, the last upper bound is at most s, so the
construction must select one further occupied site. It consequently
selects at least m_s distinct original excitations. Because the truncated
configuration has no excitations outside the causal window, all selected
sites belong to that window. QED.

This proof makes no monotonicity assumption about the set of pivotal
patterns. In particular it does not assert that every pivotal pattern
contains one of the minimal pivotal patterns; that assertion already
fails at cutoff four.

### Sharpness

For k>=2 take the k-excitation source configuration

\[
E_k=\{-1,1,3,7,\ldots,2^{k-1}-1\},
\tag{9}
\]

and compare it with E_k union {0}. The two outputs differ for every
cutoff 2^(k-2)<=s<2^(k-1), so (7) is the exact minimum.

Here is an induction proving the assertion. For k=2, level one retains
the site 1 in the source and removes it after the birth. For k>=3 put
L=2^(k-2), and assume the assertion for the first k-1 excitations. At
level L-1, that shorter pair consists of the common mark -1 and the mark
L-1 in exactly one of the two configurations. The added mark 2L-1 has
initial left gap L, so survives all earlier levels. At level L it is
removed in precisely the configuration containing L-1; the mark L-1
itself, if present, is simultaneously removed by the common mark -1.
After this level the two configurations contain -1, with 2L-1 present in
exactly one. That last gap has length 2L, so the discrepancy persists
through level 2L-1. The source in (9) fits inside [-R_s,R_s] throughout
the stated range: for s>=2, 2L-1<=2s-1<=R_s; the s=1 case is immediate.

## 3. The arbitrary-cutoff pivotal probability

The input window has 2R_s+1 bits. The facilitator is fixed to one and the
birth source to zero, leaving 2R_s-1 independent Bernoulli(c) bits. By
the pivotal theorem, at least m_s-1 of them must be occupied. A union
bound over subsets of that size gives, with

\[
J_s=\binom{2R_s-1}{m_s-1},
\]

\[
\boxed{\mathbb P(\eta_{i-1}=1,\eta_i=0,
\text{a level-s mark changes})\le J_sc^{m_s}.}
\tag{10}
\]

Indeed the source event contributes cq and each selected subset
contributes c^(m_s-1); dropping q only enlarges the bound. Extra occupied
bits may change pivotality in either direction and cause no problem for
this union bound. Equation (10) is a consequence of the deterministic
proof for every s, not an extrapolation from finite screens.

## 4. Renewal identity and an explicit covariance range

Under two-sided iid Bernoulli(c) equilibrium, the level-s marks form a
stationary renewal process. If D_(j-1) is the Palm gap between consecutive
level-(j-1) marks and r_j=P(D_(j-1)=j), pruning retains a mark precisely
when its incoming gap exceeds j. Starting at a retained mark, stop at
the first subsequent previous-level gap exceeding j. This gives

\[
D_j=jH+B,\quad
\mathbb P(H=h)=(1-r_j)r_j^h,\quad
B\sim(D_{j-1}\mid D_{j-1}>j),
\tag{11}
\]

with independent H,B. The iid gap sequence regenerates at each such
stop. The backward gap at a retained mark has the same Palm law, without
length bias. Consequently, writing G_j(z)=E z^(D_j),

\[
G_0(z)=\frac{cz}{1-qz},\qquad
G_j(z)=\frac{G_{j-1}(z)-r_jz^j}{1-r_jz^j},
\tag{12}
\]

\[
\mathbb E D_j=\frac{\mathbb E D_{j-1}}{1-r_j},\qquad
\mathbb E D_j^2=\frac{\mathbb E D_{j-1}^2}{1-r_j}
+\frac{2jr_j\mathbb E D_{j-1}}{(1-r_j)^2}.
\tag{13}
\]

For the witness counting intervals without a level-s marker, renewal
reward gives the stationary mean per site

\[
f_s(c)=\frac{\mathbb E[D_s(D_s-1)]}{2\mathbb E D_s}
=\frac qc+\sum_{j=1}^s\frac{jr_j(c)}{1-r_j(c)}.
\tag{14}
\]

For completeness, r_j is a Boolean-event probability on j independent
future bits. Condition on a level-(j-1) mark at zero. That mark is present
at every preceding level. During an update of level t<=j-1, a positive
site x<t is already unmarked, because level-(t-1) marks have separation
at least t from zero. At a positive site x>=t, its predecessor x-t is
nonnegative. Thus the positive evolution through level j-1 is obtained
using only the positive initial bits and a permanently retained mark at
zero, independently of the negative history. The event that j is a
level-(j-1) mark is exactly the event D_(j-1)=j, since all smaller gaps
are impossible. It depends only on eta_1,...,eta_j, and it requires
eta_j=1. Hence

\[
0\le r_j(c)\le c,\qquad |r_j'(c)|\le j.
\tag{15}
\]

The derivative bound holds for every Boolean event of j iid bits: its
derivative is the sum, over coordinates, of the expectation of the
difference between that coordinate being one and zero. Each difference
lies between -1 and 1. No monotonicity of the event is needed.

For c<=1/4, equations (14)-(15) imply

\[
f_s'(c)=-c^{-2}+\sum_{j=1}^s\frac{jr_j'(c)}{(1-r_j(c))^2}
\le-c^{-2}+\frac{16}{9}S_s.
\]

If c<=delta_s=1/(4S_s), then (16/9)S_s c^2<=1/9, since S_s>=1. With
p=cq this gives

\[
\boxed{-pf_s'(c)\ge\frac{8q}{9c}\ge\frac{2}{3c}
>\frac1{2c}.}
\tag{16}
\]

This supplies an explicit fixed-cutoff density range, without relying on
an unspecified small-c remainder. The boundary argument in Section 7
gives Cov(K,F_N^(s))/N -> p f_s'(c).

The same renewal recurrences and r_j<=c give a useful Palm moment:

\[
\mathbb E D_s\le\frac1{cq^s},\qquad
\frac{\mathbb E D_s^2}{\mathbb E D_s}
\le\frac2c+\frac{2cR_s}{q},
\]

\[
\boxed{\mathbb E D_s^2\le C_{D,s}/c^2,\qquad
C_{D,s}=\left(\frac43\right)^s\left(2+\frac{R_s}{6}\right),
\quad 0<c\le\tfrac14.}
\tag{17}
\]

## 5. Conditional energy bounds from independent outside anchors

The finite witness F_N^(s) is the sum of g(d)=d(d-1)/2 over successive
marker gaps, with permanently retained left endpoint zero and counting
right endpoint N+1. Inserting a mark into a gap with pieces L,R changes
the sum by -LR; removing a mark changes it by LR. In the stationary
infinite sequence a local jump means this finite gap-sum change between
common bounding marks, never a difference of two divergent sums.

A word 0^s1 forces a retained level-s mark at its last site. Indeed its
occupied last site has no predecessor within distance s at any stage.
We use such words on the right, and all-zero blocks on the left followed
by a specified existing excitation. The latter construction keeps the
left anchor's distance moments bounded as c decreases.

### Births

An enabled birth at i leaves a_1(i)=0, so its changed level-s marks lie
in i+1,...,i+R. There are at most

\[
M_s=2\lceil s/2\rceil
\tag{18}
\]

mark edits, because each of the old and new sets, with minimum separation
s+1, has at most ceil(R/(s+1)) marks in that R-site interval.

Strictly to the left of the complete input window [i-R,i+R], scan
disjoint s-bit all-zero blocks. Their first success index H is positive
geometric(q^s). The first occupied site after a successful block occurs
no later than the unchanged facilitator i-1, and is a common retained
mark. Strictly to the right of that window scan disjoint (s+1)-bit words
0^s1, with first success index G positive geometric(cq^s). The successful
word gives a common right retained mark. H and G are independent of
each other and of the entire local birth input pattern.

Every intermediate insertion or removal, in any order, has neighboring
gap lengths bounded by

\[
U=2R+sH,\qquad V=R+(s+1)G,
\]

because the common bounding marks are never changed. Therefore
|Delta F|<=M_s U V. The explicit constants in Section 6 give
E U^2<=C_U and E V^2<=C_V/c^2 on 0<c<=1/4. Multiplying the pivotal
probability (10) by the actual birth rate c, and using independence from
that complete local event, gives the East energy per site

\[
\boxed{e_A^{(s)}(c)\le A_s c^{m_s-1},\qquad
A_s=M_s^2J_sC_UC_V.}
\tag{19}
\]

Counting only births is the correct reversible orientation for the East
Dirichlet form. There is no Cauchy-Schwarz loss in the pivotal probability:
the variables controlling both gaps were sampled outside its entire
input window.

### Adjacent exchanges

Use the reversible orientation 10->01 at i,i+1, whose equilibrium
probability is cq. Its changed marks lie in i,...,i+R+1. A right search
strictly beyond i+R+1 gives a common retained mark at distance at most

\[
T=R+1+(s+1)G,\qquad \mathbb E T^2\le C_T/c^2.
\]

If the source i is not retained, use all-zero s-blocks strictly before
i-R. The first subsequent occupied site is no later than i. It cannot
equal i in this case, since that would force i to be retained. It is
therefore a common mark strictly left of the edit window. Every edit has
left gap at most U_A=2R+1+sH. There are at most R+2 edits. Keeping the
case indicator until the pointwise bound is established, and then
dropping it, gives

\[
\mathbb E[\mathbf1_A(\Delta F)^2\mid10]
\le(R+2)^2 C_{U,A}C_T/c^2.
\tag{20}
\]

If the source i is retained, the destination i+1 is retained after the
swap at every cutoff. At level one this follows from the new bits 01.
Inductively the destination survives level t-1; for t>=2 its possible
predecessor i+1-t is unchanged and was not a level-(t-1) mark, since
the original retained i imposes minimum separation t at that level.

Move the source mark first. If its old neighboring gaps are L,r_0-i, the
exact first change is L-(r_0-i)+1, whose magnitude is at most L+T+1.
The remaining at most R edits lie in i+2,...,i+R+1. The permanent mark
at i+1 bounds their left gaps by R, and the common right anchor bounds
their right gaps by T. Hence

\[
|\Delta F|\le L+(1+R^2)T+1.
\]

Conditioned on a retained source mark, the backward gap L has law D_s.
The extra condition eta_(i+1)=0 concerns an independent future bit and
does not change that law. The inequality (x+y+z)^2<=3(x^2+y^2+z^2),
the Palm moment (17), and c^2<=1/16 give

\[
\mathbb E[\mathbf1_B(\Delta F)^2\mid10]
\le[3C_{D,s}+3(1+R^2)^2C_T+3/16]/c^2.
\tag{21}
\]

Adding (20)-(21) and multiplying by cq<=c proves

\[
\boxed{e_B^{(s)}(c)\le B_s/c.}
\tag{22}
\]

Only the 10->01 orientation is counted; detailed balance makes this equal
to the usual one-half sum over the two swap orientations.

## 6. Explicit constants

All quantities here depend only on the fixed positive integer s. Put
rho=(3/4)^s, b=s+1, a=R+1, w=2R+1, and use R,m,S from (1). Set

\[
C_U=4R^2+\frac{4Rs-s^2}{\rho}+\frac{2s^2}{\rho^2},
\]

\[
C_V=\frac{R^2}{16}+\frac{2Rb-b^2}{4\rho}
+\frac{2b^2}{\rho^2},
\]

\[
C_T=\frac{a^2}{16}+\frac{2ab-b^2}{4\rho}
+\frac{2b^2}{\rho^2},
\]

\[
C_{U,A}=w^2+\frac{2ws-s^2}{\rho}+\frac{2s^2}{\rho^2},
\qquad C_{D,s}=\left(\frac43\right)^s\left(2+\frac R6\right).
\tag{23}
\]

Every coefficient in these expressions is nonnegative for s>=1. If X
is positive geometric(r), then E X=1/r and E X^2=(2-r)/r^2. Expanding
the relevant square, substituting q^s>=rho and c<=1/4, proves exactly
the moment bounds used above. In particular the c^-2 right-gap moment
is kept separate from the density-uniform left-gap moment.

Finally define

\[
\boxed{A_s=M_s^2\binom{2R-1}{m-1}C_UC_V,}
\]

\[
\boxed{B_s=(R+2)^2C_{U,A}C_T+3C_{D,s}
+3(1+R^2)^2C_T+3/16,}
\]

\[
\boxed{C_s=\max\{1,\ 4(A_s+B_s),\ (4S_s)^{m_s+1}\}.}
\tag{24}
\]

These explicit constants are rational and can be evaluated without any
optimization or numerical root-finding. Their size is not a prediction
of the physical prefactor.

## 7. Physical boundaries and the bulk passage

On the finite chain set eta_0=1, retain a_t(0)=1, and put marks at negative
positions equal to zero. The finite rule agrees with the stationary local
rule beyond the first R_s sites. At each fixed 0<c<1, an interval of
length r without a level-s mark has an exponentially decaying probability:
disjoint 0^s1 blocks would each supply a mark, with independent success
probability cq^s. The same statement holds after conditioning a fixed
local source pattern, with a fixed factor for that conditioning.

All gap moments, including eighth moments, are consequently bounded
uniformly in N at fixed c and s. Physical or counting endpoints shorten
the anchor search. Couple finite and stationary sequences on their shared
interior bits. Their local witness jumps agree once a common left anchor
is found beyond the first R_s boundary-affected sites and a common right
anchor is found before N+1. The failure probability decays geometrically
with the distance from that fixed left strip and the right end. A jump
is a bounded sum of gap products. Eighth gap moments and Cauchy-Schwarz
therefore bound the expected squared-jump discrepancy by a quantity that
tends to zero with that distance. The finitely many reservoir and end
events have bounded energy at fixed c,s. Cesaro averaging gives

\[
\limsup_N\mathcal E_A(F_N^{(s)})/N\le A_sc^{m_s-1},\qquad
\limsup_N\mathcal E_B(F_N^{(s)})/N\le B_s/c.
\tag{25}
\]

To justify covariance differentiation, let v_r(c) be the stationary
probability of no level-s mark on r consecutive sites. This event depends
on at most r+R_s iid bits, so

\[
|v_r'(c)|\le\frac{r+R_s}{\min(c,q)}v_r(c).
\]

On a compact neighborhood of any fixed c, the block tail gives a common
geometric bound for both v_r and its derivative. Their sums can be
differentiated termwise. At most R_s intervals of any fixed length meet
the exceptional left strip; their total contribution and derivative are
O_(c,s)(1). The ordinary right-length truncation is controlled by the
same summable tails. Therefore

\[
\frac1N\mathbb E F_N^{(s)}\longrightarrow f_s(c),\qquad
\boxed{\frac1N\operatorname{Cov}(K,F_N^{(s)})
\longrightarrow cq f_s'(c).}
\tag{26}
\]

Here the finite identity Cov(K,F)=cq (d/dc) E F uses only the product
Bernoulli law on the N physical bits. The fixed facilitating boundary
does not enter its derivative.

## 8. Variational conclusion and extension to all c<=1/4

For sufficiently large N, (16) and (26) make the witness nonconstant.
The finite East chain is irreducible for 0<c<1, so its energy is positive
even when epsilon=0. The covariance variational inequality gives

\[
\tau_N\ge
\frac{\operatorname{Cov}(K,F_N^{(s)})^2}
{Ncq\,\mathcal E_{A+\epsilon B}(F_N^{(s)})}.
\]

Using the deliberately relaxed magnitude 1/(2c) in (16), and (25), proves

\[
\liminf_N\tau_N\ge
\frac1{4q(A_sc^{m_s+2}+B_s\epsilon c^2)}
\ge\frac1{4(A_sc^{m_s+2}+B_s\epsilon c^2)}.
\]

Since tau_N<=1/gamma_N, this also proves the gap upper bound in (2).
If epsilon>=c^{m_s}, its denominator is at most
4(A_s+B_s) epsilon c^2. The actual count trial additionally gives
liminf tau_N>=1/c and limsup gamma_N<=c.

For delta_s<=c<=1/4, use that count trial alone: if epsilon>=c^{m_s}, then

\[
\epsilon c\ge c^{m_s+1}\ge\delta_s^{m_s+1}.
\]

Thus liminf tau_N>=1/c>=delta_s^{m_s+1}/(epsilon c^2), with the inverse
gap statement as well. The last term in C_s covers this entire remaining
density interval. The union of the two density ranges gives

\[
\liminf\tau_N\ge C_s^{-1}
\max\{c^{-1},(\epsilon c^2)^{-1}\},\qquad
\limsup\gamma_N\le C_s\min(c,\epsilon c^2).
\]

Finally the previously proved all-size block comparison, valid for
0<c<=1/2 and epsilon>0, states

\[
\gamma_N\ge\min\{c/288,\epsilon c^2/9216\}
\ge\frac1{9216}\min(c,\epsilon c^2).
\]

Together with tau_N<=1/gamma_N it supplies the other halves of (3)-(4).

## 9. Verification and limits of the certificate

The companion `verify_all_algebraic_bulk.py` uses independent sparse-set
and bit-parallel pruning implementations. It checks finite instances of
the isolation lemma, exhausts every source pattern below the predicted
seed threshold for cutoffs one through eight, tests the sharpness family
beyond those cutoffs, and compares finite-word r_j probabilities with
the renewal PGF recurrence. It evaluates all constants using rational
arithmetic and checks their moment and covariance inequalities.

These checks support the written derivation. The universal barrier,
renewal, conditional-energy and boundary arguments are the proofs of the
arbitrary-cutoff result. No finite collection of screens is claimed to
prove an unbounded hierarchy. A Lean formalization of this general
hierarchy, a uniform finite-size covariance estimate, and exchange
scales below every fixed algebraic power remain outside this note.
