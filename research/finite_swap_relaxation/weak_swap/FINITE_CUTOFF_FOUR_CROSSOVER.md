# A uniform finite-size fourth-power swap crossover

12 December 2026. Project direction: Willy Nilsson. Mathematical derivation,
proof and verification: ChatGPT. This is a computer-assisted written
theorem for the specified East-plus-excitation-exchange process, with
exact supporting checks. It is not a complete Lean formalization or a
mathematical-priority claim.

The fourth-level marker and its local Boolean pivotal certificate are
from the preceding [bulk proof](CUTOFF_FOUR_BULK_CROSSOVER.md). The pruning
algorithm itself is credited there to Chleboun, Faggionato and Martinelli,
[arXiv:1212.2399v2](https://arxiv.org/abs/1212.2399v2), Section 5.2.2,
equations (5.12)-(5.13) and Remark 5.6. This continuation gives an explicit
density-uniform finite-size theorem by buffering the counted interval
window and proving a positive-coefficient finite covariance estimate.

## 1. Statement

Consider N physical bits with fixed excited left boundary eta_0=1,
facilitated birth rates c eta_(i-1), death rates (1-c) eta_(i-1), and
nearest-neighbor excitation exchanges of rate epsilon. Exchanges do not
include the fixed boundary and leave all baseline flip clocks unchanged.
Let gamma_N be the spectral gap and tau_N the equilibrium count covariance
integrated over nonnegative time and divided by Var(K)=Nc(1-c).

For every positive integer N and parameters

\[
0<c\le\frac14,\qquad Nc\ge20,\qquad\epsilon\ge0,
\]

the actual finite model satisfies

\[
\boxed{\tau_N\ge
\frac1{1296000000c^6+2080000000\epsilon c^2},\qquad
\gamma_N\le1296000000c^6+2080000000\epsilon c^2.}
\tag{1}
\]

Consequently, when epsilon>=c^4, with C=4000000000,

\[
\boxed{\frac1{9216}\min(c,\epsilon c^2)
\le\gamma_N\le C\min(c,\epsilon c^2),}
\tag{2}
\]

\[
\boxed{\frac1C\max\{c^{-1},(\epsilon c^2)^{-1}\}
\le\tau_N\le9216\max\{c^{-1},(\epsilon c^2)^{-1}\}.}
\tag{3}
\]

These are uniform finite-size statements, valid along every joint
sequence satisfying the displayed conditions. No volume limit is taken
or assumed. The constants are deliberately conservative and determine
matching powers rather than useful numerical prefactors. Earlier finite
theorems retain their stronger constants and smaller thresholds in their
original parameter ranges.

The proof establishes the explicit finite estimates

\[
-\operatorname{Cov}(K,F_N)\ge\frac{N}{4c},\qquad
\mathcal E_A(F_N)\le81000000Nc^3,\qquad
\mathcal E_B(F_N)\le\frac{130000000N}{c},
\tag{4}
\]

where A is the facilitated part and B the unit-rate exchange part.

## 2. Buffered observable and the unchanged physical boundary

Use the original hierarchy

\[
a_0(i)=\eta_i,\qquad
a_s(i)=a_{s-1}(i)[1-a_{s-1}(i-s)],\quad 1\le s\le4,
\]

with a_s(0)=1 and markers at negative positions zero. Level-four marks
are separated by at least five sites. Their dependency radius is
R_4=1+2+3+4=10. Define

\[
F_N=\sum_{12\le u\le v\le N}
\mathbf1\{a_4(u)=\cdots=a_4(v)=0\},
\tag{5}
\]

and set F_N=0 when N<12. The witness depends only on physical bits
eta_2,...,eta_N. Thus the actual reservoir flip at site 1 has exactly
zero witness increment. No transition or clock is deleted from the model.

If the level-four marks within 12,...,N are j_1<...<j_k, append the
counting endpoints j_0=11 and j_(k+1)=N+1. Then

\[
F_N=\sum_{a=0}^k g(j_{a+1}-j_a),\qquad g(t)=t(t-1)/2.
\tag{6}
\]

The endpoint 11 is fixed in this counting identity even when physical
site 11 changes. It adds no physical mark or transition.

For estimates, extend physical iid bits 1,...,N to an auxiliary two-sided
iid sequence xi. Its nonphysical xi_0 is an auxiliary random bit; the
physical eta_0 remains fixed at one. Every counted marker uses positions
at least 2, so the two marker definitions agree exactly in the counted
window. Every actual interior flip i>=2 also has the same facilitating
bit as its auxiliary counterpart. Consequently the actual finite marker
difference is the restriction of the auxiliary difference to 12,...,N.
This remains true for flips near either physical end.

## 3. Exact stationary no-marker series

Write q=1-c, p=cq, h=1-p+p^2, and d=1-2c. Let v_r be the stationary
probability of no level-four mark in r consecutive sites of the iid
two-sided sequence, with v_0=1. The preceding renewal calculation gives

\[
D(z)=(1-z+pz^2)(1-pz^2)(1-pz^3)(1-p(1-p)z^4),
\]

\[
1-G_4(z)=\frac{1-z}{D(z)},\qquad
\lambda:=\frac1{\mathbb E D_4}=p(1-p)^2h=D(1).
\tag{7}
\]

For a stationary renewal process, v_r=E[(D_4-r)_+]/E D_4. Therefore

\[
V(z):=\sum_{r\ge0}v_rz^r
=\frac{D(z)-\lambda z}{(1-z)D(z)}.
\tag{8}
\]

In particular all v_r depend on c through p. Put
a_r=-d v_r/dp, and let W(z)=D(z)^(-2)=sum w_n z^n, taking w_n=0 for
n<0. We will prove a_r>=0 for every r at all 0<c<=1/4.

Differentiation of (8) gives

\[
\sum_{r\ge0}a_rz^r=z\,T(z)W(z),
\qquad
T(z)=u_0+u_5z^5+u_6z^6+u_7z^7+u_8z^8+u_9z^9+u_{10}z^{10},
\tag{9}
\]

with the following exact coefficients:

\[
\begin{aligned}
u_0&=(1-p)(1-5p+7p^2-5p^3),\\
u_5&=-p^2(1-p)^2(3p^2-4p+2),\\
u_6&=p^2(1-p)(6p^3-10p^2+7p-1),\\
u_7&=-p^2(1-p)^4(1-2p),\\
u_8=u_9&=p^3(2-p)(1-p)^4,\\
u_{10}&=-p^4(1-p)^2(2p^2-4p+3).
\end{aligned}
\tag{10}
\]

The identity follows by expanding
`T=(lambda' D-lambda D_p)/(1-z)`; the numerator is divisible by 1-z.

Factor 1-z+pz^2=(1-qz)(1-cz). All coefficients of W are nonnegative,
and removing one factor (1-qz)^(-1) leaves a series with nonnegative
coefficients. Thus w_(n+k)>=q^k w_n for every n,k>=0.

The signs u_5,u_7,u_10<=0 and u_8=u_9>=0 follow directly from p<=3/16.
Furthermore,

\[
qu_9+u_{10}
=p^3(1-p)^2\{q(2-p)(1-p)^2-p(2p^2-4p+3)\}\ge0.
\tag{11}
\]

Indeed the braces are at least
`(3/4)(29/16)(13/16)^2-9/16=5487/16384>0`.
This lets the u_9 term absorb the following negative u_10 term, using
w_(n+1)>=q w_n. Drop the other nonnegative u_8 term. Bound each
remaining negatively weighted delayed coefficient by q^(-k)w_(r-1).
This gives

\[
a_r\ge q^{-7}\min(P_0(c),P_1(c))w_{r-1},
\tag{12}
\]

where

\[
P_0=q^7u_0+q^2u_5+u_7=q^2(1-p)R_0(c),
\]

\[
P_1=P_0+qu_6=q^2(1-p)^2R_1(c),
\tag{13}
\]

and

\[
\begin{aligned}
R_0(c)={}&1-10c+44c^2-124c^3+251c^4-387c^5\\
&+460c^6-415c^7+273c^8-124c^9+35c^{10}-5c^{11},\\
R_1(c)={}&1-9c+33c^2-74c^3+120c^4-150c^5\\
&+136c^6-83c^7+30c^8-5c^9.
\end{aligned}
\tag{14}
\]

The two cases in the minimum correspond to whether u_6 is nonnegative
and discarded, or negative and bounded as another delayed coefficient.
The argument also applies when a delayed index is negative because its
coefficient is then zero.

Both R_0 and R_1 are positive on 0<=c<=1/4. The following exact
Bernstein coefficients certify this. The list for R_j is the Bernstein
expansion of R_j(x/4), on x in [0,1], at the polynomial's degree:

```
R_0, degree 11:
1, 17/22, 131/220, 241/528, 9769/28160, 123121/473088,
90557/473088, 738241/5406720, 1001633/10813440,
10335/180224, 30265/1048576, 24071/4194304.

R_1, degree 9:
1, 3/4, 107/192, 1097/2688, 131/448, 1453/7168,
273/2048, 47053/589824, 11395/294912, 1859/262144.
```

Every coefficient is positive; Bernstein basis functions are nonnegative
and sum to one. Equations (12)-(14) therefore prove a_r>=0 for every r.
The companion checker verifies every polynomial identity and coefficient
exactly, rather than evaluating a finite grid of densities.

## 4. Summed derivatives and the finite covariance

The factors in D have roots of modulus greater than one at every allowed
fixed c. Their series and parameter derivatives are locally absolutely
convergent at z=1. Therefore the sums and derivatives below are justified.
Define

\[
A=\sum_{r\ge1}a_r=-\frac{d}{dp}\bigl(V(1)-1\bigr),\qquad
B=\sum_{r\ge1}r a_r=-\frac{d}{dp}V'(1).
\]

The exact mean density and first length moment are

\[
f=V(1)-1=\frac1p-2+\frac{5p}{1-p}+\frac{4p(1-p)}h,
\]

\[
V'(1)=55+\frac{16p-46}{h}+\frac{16}{h^2}
-\frac{34}{1-p}+\frac{19}{(1-p)^2}-\frac3p+\frac1{p^2}.
\tag{15}
\]

In particular

\[
A=\frac1{p^2}-\frac5{(1-p)^2}-\frac{4(1-2p)}{h^2},
\qquad pdA\ge\frac{176}{507c}.
\tag{16}
\]

The last inequality uses d/q>=2/3 and
`1-5p^2/(1-p)^2-4p^2(1-2p)/h^2>=1-9(3/13)^2=88/169`.

We also have B<=2A/p. Direct differentiation in (15) gives

\[
2A-pB=\frac{J(p)}{p(1-p)^3h^3},
\tag{17}
\]

\[
J(p)=47p^9-226p^8+592p^7-759p^6+452p^5
+58p^4-241p^3+148p^2-36p+3.
\]

The Bernstein coefficients of J(3x/16), degree nine, are

```
3, 9/4, 421/256, 133575/114688, 363381/458752,
267317/524288, 142269579/469762048, 5301141/33554432,
137896631/2147483648, 855350157/68719476736.
```

They are positive, proving (17) is nonnegative throughout the required
range 0<p<=3/16.

Put m=N-11. Every counted interval has exactly its stationary probability,
so

\[
\mathbb EF_N=\sum_{r=1}^m(m-r+1)v_r,
\qquad
\operatorname{Cov}(K,F_N)=p\,\frac{d}{dc}\mathbb EF_N.
\tag{18}
\]

The second identity uses the full physical count K and finite Bernoulli
differentiation. Since dp/dc=d and a_r>=0,

\[
\begin{aligned}
-\operatorname{Cov}(K,F_N)
&=pd\sum_{r=1}^m(m-r+1)a_r\\
&\ge pd[(m+1)A-B]\\
&\ge pdA[N-10-2/p].
\end{aligned}
\tag{19}
\]

The extension to the infinite series is a lower bound: the omitted weight
at r=m+1 is zero and every later weight is negative. Thus there is no
unspecified boundary error. If Nc>=20, then Np>=15 and 10p+2<=31/8.
Using (16),

\[
\frac{-\operatorname{Cov}(K,F_N)}{N/c}
\ge\frac{176}{507}\left[1-\frac{10p+2}{Np}\right]
\ge\frac{176}{507}\frac{89}{120}
=\frac{1958}{7605}>\frac14.
\tag{20}
\]

This proves the finite covariance bound in (4), including its sign.

## 5. Uniform finite facilitated energy

The preceding complete local Boolean certificate proves that, for an
auxiliary enabled birth at i, its probability of changing any fourth-level
marker is at most 7c^4q, and there are at most four changed marks. These
statements concern only the full 21-site input window i-10,...,i+10.
They therefore apply to the auxiliary iid extension for every physical
interior site, including those near the physical endpoints.

For that input window, scan disjoint all-zero four-bit blocks strictly
to the left and disjoint 00001 blocks strictly to the right. Let
H~Geom(q^4) and G~Geom(cq^4) be the positive numbers of blocks scanned.
The unchanged facilitating excitation at i-1 guarantees a common left
retained anchor after the successful all-zero block. The right success
word supplies a common right retained anchor. Every intermediate marker
edit has left and right gaps bounded by

\[
U=20+4H,\qquad V=10+5G,
\quad \mathbb EU^2<1200,\quad \mathbb EV^2<600/c^2.
\tag{21}
\]

The random bounds U,V depend only on disjoint outside bits and are
independent of the entire pivotal input window. Restricting the marker
sets to 12,...,N and replacing exterior anchors by the fixed endpoints
11,N+1 only shortens the distances from the remaining edits to these
common bounding anchors. The actual finite difference has at most the
same four edits. Thus its magnitude is bounded by 4UV on the auxiliary
pivotal event and is zero if that event fails.

Multiplying by the actual birth rate c gives, at each interior site,

\[
c\,\mathbb E[\mathbf1_{\rm enabled}(\Delta F_N)^2]
\le16\cdot1200\cdot(600/c^2)\cdot7c^5q
\le81000000c^3.
\tag{22}
\]

There is no loss of a rare-event power from conditioning, because the
bounding scan variables are independent of every local input pattern.
For i=2 the auxiliary input window extends left of the physical interval;
this causes no change to the actual counted markers, whose inputs start
at physical site 2. The actual facilitating bit eta_1 is shared. At the
right end the counting endpoint clips the corresponding distances.

The reservoir contribution is exactly zero by the buffer. Counting only
birth orientations is the correct reversible Dirichlet convention, and
summing over actual sites proves E_A(F_N)<=81000000Nc^3.

## 6. Uniform finite exchange energy

For the oriented exchange 10->01 at physical bond (i,i+1), the changed
auxiliary markers lie in i,...,i+11. A disjoint right 00001 scan beyond
that window gives a common right anchor at distance at most

\[
T=11+5G,\qquad \mathbb ET^2<600/c^2.
\tag{23}
\]

For the finite witness replace that anchor by N+1 if it lies beyond the
physical interval. This remains a common upper bound for all actual
edits, even when N+1 lies inside the possible edit window.

For i>=12, the two cases in the preceding bulk proof apply after clipping:

- If the source is not retained, the outside all-zero block scan gives
  a common retained anchor strictly before i. Every left gap is at most
  21+4H, whose second moment is below 1250. At most twelve edits give
  a conditional squared-jump contribution at most 108000000/c^2.
- If the source is retained, first move that mark to i+1. The destination
  is retained at every pruning level. Indeed its possible predecessor at
  level s lies at i+1-s, which was absent at level s-1 by minimum
  separation and is unchanged by causality. Both source and destination
  lie in the counted window. Its clipped backward gap L is at most a
  stationary backward retained gap, with E L^2<=12/c^2. The first-move
  identity and the permanent destination mark give
  `|Delta F_N|<=L+101T+1`. The conditional squared contribution is at
  most `[3*12+3*101^2*600+3/16]/c^2`.

The case indicator is kept until the respective pointwise estimate is
established. It is then discarded only within a nonnegative expectation.
Conditioning the next bit to be zero leaves the backward retained-gap law
unchanged. Adding the two cases and multiplying by P(10)=cq<=c bounds
every such physical bond by 130000000/c.

It remains to treat bonds i=1,...,11, where the source is outside the
counted window. Every actual marker edit then lies between 12 and
i+11<=22. The fixed counting endpoint 11 stays present, so each edit's
left gap is at most 11, and its right gap is at most T. There are at
most twelve edits. Hence

\[
|\Delta F_N|\le132T,\qquad
cq\,\mathbb E[(\Delta F_N)^2\mid10]
\le\frac{132^2\cdot600}{c}
=\frac{10454400}{c}<\frac{130000000}{c}.
\tag{24}
\]

This includes exchange of sites 1 and 2, which can affect the counted
marker at site 12 even though the witness is independent of eta_1.
There is no physical exchange of the fixed boundary. All actual bonds
are covered, proving E_B(F_N)<=130000000N/c. The single-orientation
convention already accounts for the symmetric form's factor one half.

## 7. Variational conclusion

For 0<c<1 the finite East chain is irreducible even at epsilon=0: fill
ones from left to right, then remove desired zeros from right to left.
Every required transition has positive rate. The negative covariance in
(20) makes F_N nonconstant and its Dirichlet energy positive. Therefore
the finite centered Poisson variational inequality gives

\[
\tau_N\ge
\frac{\operatorname{Cov}(K,F_N)^2}
{Ncq[\mathcal E_A(F_N)+\epsilon\mathcal E_B(F_N)]}
\ge\frac1{1296000000q c^6+2080000000q\epsilon c^2}
\ge\frac1{1296000000c^6+2080000000\epsilon c^2}.
\tag{25}
\]

Since tau_N<=1/gamma_N, equation (1) follows. If epsilon>=c^4, the
last denominator is at most 3376000000 epsilon c^2, below the rounded
constant C epsilon c^2 with C=4000000000.

The actual count trial gives

\[
\tau_N\ge\frac{N}{1+(N-1)c}\ge\frac{20}{21c}
\quad\text{when }Nc\ge20.
\]

The preceding all-size block theorem gives
`gamma_N>=min(c/288,epsilon*c^2/9216)` at every positive rate for
0<c<=1/2. Combining this with the two IAT lower bounds proves the
matching finite inequalities (2)-(3). No singular averaging limit is used.

## 8. Verification and remaining scope

The companion checker verifies the exact rational no-marker series,
its derivative numerator, all three positive Bernstein certificates,
the finite mean and covariance recurrence, actual buffered transition
geometry, and the constants. The local pivotal probability bound remains
supported by the preceding exhaustive 19-free-bit Boolean certificate.

Run `python verify_finite_cutoff_four.py` with SymPy installed. The saved
`finite_cutoff_four_results.json` records a successful exact run covering:

- 360446 actual finite configurations at N=1,...,14,16,18;
- 1638400 enabled births, including 180223 reservoir births with exactly
  zero witness increment;
- 1458177 oriented exchanges, including every crossing-buffer case;
- 64 exact rational finite mean, covariance and energy cases;
- 12 larger exact covariance cases at Nc=20,40,60, through N=1920;
- every physical birth and exchange at N=80,c=1/4, using exact paired-word
  moment propagation, with at most 2758 simultaneous states, and three
  resulting witness variational quotients.

The paired-word calculation is independently compared with direct finite
enumeration before use at N=80. It computes the actual Dirichlet energy
of this witness; its variational quotients are lower bounds on the true
count IAT, not exact Poisson solutions. The local marker automaton checks
all 2048 eleven-bit Boolean words and minimizes the 1024 ten-bit histories
to fourteen states. An exact degree-eleven vector annihilator together
with all eleven initial coefficients proves (8) from this independent
automaton for every interval length. Thus the series identity is not
inferred from checking finitely many scalar coefficients.

The arbitrary-size coefficient argument and conditional outside-anchor
construction are written mathematical arguments. Finite numerical tests
do not replace them. The result establishes a finite threshold for the
fourth-power regime, while matching bounds below epsilon=c^4 and
optimal constants remain outside its scope.
