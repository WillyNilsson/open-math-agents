# Smooth radial pair potentials with FCC crystallization

Date: 2026-12-11. Research and mathematical writing: ChatGPT. Project direction: Willy Nilsson.

This is the baseline written proof for the candidate PC-6135 construction. The new [OPEN_CLASS_THEOREM.md](OPEN_CLASS_THEOREM.md) builds on this defect and rigidity argument and removes the individual-shell tuning restriction for a nonempty relative open class of smooth finite-range potentials, after allowing lattice dilation. This baseline retains the engineered infinite-tail construction and its original assumptions. Neither document reports independent expert certification, full formal verification, or acceptance by Physics Commons.

## Theorem and external input

Let

\[
\Lambda=2^{-1/2}\{z\in\mathbb Z^3:z_1+z_2+z_3\in2\mathbb Z\}.
\]

For every rational \(w\) with \(0<w\le1/100\), the class of smooth radial pair potentials constructed below is nonempty. Every member has a repulsive core, global minimum \(-1\) at nearest-neighbor distance one, and a strictly negative tail tending to zero. For its unordered-pair energy

\[
E_V(X)=\sum_{\{x,y\}\subset X}V(|x-y|),\quad
e_N=\inf_{|X|=N}E_V(X),\quad
e_*=\frac12\sum_{p\in\Lambda\setminus\{0\}}V(|p|),
\]

the following hold.

1. The energy is stable, and \(e_N\) is attained for every positive integer \(N\).
2. \(0\le e_N-Ne_*\le C N^{2/3}\), with \(C\) depending on the potential.
3. Every sequence of finite minimizers has particle-centered translates with a subsequence converging locally to a rotated FCC lattice.
4. For every fixed radius \(R>0\) and tolerance \(\eta>0\), all but \(O_{R,\eta}(N^{2/3})\) particle centers have local environments within tolerance \(\eta\) of some rotated FCC environment, in the precise continuous local metric defined below.
5. The bulk energy per particle of ideal HCP at nearest-neighbor distance one is strictly greater than \(e_*+1/25\). This compares the specified ideal HCP geometry with the specified FCC geometry; it does not address all possible relaxed HCP strains.
6. For arbitrary configurations of distinct points satisfying \(E_V(X_N)-e_N=o(N)\), without a separation assumption, the fraction of bad local environments tends to zero at every fixed radius and tolerance, and a particle-centered subsequence has an unscaled local FCC limit. More generally, the number of bad anchors in any finite configuration is at most a constant times \(E_V(X)-|X|e_*\).

Only the effective prescription uses rationality of \(w\). The existence and geometric statements extend to arbitrary real \(0<w\le1/100\) by selecting the positive compactness gaps non-effectively.

The limiting FCC counting measure is nonzero and locally finite. Its full translation-period group is exactly \(Q\Lambda\): every lattice translation is a period, and every period must take the atom at zero to another lattice atom. This group is a rank-three lattice.

The external geometric input is the published spherical-code bound

\[
A(3,\arccos(209/400))\le12.99<13.
\tag{SC}
\]

Here \(A(3,\theta)\) is the largest cardinality of a unit-sphere code in \(\mathbb R^3\) with pairwise angles at least \(\theta\). Bachoc and Vallentin state this bound on page 16 of their paper; page 15 describes rational checking of their computational constraints. We use their published result as an external theorem and have not reproduced its SDP certificate. Source: Christine Bachoc and Frank Vallentin, *New upper bounds for kissing numbers from semidefinite programming*, J. Amer. Math. Soc. 21 (2008), 909–924, https://arxiv.org/pdf/math/0608426 and https://doi.org/10.1090/S0894-0347-07-00589-9.

## 1. Nonnegative defect and exact FCC rigidity

Set \(a=1-w\), \(b=1+w\), \(R_1=21/10\), \(R_0=9/4\), and \(\ell=12/5\). Define

\[
P_w(r)=(r-b)^2(R_1-r)^2\prod_{k=2}^5(r^2-k)^2,
\]

and the continuous, compactly supported auxiliary interaction

\[
g_w(r)=
\begin{cases}
0,&r<a,\\
-1+((r-1)/w)^2,&a\le r\le b,\\
P_w(r),&b<r\le R_1,\\
0,&r>R_1.
\end{cases}
\]

For an \(a\)-separated configuration \(X\), define

\[
d_x(X)=6+\frac12\sum_{y\in X\setminus\{x\}}g_w(|x-y|),
\qquad D(X)=\sum_{x\in X}d_x(X)
\]

when \(X\) is finite. We claim \(d_x\ge0\). Indeed, write two neighbors within distance \(b\) as \(ru\) and \(sv\), where \(u,v\) are unit vectors and \(r,s\in[a,b]\). Separation implies

\[
|u-v|^2\ge\frac{a^2-(b-a)^2}{b^2}
=\frac{1-3w}{1+w}.
\]

Consequently

\[
u\cdot v\le\frac{1+5w}{2(1+w)}
\le\frac{105}{202}<\frac{209}{400}.
\tag{1}
\]

The middle rational function is increasing because its derivative is \(2/(1+w)^2>0\); the endpoint margin is \(109/40400\). By (SC), there are at most twelve neighbors in \([a,b]\). Each contributes at least \(-1\), and all other contributions are nonnegative. This proves \(d_x\ge0\). Equality forces exactly twelve neighbors, each at distance one, and zero barrier contributions. In particular any other particle in \((b,R_1)\) must lie at a zero of \(P_w\). The FCC lattice has twelve neighbors at distance one and squared shell radii in the positive integers, so its defect vanishes identically.

Suppose the defect vanishes at \(x\) and at all twelve unit neighbors of \(x\). At each zero-defect center the twelve unit neighbors exhaust every possible neighbor in \([a,b]\); an additional particle at the endpoint \(b\) is therefore excluded by the same twelve-neighbor bound. For unit displacements \(v_i\) to these neighbors, their mutual distances are at most two and are constrained by their zero defects to be \(1,\sqrt2,\sqrt3,2\). The vectors \(r_i=\sqrt2v_i\) therefore have squared length two and integral mutual inner products. They span three dimensions, because their pairwise angles are at least sixty degrees and a circle supports at most six such distinct points.

Choose three independent roots. Their Gram matrix has diagonal two and off-diagonal entries \(p,q,r\in\{-1,0,1\}\). Its determinant is

\[
8-2(p^2+q^2+r^2)+2pqr\in\{4,6,8\}.
\]

For any root, the vector \(k\) of its inner products with the basis is an integer triple in \([-2,2]^3\) satisfying \(k^TG^{-1}k=2\). For determinant eight there are six such triples. For determinant six, after sign changes and permutation, the equation is

\[
4(k_1^2-k_1k_2+k_2^2)+3k_3^2=12,
\]

which has eight triples: two with \(k_3=\pm2\), six with \(k_3=0\), and none with \(k_3=\pm1\). Thus these two cases cannot contain twelve roots. For determinant four, the basis is isometric, up to sign and permutation, to either

\[
((1,-1,0),(0,1,-1),(-1,-1,0))
\quad\hbox{or}\quad
((1,1,0),(1,0,1),(0,1,1)).
\]

Both generate \(D_3\), since their vectors lie in \(D_3\) and their determinant has magnitude two. Every root belongs to the dual lattice
\(D_3^*=\mathbb Z^3\cup(\mathbb Z+1/2)^3\). Half-integer triples have squared length congruent to \(3/4\) modulo one, so roots of squared length two are integral. They are exactly the twelve permutations of \((\pm1,\pm1,0)\). This classifies the star as FCC. The accompanying independent script checks all 23 positive-definite Gram cases using rational Gaussian elimination.

Adjacent perfect stars select the same affine lattice. In scaled coordinates take centers zero and \(v=(1,1,0)\). The shared neighbors \((1,0,1)\) and \((0,1,1)\) give the second star displacement vectors

\[
(-1,-1,0),\quad(0,-1,1),\quad(-1,0,1).
\]

They generate \(D_3\). Since the second star also generates a lattice of covolume two, that lattice equals \(D_3\). Signed permutations handle every neighbor direction.

It follows that, for \(S=4(R+1)+4\), vanishing defects at all particles in \(B(x,S)\) force

\[
X\cap\overline B(x,R)=(x+Q\Lambda)\cap\overline B(x,R)
\tag{2}
\]

for some orthogonal \(Q\). Here is a radius check. The unit-step basis
\((1,1,0)/\sqrt2,(1,0,1)/\sqrt2,(0,1,1)/\sqrt2\) represents every lattice point \(p\) with coefficient sum \(\|k\|_1\le(3\sqrt6/2)|p|<4|p|\). A path to every \(|p|\le R+1\) stays in radius \(4(R+1)\), where each path vertex and its unit neighbors have zero defect. Star propagation generates all those points. Finally the FCC covering radius is at most \(1/\sqrt2<a\): round to \(\mathbb Z^3\), and, if the rounded parity is odd, change the coordinate with largest residual magnitude \(t\le1/2\). The squared residual becomes at most \(3t^2+1-2t\le1\). After scaling, an extra point in \(B(x,R)\) would be too near an already generated lattice point in \(B(x,R+1)\). This proves (2). A nonempty globally zero-defect configuration is therefore exactly an affine FCC lattice.

## 2. Smooth potential and tail construction

Choose any smooth \(V_0:(0,\infty)\to\mathbb R\) with

\[
V_0\ge800\ (r\le a),\quad V_0\ge g_w\ (r\ge a),\quad
V_0(1)=-1,\quad V_0(\sqrt n)=0\ (n\ge2),\quad
V_0(r)=0\ (r\ge R_0).
\tag{3}
\]

Such functions exist. Define \(F(t)=e^{-1/t}\) for \(t>0\), zero otherwise, and \(s(t)=F(t)/(F(t)+F(1-t))\). Let

\[
c(r)=1-s\!\left(\frac{r-a}{w/2}\right),
\quad
\chi(r)=s\!\left(\frac{r-(1+3w/4)}{w/4}\right)
\left[1-s\!\left(\frac{r-R_1}{(R_0-R_1)/2}\right)\right].
\]

With \(\eta(t)=e^{-t^2/(1-t^2)}\) for \(|t|<1\) and zero otherwise, take

\[
V_0(r)=800r^{-12}c(r)-\eta((r-1)/w)+\chi(r)P_w(r).
\]

The inequality \(\eta(t)\le1-t^2\) follows from
\(-\log(1-u)\le u/(1-u)\). It gives domination over the attractive interval. The cutoffs give domination and zeros elsewhere. In particular the upper cutoff finishes at \((R_1+R_0)/2=87/40<\sqrt5\); no unwanted shell value is introduced.

For each \(j\ge1\), let \(n=j+5\) and choose rational
\(\sqrt n<u_j^-<u_j^+<\sqrt{n+1}\). Put

\[
h_j(r)=s\!\left(\frac{r-R_0}{\ell-R_0}\right)
s\!\left(\frac{u_j^+-r}{u_j^+-u_j^-}\right),
\]

\[
M_j=\#\{p\in\Lambda:\ell\le|p|\le u_j^-\},
\quad S_j=4(u_j^++1)+4,
\quad B(t)=\left\lceil(1+2t/a)^3\right\rceil.
\]

The two transition intervals contain no FCC shell: the lower interval lies strictly between \(\sqrt5\) and \(\sqrt6\), and the upper interval lies between consecutive square roots. The packing estimate \(\#(X\cap\overline B(x,t))\le B(t)\) follows by comparing volumes of disjoint balls of radius \(a/2\).

Define the finite local defect sum

\[
Q_j(x)=\sum_{p\in X}(1-|p-x|/S_j)_+d_p(X).
\]

Call an anchor bad if there is a particle in either closed transition interval, or the number of particles in \([\ell,u_j^-]\) differs from \(M_j\). There is \(\delta_j>0\), which may be chosen rational and at most one, such that every bad anchor obeys \(Q_j(x)\ge\delta_j\).

To prove the gap, translate the anchor to zero and retain points in the closed ball of radius \(S_j+R_1\). This does not change \(Q_j\) or badness. For each of the finitely many possible cardinalities, labeled separated configurations in that ball form a compact set. The function \(Q_j\) is continuous; \(g_w\) vanishes continuously at its support endpoints. The bad subset is closed, because absence of points in the closed transition intervals and the correct plateau count are open conditions. If \(Q_j=0\), every defect at radius below \(S_j\) vanishes. Equation (2) forces FCC through radius \(u_j^+\), contradicting badness. A positive minimum on the compact bad subset follows.

For rational \(w\), a finite exact real-algebraic decision procedure can specify a rational \(\delta_j\): enumerate \(2^{-m}\) and decide whether a bad configuration with \(Q_j<2^{-m}\) exists. All distances can be represented by nonnegative variables with squared-distance constraints, and all expressions in \(Q_j\) are piecewise polynomial with rational coefficients. The positive gap guarantees termination. This is a specification, not a claim that the large quantifier-elimination computations have been executed.

Choose positive coefficients with

\[
\epsilon_j\le2^{-j}\min\left\{
(1+u_j^+)^{-6},\,
\frac{\delta_j}{B(u_j^+)B(S_j)},\,
\frac1{1+\max_{0\le k\le j}\|h_j^{(k)}\|_\infty}
\right\},
\tag{4}
\]

and define \(V=V_0-\sum_j\epsilon_jh_j\). Every cap is positive. For each fixed derivative order, all sufficiently late terms are bounded by \(2^{-j}\), so the series defines a smooth function. The tail is strictly negative at every \(r>R_0\), nondecreasing beyond \(\ell\), and bounded in magnitude by \((1+r)^{-6}\). Its support intervals extend to infinity, ensuring strict negativity. Its magnitude is less than one, and it does not overlap the attractive well, so \(-1\) remains the unique global minimum at one.

## 3. Energy inequality

Write \(H_j(x)=\sum_{y\ne x}h_j(|x-y|)\). At a good anchor \(H_j=M_j\). At a bad anchor \(H_j\le B(u_j^+)\) and \(Q_j\ge\delta_j\). Hence

\[
H_j(x)\le M_j+\frac{B(u_j^+)}{\delta_j}Q_j(x).
\]

Nonnegativity of defects and the packing bound give

\[
\sum_{x\in X}Q_j(x)\le B(S_j)D(X).
\]

After multiplication by (4) and summation,

\[
\sum_j\epsilon_j\sum_xH_j(x)
\le |X|\sum_j\epsilon_jM_j+D(X).
\]

The lattice energy is \(e_*=-6-\tfrac12\sum_j\epsilon_jM_j\). All series converge absolutely by the packing bound and inverse-sixth decay. Domination (3) and the unordered-pair factor \(1/2\) yield, for every finite separated configuration,

\[
E_V(X)\ge |X|e_*+\frac12D(X).
\tag{5}
\]

## 4. Unrestricted finite minimizers and the surface-order bound

Separation is a consequence of the smooth repulsive core. Partition space into half-open cubes of side \(1/2\). Their diameters \(\sqrt3/2\) are less than \(a\ge99/100\). For occupancy at most \(M\) per cube, the total negative interaction incident to any particle is bounded by \(KM\), where

\[
K\le343+64\left(\frac{24}{3\cdot3^3}+\frac2{5\cdot3^5}\right)
=\frac{439913}{1215}<363.
\tag{6}
\]

Indeed, 343 nearby cubes each contribute at most \(M\). A cube offset with sup norm \(k\ge4\) is at distance at least \((k-1)/2\ge3/2>b\), so its contribution is at most \(64M/k^6\); there are \(24k^2+2\) such cubes. Integral bounds for the decreasing powers give (6).

First, stability follows directly by deletion, without presupposing a finite infimum. If a configuration has a pair at distance at most \(a\), then some particle has signed incident energy at least 74. For a maximally occupied cell with \(M\ge2\),

\[
L_x\ge800(M-1)-KM>437M-800\ge74.
\]

If \(M=1\), an endpoint of an offending pair has \(L_x\ge800-K>437\). Delete such a particle whenever an offending pair remains. The bound (6) applies to each current configuration, so every deletion lowers the energy by at least 74. The procedure stops with a nonempty separated subset \(Y\). Writing \(m=|X\setminus Y|\), telescoping and (5) give

\[
E_V(X)-|X|e_*\ge\frac12D(Y)+(74-e_*)m\ge0.
\tag{6a}
\]

In particular \(e_N\) is finite. For a configuration with \(E_V(X)\le e_N+1\), the signed incident energy \(L_x\) is at most one: moving \(x\) to infinity gives the comparison \(e_N\le E_V(X)-L_x\). In a maximally occupied cell,

\[
1\ge L_x\ge800(M-1)-KM.
\]

This is impossible for \(M\ge2\), since \(800-2K>1\). Thus every cell has at most one particle. Any pair at distance at most \(a\) would then give \(L_x\ge800-K>1\), also impossible. All such near-minimizers are separated.

Finite attainment follows by induction. With smaller minimizers already attained, placing any two of them sufficiently far apart makes every cross interaction strictly negative. Thus \(e_N<e_k+e_{N-k}\) for every nontrivial split. A minimizing sequence can be subsequenced so each pair distance either converges finitely or diverges. Its bounded-distance classes cannot split into two or more groups: cross energies would vanish and give an energy at least a split infimum, contradicting strict subadditivity. Up to translation the sequence is bounded. Separation and continuity give a limiting minimizer.

For the upper bound, take an \(m^3\)-point parallelepiped in the FCC unit-step basis. A lattice displacement with basis coordinates \(k\) loses at most \(m^2\|k\|_1\) outgoing interactions at the boundary. Since \(\|k\|_1\le(3\sqrt6/2)|p|\) and

\[
\sum_{p\in\Lambda\setminus\{0\}}(1+|p|)|V(|p|)|<\infty,
\]

the patch energy is \(m^3e_*+O(m^2)\). All nonzero FCC shell interactions are nonpositive. For arbitrary \(N\), add \(N-m^3=O(m^2)\) other lattice sites with \(m=\lfloor N^{1/3}\rfloor\); this cannot increase energy. Equation (5) now proves

\[
0\le e_N-Ne_*=O(N^{2/3}),\qquad D(X_N)=O(N^{2/3})
\tag{7}
\]

for every exact minimizer.

## 5. Local FCC order at almost every particle

Here is a continuous local metric that avoids changes caused by particles crossing a hard observation boundary. Set

\[
\theta_R(r)=\max\{0,\min\{1,R+1-r\}\},\qquad
\nu_R^X=\sum_{p\in X}\theta_R(|p|)\delta_p.
\]

Let \(d_{\rm BL}\) be the bounded-Lipschitz metric on finite measures, defined by taking the supremum of integrals against functions with sup norm at most one and Lipschitz constant at most one. Define

\[
\Delta_R(X)=\inf_{Q\in O(3)}d_{\rm BL}(\nu_R^X,\nu_R^{Q\Lambda}).
\]

An anchor \(x\) is \((R,\eta)\)-bad when \(\Delta_R(X-x)\ge\eta\). Choose \(S=4(R+2)+4\) and
\(Q_R(x)=\sum_p(1-|p-x|/S)_+d_p(X)\).
The same compactness argument as in Section 2 yields a positive \(\delta(R,\eta)\) for all these bad anchors. Specifically, truncate at radius \(S+R_1\), use the finite union of compact separated-configuration spaces, and note that \(\Delta_R\) is continuous. Continuity follows from continuity of the weighted finite atomic measures and minimization over compact \(O(3)\). If \(Q_R=0\), rigidity (2) with observation radius \(R+1\) gives \(\Delta_R=0\). The closed bad set therefore has positive defect gap.

Consequently

\[
\#\{x\in X_N:\Delta_R(X_N-x)\ge\eta\}
\le\frac{B(S)}{\delta(R,\eta)}D(X_N)
=O_{R,\eta}(N^{2/3}).
\tag{8}
\]

This means the fraction of non-FCC local environments tends to zero at each fixed resolution; it does not establish a single orientation for the entire finite crystal.

For the asserted existence of a single translated local FCC limit, choose radius \(R_N=N^{1/12}\). Averaging unweighted local defects over all centers gives an upper bound
\(B(R_N)D(X_N)/N=O(N^{-1/12})\). Choose a center attaining at most this average. Uniform separation and bounded counts on each compact set give local subsequential convergence of the counting measures, with an atom at zero. Every fixed limiting particle has zero defect, by nonnegativity, the vanishing local defect sum, and continuity of \(g_w\). The global rigidity conclusion from (2) forces the limit to be \(Q\Lambda\).

## 6. An exact positive HCP gap

Use the ideal HCP set

\[
\Gamma=\{(i+j/2+s/2,\;\sqrt3(j/2+s/6),\;\sqrt{2/3}(2k+s)):
i,j,k\in\mathbb Z,\ s\in\{0,1\}\}.
\]

The two particle types are equivalent by an isometry, so their radial shell counts agree. Direct exact enumeration inside radius \(R_1=21/10\) gives

| Squared radius | 1 | 2 | 8/3 | 3 | 11/3 | 4 |
|---|---:|---:|---:|---:|---:|---:|
| Multiplicity | 12 | 6 | 2 | 18 | 12 | 6 |

This enumeration is exhaustive: the rational squared-norm expression is

\[
\frac{(2i+j+s)^2}{4}+\frac{(3j+s)^2}{12}+\frac23(2k+s)^2.
\]

A value at most \(441/100\) implies \(|2k+s|\le2\), \(|3j+s|\le7\), and \(|2i+j+s|\le4\), which confine all indices to the explicitly searched range \([-4,4]\). Thus

\[
d_{\rm HCP}=P_w(\sqrt{8/3})+6P_w(\sqrt{11/3}).
\tag{9}
\]

Both terms decrease as \(w\) increases on the stated width interval. At \(w=1/100\), rational square-root isolation yields the exact lower bound

\[
d_{\rm HCP}\ge
\frac{696471606758309662694423305025159123}
{8542968750000000000000000000000000000}
>\frac2{25}.
\tag{10}
\]

The script proves the square-root intervals by integer squaring, then bounds each positive factor in \(P_w\). The decimal bracket is approximately \([0.08152571162785884,0.08152571246539675]\), provided only for readability. For the original width \(1/1000\), the defect is approximately \(0.08352412257\).

Apply (5) to growing HCP parallelepiped patches. Finite interaction range for the defect and summable first moment for the potential imply convergence of the defect and energy per particle to their HCP bulk values. Equations (9)–(10) give

\[
e_{\rm HCP}-e_*\ge\frac12d_{\rm HCP}>\frac1{25}.
\]

This independently checks a concrete competitor and explains how the pair-distance penalties remove the FCC/HCP nearest-neighbor degeneracy. The unrestricted minimizing-configuration theorem depends on the earlier defect and rigidity proof, not on this single competitor comparison.

## Scope of verification

Run `python3 verify_extensions.py`. It checks the width endpoint and exact threshold margin; the cell-packing bound; all finite Gram cases by rational matrix inversion; adjacent-star determinants; the HCP shell table; and the rational HCP gap. It does not certify the cited spherical-code result or the infinite-dimensional analytic proof. No novelty or full physical-relevance conclusion follows from these checks alone.


## 7. Arbitrary configurations and subextensive excess energy

No separation assumption is needed on the input configuration in this section. Apply the deletion construction in Section 4, and write

\[
G(X)=E_V(X)-|X|e_*,\quad Z=X\setminus Y,\quad m=|Z|.
\]

The exact budget (6a) implies

\[
D(Y)\le2G(X),\qquad m\le\frac{G(X)}{74-e_*}.
\tag{11}
\]

For fixed \(R,\eta>0\), use precisely the weighted local metric \(\Delta_R\) from Section 5, which is also defined for unseparated finite configurations. A retained center has the same weighted local measure in \(X\) and \(Y\) unless a deleted point lies within distance \(R+1\). For each deleted point, the number of nearby retained centers is at most \(B(R+1)\), because \(Y\) is separated. This bound applies even though deleted points can be arbitrarily close to one another. With \(S=4(R+2)+4\), equations (8) and (11) give

\[
\begin{split}
\#\operatorname{Bad}_{R,\eta}(X)
&\le\frac{B(S)}{\delta(R,\eta)}D(Y)+[1+B(R+1)]m\\
&\le\left[\frac{2B(S)}{\delta(R,\eta)}+
\frac{1+B(R+1)}{74-e_*}\right]G(X).
\end{split}
\tag{12}
\]

The term \(m\) counts deleted centers themselves. Thus every sequence of arbitrary configurations with \(|X_N|=N\) and \(E_V(X_N)-e_N=o(N)\) has only \(o(N)\) bad anchors at each fixed radius and tolerance, since (7) gives \(G(X_N)=o(N)\).

There is also a particle-centered FCC subsequential limit. For the separated remainders put \(D_N=D(Y_N)\), \(m_N=|Z_N|\), and \(n_N=|Y_N|\). Equation (11) implies \(D_N=o(N)\), \(m_N=o(N)\), and \(n_N\sim N\). Set

\[
q_N=\frac{\max\{D_N+m_N,1\}}{n_N},\qquad R_N=q_N^{-1/6}.
\]

For a retained center \(y\), let

\[
F_N(y)=\sum_{\substack{p\in Y_N\\|p-y|\le R_N}}d_p(Y_N)
+\#\{z\in Z_N:|z-y|\le R_N\}.
\]

Each defect and each deleted point is counted by at most \(B(R_N)\) retained centers. Therefore

\[
\frac1{n_N}\sum_{y\in Y_N}F_N(y)
\le B(R_N)\frac{D_N+m_N}{n_N}
=O(q_N+q_N^{1/2})\longrightarrow0.
\tag{13}
\]

Choose a retained center \(x_N\) with score no larger than this average. For all sufficiently large \(N\), the score is less than one. Its deleted-point term is a nonnegative integer and must vanish. Hence \(X_N-x_N\) and \(Y_N-x_N\) agree throughout the growing ball of radius \(R_N\), and the local defect sum there tends to zero. Compactness of the separated remainders gives a nonempty local limit; continuity of \(g_w\) makes every limiting defect zero. Rigidity forces that limit to be \(Q\Lambda\). Agreement on growing balls gives the same local limit for the original, potentially unseparated configurations.

This is stability under subextensive energy errors of configurations. The same deletion-and-remainder argument applies to the relative open finite-range family proved in [OPEN_CLASS_THEOREM.md](OPEN_CLASS_THEOREM.md).

## 8. Baseline robustness and the fixed-spacing obstruction

### A rigorously allowed perturbation class

If W is smooth, nonnegative, supported below R0, and vanishes at every FCC shell (including r=1), then V+W has the same lattice energy and satisfies the same bulk lower bound. It preserves the repulsive lower bound, cannot increase the negative interaction estimate, and leaves the strictly negative tail unchanged. Every conclusion and the stronger density theorem therefore survives. Arbitrary positive rescaling and a change of length unit yield further families after rescaling the constants.

This is a substantial infinite-dimensional cone, but is not an open neighborhood in the unrestricted smooth-potential topology.

### Why arbitrary small perturbations need a new argument

The first radial derivative V' vanishes at every FCC shell radius. For the energy per particle of a uniformly dilated FCC lattice,

    e(lambda) = (1/2) sum_(p in Lambda\{0}) V(lambda |p|),

we have e'(1) = 0. Differentiation is legitimate: above ell, for derivative order k and sufficiently large j, only the upper transition in the j-th radial gap can contribute and epsilon_j ||h_j^(k)|| <= 2^(-j). Since those gaps have radii of order sqrt(j), the derivative tails decay faster than any power. The remaining finitely many terms cause no problem.

Choose a smooth bump W supported in a tiny interval about r=1, with W(1)=0 and W'(1)=1. Then for V_t = V+tW,

    e_t(1) = e(1),
    e_t'(1) = 6t.

For every nonzero sufficiently small t, a nearby dilation has lower bulk energy than the unit-spaced FCC lattice. The perturbation can be made arbitrarily small in any prescribed finite collection of smooth seminorms, leaves the far tail and the core unchanged, and preserves a repulsive core and an attractive well. Thus the original exact bulk comparison with the *same unit-spaced lattice* cannot hold on an unrestricted open neighborhood.

This observation does not rule out crystallization to a rescaled FCC lattice under generic small perturbations. The required additional elastic/coercive control is now supplied by [COERCIVITY.md](COERCIVITY.md), and the weighted-cell cancellation argument in [OPEN_CLASS_THEOREM.md](OPEN_CLASS_THEOREM.md) proves the relative open finite-range result. The fixed-unit-spacing obstruction above remains valid.


## 9. Fully explicit finite-range corollary

The same conclusions on stability, finite attainment, surface-order excess, local FCC limits and almost-everywhere local order hold for the explicitly displayed V0 alone. This removes every tail coefficient and quantifier-elimination constant from the potential. For V0 the separated bulk inequality strengthens to E(X)>=-6|X|+D(X). The separation proof above still applies. Finite attainment follows by induction: either a minimizing sequence has bounded diameter after translation, or it splits into smaller components. By induction the component minima are attained, and finite-range interactions let us place these minimizing components farther apart than R0 so every cross interaction is exactly zero. Hence the infimum is attained in either case. The patch and defect arguments are unchanged. Strict binding is not claimed for this corollary.

## 10. Relation to the problem and prior work

This baseline is a candidate theorem for an engineered family with prescribed shell values and a flat-shell infinite tail. The companion open-class theorem removes the shell prescriptions for the short-range interaction and allows the lattice scale to adjust. Its openness is relative to a fixed finite-range smooth function space. The word physically relevant in the broader Physics Commons problem still needs substantive external assessment; motivation from inverse-designed isotropic interactions does not establish an experimental implementation.

The PC-6135 registry identifies a narrower Lean checker for planar 12–6 Lennard–Jones crystallization. This construction does not solve that scoped milestone. The finite Lean modules accompany the written proof; their precise limits are in LEAN_SCOPE.md.

Prior radial pair-only FCC results must be acknowledged. Suto's 2006 work gives a unique FCC ground-state configuration at a specified upper density for a Fourier-based interaction with short-range positive additions. Therefore no claim of the first pair-potential FCC theorem is made. The potential distinction pursued here is the limit of arbitrary exact free-space finite-N minimizers with no imposed density, together with a smooth core and an eventually negative attractive tail. Whether this construction constitutes a new sufficient-condition class requires expert comparison.

Sources actually consulted in this audit:

- Bachoc and Vallentin, New upper bounds for kissing numbers from semidefinite programming, JAMS 21 (2008), 909–924. https://arxiv.org/pdf/math/0608426
- Blanc and Lewin, The crystallization conjecture: a review (2015). https://arxiv.org/abs/1504.01153 and https://arxiv.org/html/1504.01153v2
- Sütő, From bcc to fcc: interplay between oscillating long-range and repulsive short-range forces (2006). https://arxiv.org/abs/math-ph/0608041 and https://arxiv.org/pdf/math-ph/0608041
- Kreutz and Ziereis, Emergence of rigid polycrystals from atomistic systems with general interactions (2026). https://arxiv.org/abs/2604.19239 and https://arxiv.org/html/2604.19239v1
- Physics Commons current registry, blob 235dd4bc72494b24b84271e7c87b444fcc0a6a2b. https://github.com/OpenRSI-Foundation/openrsi-physics/blob/main/data/commons_founding.json
- Physics Commons submission instructions. https://github.com/OpenRSI-Foundation/openrsi-physics/blob/main/join.txt
