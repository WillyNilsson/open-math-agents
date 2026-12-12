# A protected-marker transfer principle and the bulk fourth-power swap threshold

12 December 2026. Project direction: Willy Nilsson. Mathematical derivation,
proof and verification: ChatGPT. This is a computer-assisted written bulk
theorem. The finite Boolean calculation is exhaustive and exact; the
probabilistic arguments below are written proofs, not Lean formalizations.

The gap-pruning construction is established East-model methodology. We
credit Chleboun, Faggionato and Martinelli, [arXiv:1212.2399v2](https://arxiv.org/abs/1212.2399v2),
Section 5.2.2, equations (5.12)-(5.13) and Remark 5.6, after reversing the
zero/one convention. No mathematical-priority claim is made for the
construction or the combined excitation-exchange bounds.

## 1. Statement

Consider the same N-site East-plus-adjacent-excitation-exchange process.
The left boundary is permanently excited, the facilitated heat-bath flip
clocks are unchanged, and each adjacent unequal pair exchanges at rate
epsilon. Let gamma_N be the spectral gap and tau_N the equilibrium count
correlation integral divided by Var(K)=Nc(1-c). Put q=1-c and p=cq.

For every fixed 0<c<=1/4 and epsilon>=0, the fourth-level witness below gives

\[
\boxed{\liminf_{N\to\infty}\tau_N\ge
\frac1{729000000c^6+1170000000\epsilon c^2},}
\tag{1}
\]

\[
\boxed{\limsup_{N\to\infty}\gamma_N\le
729000000c^6+1170000000\epsilon c^2.}
\tag{2}
\]

Consequently, using the existing all-size block comparison and count trial,
for every fixed 0<c<=1/4 and **epsilon>=c^4**, with C=2000000000,

\[
\boxed{\frac1{9216}\min(c,\epsilon c^2)
\le\liminf_N\gamma_N\le\limsup_N\gamma_N
\le C\min(c,\epsilon c^2),}
\tag{3}
\]

\[
\boxed{\frac1C\max\{c^{-1},(\epsilon c^2)^{-1}\}
\le\liminf_N\tau_N\le\limsup_N\tau_N
\le9216\max\{c^{-1},(\epsilon c^2)^{-1}\}.}
\tag{4}
\]

No existence of a thermodynamic limit is assumed. The limit is taken
separately at each fixed c and epsilon. The added c^4<=epsilon<c^3 region
has no new uniform finite-size threshold here. These deliberately large
constants establish matching powers, not useful numerical prefactors.
Earlier, stronger constants remain applicable in their original ranges.

## 2. A general renewal identity for the pruning hierarchy

On an iid Bernoulli(c) sequence on the integers, define a_0(i)=eta_i and

\[
a_s(i)=a_{s-1}(i)[1-a_{s-1}(i-s)],\qquad s\ge1.
\tag{5}
\]

Induction shows that level-s marks have separation at least s+1, and that
a_s(i) depends only on the bits from i-R_s through i, where
R_s=s(s+1)/2. The rule is causal: changing bit i affects marks only in
i through i+R_s. The word 0^s1 guarantees a level-s mark at its last site,
regardless of the preceding bits.

**Renewal lemma.** Let D_{s-1} be the gap between level-(s-1) marks under
their Palm law, and let r_s=P(D_{s-1}=s). Then the level-s marks are again
renewal, with independent successive gaps distributed as

\[
D_s=sJ+B,\quad
P(J=j)=(1-r_s)r_s^j,\quad B\sim(D_{s-1}\mid D_{s-1}>s),
\tag{6}
\]

where J and B are independent. If G_s is the gap probability-generating
function, then

\[
G_s(z)=\frac{G_{s-1}(z)-r_sz^s}{1-r_sz^s},\quad
\mathbb ED_s=\frac{\mathbb ED_{s-1}}{1-r_s},
\tag{7}
\]

\[
\mathbb ED_s^2=
\frac{\mathbb ED_{s-1}^2}{1-r_s}
+\frac{2sr_s\mathbb ED_{s-1}}{(1-r_s)^2}.
\tag{8}
\]

To prove the lemma, retain a mark precisely when its incoming previous-level
gap exceeds s. Starting at a retained mark, stop at the first subsequent
gap exceeding s. The preceding gaps all equal s. The iid gap sequence
regenerates at each such stop. Looking backward from a retained mark gives
the same gap law: the current incoming long gap is followed backward by
an independent geometric run of preceding short gaps. This is observation
at a retained mark and introduces no length bias.

The initial law is D_0=Geom(c), with G_0(z)=cz/(1-qz). If F_N^(s) counts
intervals with no level-s mark, its stationary mean per site is

\[
f_s(c)=\frac{\mathbb E[D_s(D_s-1)]}{2\mathbb ED_s}
=\frac qc+\sum_{j=1}^s\frac{jr_j}{1-r_j}.
\tag{9}
\]

The second equality follows directly from (7)-(8). It is a reusable
identity for every fixed cutoff. Also r_s<=c: the event D_{s-1}=s requires
an occupied bit at s, and that bit is independent of the retained-mark
event at zero, which depends only on nonpositive bits.

For cutoff four, exact extraction of the first surviving coefficients gives

\[
r_1=c,\qquad r_2=p,\qquad r_3=p,\qquad r_4=p(1-p).
\]

Thus

\[
\mathbb ED_4=\frac1{p(1-p)^2(1-p+p^2)},\qquad
f_4(c)=\frac1p-2+\frac{5p}{1-p}
+\frac{4p(1-p)}{1-p+p^2}.
\tag{10}
\]

## 3. Covariance and a retained-gap moment

The finite witness uses eta_0=1, a_s(0)=1 and marks at negative positions
zero, with the same recursion on physical sites. It is the triangular
gap sum with endpoints 0 and N+1. The endpoint N+1 is a counting device.
The fixed-density boundary and differentiation justification is in Section
7. It gives

\[
\frac{\operatorname{Cov}(K,F_N^{(4)})}{N}
\longrightarrow p f_4'(c).
\tag{11}
\]

Put d=1-2c. Differentiating (10) yields

\[
-pf_4'(c)=\frac d p\left[
1-\frac{5p^2}{(1-p)^2}
-\frac{4p^2(1-2p)}{(1-p+p^2)^2}\right].
\]

For c<=1/4, one has p<=3/16 and d/q>=2/3. The bracket is at least
`1-9(3/13)^2=88/169`. Therefore

\[
\boxed{-pf_4'(c)\ge\frac{176}{507c}>\frac1{3c}.}
\tag{12}
\]

We also require the second moment of the backward gap at a retained mark.
Using r_j<=c in (7)-(8),

\[
\mathbb ED_s\le\frac1{cq^s},\qquad
\frac{\mathbb ED_s^2}{\mathbb ED_s}
\le\frac2c+\frac{2cR_s}{q}.
\]

For s=4 and R_4=10 this implies

\[
\boxed{\mathbb ED_4^2\le
\frac1{c^2}\left(\frac43\right)^4
\left(2+\frac{10}{6}\right)
=\frac{2816}{243c^2}<\frac{12}{c^2}.}
\tag{13}
\]

## 4. The exhaustive local birth certificate

Fix an enabled birth at i, so eta_(i-1)=1 and eta_i=0. Only the 21 bits
in i-10,...,i+10 can affect whether this birth changes any level-four mark.
Nineteen bits are free. The companion verifier exhausts all 2^19 choices
and compares the bit-parallel recurrence with an independent positionwise
Boolean truth table on every affected position.

If k is the number of occupied free bits, the exact numbers n_k of pivotal
windows, for k=0,...,19, are

```
0, 0, 0, 7, 92, 571, 2221, 6059, 12292, 19183,
23493, 22822, 17652, 10845, 5247, 1967, 556, 113, 15, 1.
```

Consequently the probability of the enabled source pattern and a marker
change is

\[
cq\sum_{k=0}^{19}n_kc^kq^{19-k}
=c^4q\,\beta(c),
\tag{14}
\]

\[
\beta(c)=7-20c+31c^2-33c^3+27c^4-18c^5
+10c^6-4c^7+c^8.
\]

The degree-eight Bernstein coefficients of beta(x/4), on x in [0,1], are

```
7, 51/8, 2607/448, 19079/3584, 87447/17920,
128511/28672, 236521/57344, 124603/32768, 230161/65536.
```

They lie between zero and seven, proving beta(c)<=7 for c<=1/4. This is
an exact rational certificate, without floating-point optimization.

There are at most four mark edits. An enabled birth leaves a_1(i)=0, so
the affected positions lie in i+1,...,i+10. Each of the old and new
level-four marker sets has minimum separation five and therefore contains
at most two marks in that interval. Their symmetric difference has at
most four elements. The exhaustive calculation independently verifies
this bound; its edit counts for one through four edits are 61792, 49960,
10640 and 744.

The rare-event estimate alone is insufficient for the energy. The next
section bounds the actual gap-weighted jump conditionally on every one
of these local patterns.

## 5. Independent outside anchors and the birth energy

The following anchor construction is useful beyond cutoff four. Given
an unchanged occupied site before an edit window, scan disjoint blocks
of s bits strictly to the left of the local input window. A successful
all-zero block has probability q^s. The first occupied site after that
block occurs no later than the specified unchanged occupied site and is
a retained level-s mark, because it is preceded by at least s zeros.
This gives a common left anchor. It avoids paying the probability of an
extra excitation when controlling the left distance.

For the birth window above, let H be positive geometric(q^4), using only
blocks strictly left of i-10. Let G be positive geometric(cq^4), using
disjoint five-bit blocks strictly right of i+10, where the success word
is 00001. The unchanged facilitating excitation at i-1 guarantees the
common left anchor. The right success word itself guarantees a common
right anchor. H, G and the entire local birth pattern are independent.

For every mark edit at a position in i+1,...,i+10, its left and right
gap lengths are bounded, respectively, by

\[
U=20+4H,\qquad V=10+5G.
\tag{15}
\]

The bounds are deliberately loose by up to one block. Insertions and
removals can be performed in any order: the common bounding anchors are
never changed, so every intermediate gap obeys the same bounds. Removing
a marker with adjacent gaps L,R changes the triangular witness by LR;
inserting one changes it by -LR. Thus `|Delta F|<=4UV`.
In the infinite process, Delta F means this finite local gap-sum change
between common anchors. No difference of two divergent interval sums is
used.

Let rho=q^4>=81/256 and r=cq^4. The exact geometric second moments give

\[
\mathbb EU^2=400+\frac{144}{\rho}+\frac{32}{\rho^2}<1200,
\]

\[
c^2\mathbb EV^2
=100c^2+\frac{75c}{q^4}+\frac{50}{q^8}<600.
\tag{16}
\]

The independence of the outside anchors from the full local pattern is
the reason no rare-event factor is lost in taking these moments. Multiply
(14) by the actual birth rate c and use (16). Counting births alone is
the correct reversible orientation for the East Dirichlet form. Its bulk
energy per site is bounded by

\[
\boxed{e_A^{(4)}(c)
\le16\cdot1200\cdot600\cdot7\,c^3
=80640000c^3\le81000000c^3.}
\tag{17}
\]

## 6. The actual exchange energy

Consider the orientation 10->01 at sites i,i+1. Its probability is cq.
The changed level-four marks lie in i,...,i+11. Scan independent outside
blocks as above, now putting the right five-bit blocks strictly beyond
i+11. If R is the first unchanged right retained marker beyond that
window, then

\[
R-i\le T=11+5G,\qquad c^2\mathbb ET^2<600.
\tag{18}
\]

### Case A: the source site i is not retained

Use the all-zero four-bit blocks strictly before i-10. The first occupied
site after a successful block is a retained mark and occurs at or before
i. In this case it cannot equal i, so it is a common mark strictly left
of the edit window. Every mark edit has left gap at most 21+4H. Its
second moment is

\[
441+\frac{152}{q^4}+\frac{32}{q^8}<1250.
\]

There are at most twelve edits, each with right gap at most T. Keep the
case indicator until the pointwise bound is established, then drop it.
The outside variables are independent of each other and of the source
pattern 10. Consequently

\[
\mathbb E[\mathbf1_A(\Delta F)^2\mid10]
\le\frac{12^2\cdot1250\cdot600}{c^2}
=\frac{108000000}{c^2}.
\tag{19}
\]

### Case B: the source site i is retained

For every cutoff s, an initially retained source i becomes a retained
destination i+1 after 10->01. For s=1 this follows directly from the new
bits 01. Inductively, the destination survives level s-1. Its possible
level-s predecessor is i+1-s, which is unchanged when s>=2 and was not a
level-(s-1) mark: such marks have separation at least s from the original
retained site i. This proves the assertion at the next level.

First move the mark from i to i+1. If its original adjacent gaps are L
and r_0-i, the exact change in the triangular sum is `L-(r_0-i)+1`.
Since r_0<=R, its absolute value is at most L+T+1. Then edit the remaining
differing marks at i+2,...,i+11. There are at most ten, each with left gap
at most ten because the common mark i+1 remains present, and right gap
at most T. Therefore

\[
|\Delta F|\le L+101T+1.
\]

Given a retained mark at i, its backward gap L has the law D_4. The
additional condition eta_(i+1)=0 concerns an independent future bit and
does not change that law. Dropping the case probability for each
nonnegative term and using (13), (18), gives

\[
\mathbb E[\mathbf1_B(\Delta F)^2\mid10]
\le\frac{3\cdot12+3\cdot101^2\cdot600+3/16}{c^2}.
\tag{20}
\]

Adding (19)-(20) and multiplying by cq<=c yields

\[
\boxed{e_B^{(4)}(c)\le130000000/c.}
\tag{21}
\]

Only the 10->01 orientation is counted. Detailed balance makes this equal
to the usual one-half sum over both exchange orientations. The same
case decomposition proves `e_B^(s)=O_s(1/c)` for every fixed cutoff s:
use R_s in place of ten, zero blocks of length s, and 0^s1 right anchors.
All constants are finite and uniform over 0<c<=1/4 at each fixed s.

## 7. Physical boundaries and covariance differentiation

The finite marker agrees with the stationary local rule beyond the first
R_4=10 sites. A disjoint 00001 block forces a retained mark. At each
fixed 0<c<1, an interval of length r without a mark therefore has an
exponentially decaying probability, uniformly in N and position. The
same bound holds after conditioning a fixed local pattern, up to its
positive probability factor. Truncation by the physical or counting
endpoints only shortens the required search distances.

All relevant gap moments, including eighth moments, are uniformly finite
at each fixed c. Couple the finite and infinite sequences on their shared
interior bits. Away from the ends, a local jump agrees once common
retained anchors are found inside the shared interior: the left anchor
must lie beyond the first ten boundary-affected physical sites, and the
right anchor must lie before N+1. The failure probability decays
geometrically in the distance from that fixed left strip and the right
end. A local
jump is a bounded sum of products of two gaps; its squared jump has
degree at most four. The eighth moments and Cauchy-Schwarz bound the
expected squared-jump discrepancy by a quantity tending to zero with
that distance. The finitely many exceptional reservoir and end events
have bounded energy at fixed c. Cesaro averaging proves

\[
\limsup_N\frac{\mathcal E_A(F_N^{(4)})}{N}\le81000000c^3,
\qquad
\limsup_N\frac{\mathcal E_B(F_N^{(4)})}{N}\le130000000/c.
\tag{22}
\]

For covariance, the event of no level-four mark on r consecutive sites
depends on at most r+10 iid bits. Its probability v_r satisfies
`|v_r'(c)|<=(r+10)v_r(c)/min(c,q)`. On a compact neighborhood of any
fixed c, the block tail gives common geometric domination for v_r and
its derivative. Their sums can be differentiated termwise. At most ten
intervals of each length see the exceptional left marker convention;
their total contributions and derivatives are O_c(1). The ordinary
length truncation is controlled by the same summable tails. Dividing
the finite mean and its derivative by N proves (10)-(11).

This passage makes no uniform density-volume assertion. It does not
establish a finite Nc threshold for the new fourth-power regime.

## 8. Variational conclusion and the matching comparison

The finite witness is constant for N<=4. Apply the variational quotient
only for sufficiently large N, where (11)-(12) force a nonconstant
witness. Finite East irreducibility for 0<c<1 then gives strictly positive
energy, even at epsilon=0. With Var(K)=Ncq,

\[
\tau_N\ge
\frac{\operatorname{Cov}(K,F_N^{(4)})^2}
{Ncq\,\mathcal E_{A+\epsilon B}(F_N^{(4)})}.
\]

Using (12) and (22),

\[
\liminf_N\tau_N\ge
\frac1{9qc^3(81000000c^3+130000000\epsilon/c)}
\ge\frac1{729000000c^6+1170000000\epsilon c^2}.
\]

Since tau_N<=1/gamma_N, this also proves (2). For epsilon>=c^4,
the last denominator is at most `1899000000 epsilon c^2`, below the
rounded `2000000000 epsilon c^2`. The actual count trial supplies
`liminf tau_N>=1/c` and `limsup gamma_N<=c`. The prior all-size block
theorem gives, for every positive epsilon and every N,

\[
\gamma_N\ge\min\{c/288,\epsilon c^2/9216\}.
\]

Combining these inequalities yields (3)-(4). The prior block theorem is
used only within its established density range 0<c<=1/2.

## 9. What the exact checker establishes

`verify_cutoff_four_bulk.py` verifies all 524288 local birth windows,
including 5767168 independent Boolean truth-table comparisons. It
reproduces (14), the Bernstein bound and the maximum edit count. The
renewal PGF calculation is checked symbolically. A separate deterministic
finite-word automaton starts from the 1024 possible ten-bit histories,
minimizes to fourteen states, and computes the interval survival sum
directly from the local marker rule. Its exact rational mean equals (10).

The verifier also checks every geometric moment inequality and numerical
constant using rational arithmetic. Finite swap geometry at sizes two
through fourteen covers 81760 exchanges in Case A and 16545 in Case B,
including the exact first-move identity and the permanent destination
marker. Those finite examples support the arbitrary-size geometric proof;
they do not replace it. The local birth enumeration, in contrast, is a
complete finite certificate because every relevant input window is covered.

One tempting shortcut fails. The seven minimal four-excitation pivotal
patterns do not cover every pivotal window by inclusion. There are 5888
uncovered pivotal windows; an example has excitations at offsets
`[-6,-3,-2,-1,+1]`. The full probability polynomial is therefore used,
rather than an invalid seven-pattern union bound.

## 10. Reusable consequence and remaining obligation at higher cutoffs

For every fixed cutoff s, the exact renewal transform proves
`r_s(c)=c+O_s(c^2)` and

\[
f_s(c)=c^{-1}-1+R_s c+O_s(c^2),\qquad
cf_s'(c)(1-c)=-c^{-1}+1+O_s(c).
\]

For the first assertion, extract the coefficient of z^s at each earlier
pruning stage. It initially equals c+O(c^2); every correction at a stage
strictly below s contains a product of two O(c) coefficients. This gives
the claim inductively. Formula (9) then gives the displayed expansions.

The covariance retains order 1/c at sufficiently small density, and
Section 6 proves exchange energy order 1/c. The independent outside
anchors in Section 5 convert any proved local pivotal probability bound
`P(enabled source and a level-s change)<=D_s c^m` into a birth-energy
bound `e_A^(s)<=C_s c^(m-1)`. The left anchor has density-uniform moments
because its success event is an all-zero block; the right anchor costs
one excitation and contributes the factor c^-2 to the squared jump.

Thus a finite Boolean pivotal estimate can now supply the remaining
input for an additional fixed-cutoff bulk theorem. This note completes
that input at cutoff four. It does not prove a general formula for the
minimal pivotal excitation number at arbitrary cutoff, extend the
matching regime below c^4, or establish uniformity as the cutoff grows.
