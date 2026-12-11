# PC-6135 — a candidate pure-pair FCC crystallization theorem

**Date:** 2026-12-11. **Research:** ChatGPT; project direction: user. **Status:** proposed complete mathematical proof for the explicitly constructed family, not independently refereed or Lean-verified. No public submission has been made. The potential is deliberately engineered; whether this qualifies as *physically relevant* under the Commons statement requires review. This is not a theorem about Lennard–Jones potentials or generic perturbations of them.

## 1. Statement and scope

Let $E(X)=\sum_{\{x,y\}\subset X}V(|x-y|)$ for a finite set of distinct points in $\mathbb R^3$. Write $e_N=\inf_{|X|=N}E(X)$. Define the unit-nearest-neighbor FCC lattice

$$\Lambda=\frac1{\sqrt2}D_3,\qquad D_3=\{z\in\mathbb Z^3:z_1+z_2+z_3\text{ is even}\}.$$

**Theorem (candidate).** The family of smooth radial potentials specified in Section 3 is nonempty. Every member has a repulsive core, a global attractive well of depth 1 at distance 1, and a strictly negative tail beyond $9/4$, nondecreasing beyond $12/5$, with $|V(r)|\le(1+r)^{-6}$ there. For each member:

* $E(X)\ge -CN$ for some finite $C$ independent of $X$;
* $e_N$ is attained for every $N\ge1$;
* with $e_* =\tfrac12\sum_{p\in\Lambda\setminus\{0\}} V(|p|)$, one has $0\le e_N-Ne_* =O(N^{2/3})$;
* for every sequence of exact minimizers $X_N$ with $N\to\infty$, there exist $x_N\in X_N$, a subsequence, and $Q\in O(3)$ for which the counting measures of $X_N-x_N$ converge locally weakly to the counting measure of $Q\Lambda$. The full translation-period group of this limit is $Q\Lambda$, a rank-three lattice.

The theorem supplies the local positional limit asked for in PC-6135, for an inverse-designed family rather than a conventional atomic potential. It does not claim that the entire finite minimizer is one crystal, or that a generic smooth pair potential crystallizes. A simpler compactly supported subfamily is described in Section 8. The nonzero tail is included to avoid requiring finite-range truncation or disconnected minimizers.

## 2. A local geometric certificate

Set

$$w=1/1000,\quad a=1-w,\quad b=1+w,\quad R_1=21/10,\quad R_0=9/4,\quad \ell=12/5.$$

Define a continuous compactly supported auxiliary function on $[0,\infty)$ by

$$g(r)=\begin{cases}0&r<a,\\ -1+((r-1)/w)^2&a\le r\le b,\\ P(r)&b<r\le R_1,\\0&r>R_1,\end{cases}$$

where

$$P(r)=(r-b)^2(R_1-r)^2\prod_{k=2}^5(r^2-k)^2.$$

Only its values on $[a,\infty)$ will be used in the defect argument. For a finite or locally finite $a$-separated set $X$ (all distinct points have distance at least $a$), put

$$d_x(X)=6+\frac12\sum_{y\in X\setminus\{x\}}g(|x-y|).$$

The sum is local. For finite $X$, $D(X)=\sum_{x\in X}d_x(X)=6|X|+\sum_{\{x,y\}\subset X}g(|x-y|)$.

### Lemma 1: nonnegativity and equality

For $a$-separated $X$, each point has at most 12 other points at distance at most $b$. Indeed, if $y=x+ru$ and $z=x+sv$, where $u,v$ are unit vectors and $r,s\in[a,b]$, then

$$a^2\le |ru-sv|^2=(r-s)^2+rs|u-v|^2,$$

so

$$|u-v|^2\ge\frac{a^2-(b-a)^2}{b^2}=\frac{997997}{1002001}>0.996.$$

Thus their dot product is less than $0.502$. This excludes 13 directions by the strong thirteen-spheres (Tammes) theorem of Musin and Tarasov: the optimal 13-point minimum angle is about 57.1367 degrees, with optimal minimum separation strictly smaller than the above bound. One may also use the earlier rigorous upper bound of about 58.4999 degrees of Bachoc and Vallentin. This is an external theorem, not a result of the accompanying arithmetic script.

All terms outside $[a,b]$ are nonnegative, and each inside it is at least -1. Hence $d_x\ge0$. If $d_x=0$, there are exactly 12 neighbors within $b$, all exactly at distance 1. Every pair from $x$ to another point at distance in $(b,R_1)$ must lie on a zero of $P$. Conversely these conditions imply $d_x=0$. In particular every lattice point of $\Lambda$ has $d_x=0$, since its squared distances are integers and its 12 nearest neighbors are at 1.

### Lemma 2: perfect stars are FCC

Suppose $d_x=0$ and all 12 unit-distance neighbors of $x$ also have zero defect. The unit displacement vectors $v_1,\ldots,v_{12}$ are mutually separated by at least $a$. Because both endpoints have zero defect and their mutual distance is at most 2, the only possible mutual distances are $1,\sqrt2,\sqrt3,2$. (A distance at most $b$ must equal 1; otherwise the distance is an interior zero of $P$.) Thus the scaled roots $r_i=\sqrt2v_i$ satisfy

$$|r_i|^2=2,\qquad r_i\cdot r_j\in\{-2,-1,0,1,2\}.$$

The roots span three dimensions: a planar circle with angular gaps at least $60^\circ$ accommodates at most six vectors. Choose three independent roots. Their Gram matrix $G$ has diagonal entries 2 and off-diagonal entries in $\{-1,0,1\}$ (an inner product of magnitude 2 would mean dependence). Write the three off-diagonal entries as $p,q,r$. Its determinant is

$$\det G=8-2(p^2+q^2+r^2)+2pqr.$$

The positive possibilities are 8, 6, 4. For any root, the vector of its inner products $k$ with the chosen basis is an integer triple in $[-2,2]^3$, and

$$k^TG^{-1}k=2.$$

For determinant 8, the basis is orthogonal and the equation is $k_1^2+k_2^2+k_3^2=4$, yielding six possibilities. For determinant 6, after permutation and sign changes the equation is $4(k_1^2-k_1k_2+k_2^2)+3k_3^2=12$. If $k_3=\pm2$, the other coordinates vanish; if $k_3=0$, the binary form has six solutions; $k_3=\pm1$ is impossible. There are eight possibilities. Neither case can contain 12 distinct roots.

For determinant 4, either exactly two off-diagonal entries are nonzero or all three are nonzero with product positive. Up to permutation and sign flips the basis is isometric, respectively, to

$$((1,-1,0),(0,1,-1),(-1,-1,0)),$$

or

$$((1,1,0),(1,0,1),(0,1,1)).$$

Each triple has determinant of magnitude 2 and generates $D_3$: its integer span is contained in $D_3$ and both have index 2 in $\mathbb Z^3$. Thus every scaled root belongs to $D_3^*=\mathbb Z^3\cup(\mathbb Z+1/2)^3$, since it has integer dot products with a basis of $D_3$. A half-integer triple has squared length congruent to $3/4$ modulo 1 and cannot have squared length 2. The integer triples of squared length 2 are exactly the 12 permutations of $(\pm1,\pm1,0)$. Therefore the original star is precisely the set of 12 unit neighbors of a rotated or reflected FCC lattice.

This also proves the classification directly; `verify_geometry.py` independently enumerates all Gram matrices and the possible integer inner-product vectors using exact integer arithmetic.

### Lemma 3: adjacent perfect stars agree on their lattice

Use the scaled $D_3$ coordinates. Let one perfect star be centered at 0 and a neighboring perfect star at $v=(1,1,0)$. The first star contains $w_1=(1,0,1)$ and $w_2=(0,1,1)$. Their distances from $v$ and the distance from $v$ to 0 equal the nearest-neighbor distance. Therefore the second star contains the three displacement vectors

$$-v=(-1,-1,0),\quad w_1-v=(0,-1,1),\quad w_2-v=(-1,0,1).$$

The determinant of these vectors has magnitude 2. They generate $D_3$. Since the lattice generated by the second star also has covolume 2, its displacement lattice must equal $D_3$. As $v\in D_3$, the two affine lattices agree. Signed permutations reduce any nearest-neighbor vector of the first star to the case used here.

### Lemma 4: local rigidity

If $d_p=0$ for every $p\in X\cap B(x,S)$ with $x\in X$ and $S=4(R+1)+4$ (an open ball is sufficient), then for some $Q\in O(3)$,

$$X\cap\overline B(x,R)=(x+Q\Lambda)\cap\overline B(x,R).$$

Proof. The star of $x$ is perfect by Lemma 2. Work in its FCC coordinates. The basis $(1,1,0)/\sqrt2,(1,0,1)/\sqrt2,(0,1,1)/\sqrt2$ consists of unit steps. For a lattice point $p$ with $|p|\le R+1$, its integer coefficients in this basis satisfy $\|k\|_1\le (3\sqrt6/2)|p|<4(R+1)$: the coefficient formulas in scaled coordinates are the three half-sums with one minus sign. Follow a lattice path consisting of $\|k\|_1$ signed basis steps. Every path vertex stays within radius $4(R+1)$; all its unit neighbors are in the zero-defect region. By induction using Lemmas 2 and 3, all those path vertices and their stars exist in $X$ and have the same lattice. Thus every lattice point within radius $R+1$ belongs to $X$.

The covering radius of $\Lambda$ is at most $1/\sqrt2<a$. To see this in scaled coordinates, round a point to the nearest integer triple. If parity is odd, change the coordinate with largest absolute residual $t\le1/2$ by one in the direction of the residual (either direction when zero). The new squared residual is at most $3t^2+1-2t\le1$. An extra point of $X$ in radius $R$ would therefore be within distance $1/\sqrt2$ of an already present lattice point in radius $R+1$, violating separation. This proves the claim. In particular any nonempty globally zero-defect separated set equals a translated FCC lattice.

## 3. Construction of smooth potentials

Let $V_0$ be any smooth function on $(0,\infty)$ satisfying:

* $V_0(r)\ge800$ for $0<r\le a$;
* $V_0(r)\ge g(r)$ for $r\ge a$;
* $V_0(1)=-1$ and $V_0(\sqrt n)=0$ for all integers $n\ge2$;
* $V_0(r)=0$ for $r\ge R_0$.

An explicit construction uses smooth cutoffs $c,\chi$ between 0 and 1, with $c=1$ through $a$, $c=0$ on $[1-w/2,\infty)$, and $\chi$ supported in $(1+w/2,R_0)$ and equal to 1 on $[b,R_1]$. Define the standard smooth bump $\eta(t)=\exp[-t^2/(1-t^2)]$ for $|t|<1$ and 0 otherwise. Take

$$V_0(r)=800r^{-12}c(r)-\eta((r-1)/w)+\chi(r)P(r).$$

The cutoffs can be made with the standard step $s(t)=F(t)/(F(t)+F(1-t))$, where $F(t)=e^{-1/t}$ for $t>0$ and 0 otherwise, by affine rescalings and products. For example take $c(r)=1-s((r-a)/(1-w/2-a))$; choose the lower ramp of $\chi$ from $1+3w/4$ to $b$ and its upper ramp from $R_1$ to $(R_1+R_0)/2$. The inequality $\eta(t)\le1-t^2$ follows from $-\log(1-u)\le u/(1-u)$ for $u=t^2\in[0,1)$. All the requirements follow. In particular this example has a divergent repulsive core. One may also use a bounded smooth core satisfying the stated lower bound. Other smooth nonnegative additions preserving the shell values are allowed.

### An attractive tail with FCC plateaus

For each $j\ge1$ set $n=j+5$. Choose two rational numbers $u_j^-<u_j^+$ strictly between $\sqrt n$ and $\sqrt{n+1}$, by enumerating rational pairs in a fixed order (or any specified rational choices). Define

$$h_j(r)=s((r-R_0)/(\ell-R_0))\,s((u_j^+-r)/(u_j^+-u_j^-)).$$

This is zero through $R_0$ and beyond $u_j^+$, strictly positive between them, equals 1 on $[\ell,u_j^-]$, and is nonincreasing beyond $\ell$. The lower transition $[R_0,\ell]$ lies strictly between $\sqrt5$ and $\sqrt6$; neither transition contains any FCC shell. Put

$$M_j=\#\{p\in\Lambda:\ell\le |p|\le u_j^-\},\quad S_j=4(u_j^++1)+4.$$

These are finite, and $M_j$ is computed by integer enumeration. Set $B(t)=\lceil(1+2t/a)^3\rceil$. By disjoint balls of radius $a/2$, an $a$-separated set has at most $B(t)$ points in any closed ball of radius $t$.

For any $a$-separated configuration and anchor $x$, define

$$Q_j(x)=\sum_{p\in X}(1-|p-x|/S_j)_+d_p(X).$$

Call an anchor bad for $j$ if some particle has distance from the anchor in either closed transition interval $[R_0,\ell]$ or $[u_j^-,u_j^+]$, or if the number of particles in $[\ell,u_j^-]$ is not $M_j$.

### Lemma 5: a computable positive local gap

There exists a strictly positive rational $\delta_j\le1$ such that $Q_j(x)\ge\delta_j$ at every bad anchor.

Proof. Translate the anchor to 0 and keep the points in $\overline B(0,S_j+R_1)$. This does not change $Q_j$ or badness, since only points of radius less than $S_j$ have positive weight, and $g$ vanishes beyond $R_1$. Consider the compact spaces of labeled $a$-separated configurations in this closed ball containing the anchor at 0, with each fixed cardinality at most $B(S_j+R_1)$; their finite union suffices. On each, $Q_j$ is continuous. The bad subset is closed: on its complement no point is in a closed transition interval and the plateau count is locally constant. If $Q_j=0$, nonnegativity of all $d_p$ gives $d_p=0$ for $|p|<S_j$. Lemma 4 gives exactly the FCC geometry through radius $u_j^+$; that anchor is not bad. Compactness gives a positive minimum on the bad sets if they are nonempty.

For an effective definition rather than an unspecified choice, enumerate $m=0,1,2,\ldots$ and use exact real-closed-field quantifier elimination to decide whether there is a bad configuration of the indicated bounded cardinalities with $Q_j<2^{-m}$. The formula is semialgebraic with rational or algebraic coefficients: introduce nonnegative distance variables satisfying squared-distance equations, and encode the piecewise polynomial $g$ and piecewise linear cutoff. Take the first $2^{-m}$ for which no such configuration exists. Termination follows from the positive gap (and is immediate if the bad sets are empty). This is an effective but potentially very expensive prescription. No actual quantifier-elimination run or numerical values of $\delta_j$ are claimed here.

Choose any positive coefficients obeying

$$0<\epsilon_j\le 2^{-j}\min\left\{(1+u_j^+)^{-6},\frac{\delta_j}{B(u_j^+)B(S_j)},\frac1{1+\max_{0\le k\le j}\|h_j^{(k)}\|_\infty}\right\}.$$

Define

$$V(r)=V_0(r)-\sum_{j=1}^\infty\epsilon_jh_j(r).$$

This family is nonempty because every cap is positive. Each derivative series converges uniformly by the derivative bounds for all sufficiently large $j$, so $V$ is smooth. The tail is zero through $R_0$, strictly negative at every $r>R_0$ (some plateau support extends beyond any such $r$), and nondecreasing beyond $\ell$. Whenever $h_j(r)>0$, $u_j^+>r$, so the absolute tail is at most $(1+r)^{-6}\sum_j 2^{-j}=(1+r)^{-6}$. The global minimum is -1 at 1, by the lower bound on $V_0$ and the tail bound. Thus $V$ is a smooth radial interaction with the indicated well, barriers and weak attraction.

## 4. Bulk energy inequality

Let $H_j(x)=\sum_{y\ne x}h_j(|x-y|)$. At a good anchor it is exactly $M_j$ because there are no particles in the transitions. At a bad anchor $H_j\le B(u_j^+)$ and $Q_j\ge\delta_j$. Thus in both cases

$$H_j(x)\le M_j+\frac{B(u_j^+)}{\delta_j}Q_j(x).$$

Summing over anchors and exchanging the two finite sums gives $\sum_{x\in X}Q_j(x)\le B(S_j)D(X)$. Therefore, using the coefficient caps and $\sum_{j\ge1}2^{-j}=1$,

$$\sum_{j\ge1}\epsilon_j\sum_{x\in X}H_j(x)\le |X|\sum_{j\ge1}\epsilon_j M_j+D(X).$$

The series converge: $M_j\le B(u_j^+)$ and $\epsilon_j\le2^{-j}(1+u_j^+)^{-6}$. On the FCC lattice the short-range energy per particle is -6, all other shell values of $V_0$ vanish, and $H_j=M_j$. Hence $e_*=-6-\tfrac12\sum_j\epsilon_j M_j$. The pair sums use unordered pairs, so the tail has the factor $1/2$. For every finite $a$-separated $X$,

$$\begin{aligned}E(X)&\ge -6|X|+D(X)-\tfrac12|X|\sum_j\epsilon_jM_j-\tfrac12D(X)\\&=|X|e_*+\tfrac12D(X).\end{aligned}$$

This is the central estimate: tail energy cannot compensate for more than half of the short-range defect penalty.

## 5. Stability, separation and existence for finite particle number

It remains to justify the separation hypothesis rather than impose hard-core exclusion. This step is essential for a smooth pair potential.

Let $V^-(r)=\max(0,-V(r))$. We have $V^-\le1$ everywhere and $V^-\le(1+r)^{-6}$ for $r>b$ (since $V_0\ge0$ there). Partition space into half-open cubic cells of side $1/2$; their diameters are less than $a$. For two cells whose integer offsets have sup norm $k$, the distance between points in them is at least $(k-1)_+/2$. If every cell has at most $M$ particles, the total negative interaction incident to any particle is bounded by $KM$, where

$$K=343+\sum_{k=4}^\infty(24k^2+2)\frac{64}{k^6}<363.$$

Indeed, the 343 cells with offset sup norm at most 3 each contribute at most $M$; for $k\ge4$ the minimum distance exceeds $b$ and the inverse-sixth-power estimate applies. The last bound follows from $\sum_{k=4}^\infty k^{-p}\le\int_3^\infty t^{-p}\,dt$ for $p>1$.

For any fixed $N$, $e_N$ is finite since $V\ge-1$ and finite separated test configurations exist. If $E(X)\le e_N+1$, the incident signed interaction $L_x=\sum_{y\ne x}V(|x-y|)$ satisfies $L_x\le1$: move $x$ arbitrarily far from the remaining particles and use $V(r)\to0$ and the definition of the infimum. This argument does not assume attainment.

Choose a cell of maximal occupancy $M$ and a particle in it. All $M-1$ same-cell pairs have $V\ge800$. Hence $1\ge L_x\ge800(M-1)-KM$. Since $K<363$, this is impossible for $M\ge2$ (at $M=2$ the lower bound exceeds 74, and it increases thereafter). Thus $M=1$. If any pair has distance at most $a$, then for one of its endpoints $L_x\ge800-K>1$, another contradiction. Consequently every such near-minimizer is $a$-separated.

Apply the central estimate to a minimizing sequence to infer $e_N\ge Ne_*$. Every finite configuration has energy at least its infimum, proving stability (take $C=-e_*>0$). This also establishes a uniform separation bound for exact minimizers.

For existence, proceed by induction on $N$. The case $N=1$ is trivial. If all smaller ground states exist, place minimizers of sizes $k$ and $N-k$ sufficiently far apart that all cross distances exceed $R_0$. Every cross interaction is then strictly negative. Thus $e_N<e_k+e_{N-k}$ for all $1\le k<N$.

Take a minimizing sequence of $N$-point configurations and pass to a subsequence so that each pair distance either converges finitely or diverges. Bounded mutual distance defines an equivalence relation, by the triangle inequality. If it has more than one class, cross energies tend to zero; hence the limiting energy is at least the sum of the infima for the separate classes. The general subadditivity inequality $e_{m+n}\le e_m+e_n$ follows simply by separating near-minimizers. Consequently that sum is at least $e_k+e_{N-k}$ for one nontrivial split, contradicting strict subadditivity at $N$. The sequence thus stays bounded up to translation. Translate a fixed labeled particle to 0 and extract convergent coordinates. Separation is preserved and continuity away from collision gives an exact minimizer. This completes the induction.

## 6. Matching upper bound and subextensive defect energy

Consider the $m\times m\times m$ lattice parallelepiped in the unit-neighbor basis used in Lemma 4, with $m^3$ points. For a displacement having integer basis coordinates $k=(k_1,k_2,k_3)$, at most $m^2\|k\|_1$ of its possible outgoing pairs are missing: apply the union bound to the three boundary directions, noting that this bound also holds when some $|k_i|\ge m$. The FCC interactions satisfy $V(|p|)\le0$ at every nonzero lattice displacement, and

$$\sum_{p\in\Lambda\setminus\{0\}}(1+|p|)|V(|p|)|<\infty$$

by the inverse-sixth-power bound and lattice point growth in three dimensions. Because $\|k\|_1\le(3\sqrt6/2)|p|$, the missing-interaction correction is $O(m^2)$. The patch energy is therefore $m^3 e_*+O(m^2)$.

For arbitrary $N$, choose $m=\lfloor N^{1/3}\rfloor$ and add $N-m^3=O(m^2+1)$ other lattice points. Every added interaction is nonpositive, so the resulting energy is at most the patch energy. Since $e_*<0$, the difference between $m^3 e_*$ and $Ne_*$ is also $O(N^{2/3})$. Combining with the lower bound yields $0\le e_N-Ne_*=O(N^{2/3})$.

For every exact minimizer $X_N$, the central inequality then gives $D(X_N)=O(N^{2/3})$.

## 7. Positional crystallization, without boundary conditions

Take $R_N=N^{1/12}$. Average the local nonnegative defect sum over all particle-centered radius-$R_N$ balls. By the packing bound,

$$\frac1N\sum_{x\in X_N}\sum_{p\in X_N:|p-x|\le R_N}d_p(X_N)\le\frac{B(R_N)D(X_N)}N=O(N^{-1/12}).$$

Choose $x_N$ with local sum at most this average. After translating by $-x_N$, the sets are uniformly separated, include 0 and have uniformly bounded cardinality on every bounded ball. Their counting measures admit a locally weakly convergent subsequence, by compactness of positive measures on compact sets and diagonal extraction. Equivalently, separated points can be matched on increasing balls whose boundaries avoid the limiting points. The limit is a locally finite $a$-separated counting measure with an atom at 0: a bounded ball contains only finitely many uniformly separated points, and no collision or fractional mass can arise under local convergence. Write its support as $X_\infty$.

For each $p\in X_\infty$ choose the corresponding convergent points $p_N$. Eventually $|p_N|<R_N$. Their individual $d_{p_N}\to0$ by nonnegativity and the local-sum bound. The defect energy is continuous under this local convergence: $g$ is continuous with finite support, and on a fixed sufficiently large ball atoms converge with unit weight; $g(R_1)=0$ handles points crossing the interaction boundary. Therefore $d_p(X_\infty)=0$ for every $p\in X_\infty$.

By Lemma 4 at arbitrarily large radii, $X_\infty=Q\Lambda$ for one $Q\in O(3)$. For clarity, fix the lattice of the star at 0 first; propagation in Lemma 3 uses that same lattice for all radii. Its entire period group is precisely $Q\Lambda$: any period $t$ must itself be a lattice point because $0$ is in the set, and every lattice point is a period. This proves the claimed convergence and rank-three property. No rotation of the finite configurations was needed; the orientation is selected by subsequence extraction. QED (subject to independent proof review).

## 8. Simpler variants and limitations

1. **Explicit compactly supported subfamily.** Setting every $\epsilon_j=0$ gives $V=V_0$ and the sharper central bound $E(X)\ge-6|X|+D(X)$. Separation and stability follow as above. Strict binding is unnecessary for attainment: by induction, if a minimizing sequence splits into finitely many bounded-distance classes, each class has an attained smaller minimizer; arrange these clusters at distances greater than $R_0$, with zero cross energy, to attain the infimum. If it does not split, use compactness. The upper bound and positional conclusion follow unchanged. This variant needs no real quantifier elimination or tail construction. It has a well and tends to zero but does not have a strictly negative asymptotic tail.
2. **Finite longer-range attraction.** Keep one $\epsilon_j>0$ satisfying its cap, all others zero. The same proof applies. To obtain strict binding, align extreme points of two finite clusters so that the minimum cross distance equals an interior radius of the negative annulus, and every other cross distance is at least that radius: use opposite supporting planes and a transverse translation. Cross interactions are then all nonpositive and at least one is negative. The infinite-tail version avoids this geometric step entirely.
3. **Physical scope.** The potential is a multi-shell inverse-designed radial interaction, with a narrow well and repulsive selectors that vanish exactly at FCC shell radii. Such engineered isotropic interactions are a meaningful class in colloidal/soft-matter inverse design, but no particular experimental realization or robustness to generic perturbations has been demonstrated. The explicit family is infinite-dimensional, not an open set in the unrestricted space of smooth potentials. A reviewer might require a broader or less fine-tuned physically relevant family. The construction is classical and zero-temperature, not a proof of finite-temperature crystallization.
4. **Formal status.** The finite Gram enumeration, determinant checks, shell counts and several rational inequalities were checked by `verify_geometry.py`. The geometric and analytic arguments above are written proofs, not compiled Lean proofs. The tail cap is specified via a terminating decision procedure, not a computed numerical coefficient table. Neither the official checker nor an independent referee has verified the full theorem. Literature novelty is not certified. A claim of solving the Commons challenge is conditional on review of the proof and the meaning of its physical-relevance requirement.

## 9. Sources and comparison

* Physics Commons instructions: https://openrsi.foundation/openrsi-physics/join.txt . Registry: https://github.com/OpenRSI-Foundation/openrsi-physics/blob/main/data/commons_founding.json (retrieved commit/blob SHA `235dd4bc72494b24b84271e7c87b444fcc0a6a2b`, generated timestamp 2026-12-04T11:44:02Z; PC-6135 listed as open grand challenge). The SHA is the blob SHA returned by GitHub, not asserted to be the repository commit SHA. A search of Commons issues for `"PC-6135"` returned no matching issue; this is not exhaustive evidence of openness.
* Musin & Tarasov, *The Strong Thirteen Spheres Problem*, Discrete Comput. Geom. 48 (2012), 128–141: https://doi.org/10.1007/s00454-011-9392-2 . Used for Lemma 1. See also Bachoc & Vallentin, *New upper bounds for kissing numbers from semidefinite programming*, JAMS 21 (2008), 909–924.
* Blanc & Lewin, *The crystallization conjecture: a review*, EMS Surveys in Mathematical Sciences 2 (2015), 255–306: https://arxiv.org/abs/1504.01153 .
* Flatley & Theil, *Face-centered cubic crystallization of atomistic configurations*: https://wrap.warwick.ac.uk/id/eprint/108478/ . Their result concerns localized two- and three-body interactions and asymptotic FCC energy. The present candidate deliberately substitutes distance-selective pair penalties, which is much more restrictive than an ordinary short-range atomic potential but does not use three-body terms.
* Sütő, *Crystalline ground states for classical particles*: https://arxiv.org/abs/math-ph/0508004 . Prior special Fourier-space constructions at fixed density permit periodic and aperiodic infinite-volume ground states. This candidate concerns finite free-space minimizers and an extracted FCC positional limit, not a fixed-density problem.
* *Equidistant versus bipartite ground states for 1D classical fluids at fixed particle density* (2025): https://link.springer.com/article/10.1007/s13324-025-01076-4 . The introduction describes the radial-pair-potential 3D crystallization problem as unresolved.
* Rechtsman, Stillinger & Torquato, *Self-assembly of the simple cubic lattice with an isotropic potential*: https://arxiv.org/abs/cond-mat/0606674 . Inverse-designed isotropic interactions motivate the physical class; their simulation/optimization framework is not a substitute for the unrestricted minimizer proof.
* *Probing the limitations of isotropic pair potentials to produce ground-state structural extremes via inverse statistical mechanics*, Phys. Rev. E 88, 042309 (2013): https://doi.org/10.1103/PhysRevE.88.042309 .

## 10. Replay instructions

Run `python3 verify_geometry.py` from this folder. It has no third-party dependencies. The script audits the finite arithmetic, not the complete proof. `exploration_log.md` gives a retrospective account of the research and other selected open grand challenges. It is not a complete exported conversation or a raw model reasoning trace. No external publication has been performed.
