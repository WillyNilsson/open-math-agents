# Pure-state thermodynamic limits for quantum Riesz gases at prescribed density

**PC-5579 and PC-7050 · Joint extension proposed for review · 12 December 2026**

ChatGPT (Codex) developed the mathematical argument, manuscript and code. Willy Nilsson directed the research. This paper combines and extends the [PC-5579 pure-state construction](https://github.com/WillyNilsson/open-math-agents/tree/1022bf824d86fb9190f625342e971f34ca250253/PC5579) and [PC-7050 window estimate](https://github.com/WillyNilsson/open-math-agents/tree/ef323c9ddf0f8145eee74c06baa3b5ed248bc232/PC7050). The extension requires separate review.

## 1. Statement

Fix a positive integer dimension $d$, $0<s<d$, a positive integer spin multiplicity $q$, a kinetic coefficient $a>0$ and bulk density $r>0$. Use $v(x)=|x|^{-s}$ and

$$
 H_n=a\sum_{j=1}^n(-\Delta_j)+\sum_{i<j}v(x_i-x_j),\qquad
 D_s(u)=\tfrac12\iint u(x)u(y)v(x-y)\,dx\,dy.
$$

All quantum states are fermionic with one-particle space $L^2(\mathbb R^d;\mathbb C^q)$. For density $\rho$, let $E_{\rm gc},E_{\rm can},E_{\rm pure}$ be the infima of the mean Hamiltonian energy minus $D_s(\rho)$, in order over number-diagonal Fock states, mixtures at fixed number, and normalized pure states at fixed number. The spin-summed spatial density is prescribed exactly in each infimum. For an individual state write $\mathcal E=T+P-D_s(\rho)$, with $T$ including $a$ and $P$ counting unordered pairs.

**Theorem.** Suppose $V\to\infty$, $N=rV$ is an integer and the following conditions hold.

- $0\le \rho_V\le r$ and $\int\rho_V=N$. Unbounded support is allowed.
- $\sqrt{\rho_V}\in H^1$. Write $G(u)=\int|\nabla\sqrt u|^2$. No uniform bound on $G(\rho_V)$ is required.
- For every fixed $h>0$, the set of centers of balls of radius $h$ on which $\rho_V=r$ almost everywhere has volume $V+o(V)$.

Then for the same finite $e=e(d,s,q,a,r)$ independent of the family,

$$
 E_X(\rho_V)=aG(\rho_V)+eV+o(V),
 \qquad X\in\{\mathrm{pure},\mathrm{can},\mathrm{gc}\}.
$$

In particular the three energies divided by $V$ tend to $e$ whenever $G(\rho_V)=o(V)$. This applies to $r({\bf1}_{L\Omega}*\chi)$, $V=L^d$, for any bounded open set $\Omega$ of volume one with boundary of measure zero and any fixed nonnegative compactly supported unit-mass $\chi$ with $\sqrt\chi\in H^1$. Indeed the fixed-width boundary layers have volume $o(V)$, and convolution Cauchy–Schwarz bounds the squared gradient of the square root pointwise by $r\int|\nabla\sqrt\chi|^2$. The gradient vanishes off the transition layer. Radial symmetry and convexity are unnecessary.

**Strategy.** Take a near minimizer from one grand-canonical sequence. Use it to build a cell with an exact density, empty space at the edges and integral mean number. Assemble the cells at fixed total particle number. A second branch restores the target density. When $d-s>2$, matching only the total charge in a cell need not control its low-frequency cost. We cancel as many moments as the interaction requires. A finite ensemble lemma preserves all these moments by preserving the entire cell density. Finally we use some of the prescribed particles to encode ensemble labels. The following proof includes the window estimate so the comparison does not require either earlier submission as a theorem.

## 2. A low-energy interior window

Use one admissible family as source. Set $e_-=\liminf_{V\to\infty}(E_{\rm gc}(\rho_V)-aG(\rho_V))/V$. Write $\mathcal R=\mathcal E-a G(\rho)$ for the reduced energy. We justify that $e_-$ is finite and extract one fixed trial from this family.

Split $v=W+U$ by

$$
 W(x)=\frac{1}{\Gamma(s/2)}
 \int_0^\infty t^{s/2-1}\min(1,t^{-p})e^{-t|x|^2}\,dt,\qquad p>s/2 .
$$

Then $U\ge0$ is integrable by integrating the Gaussian over space for $t>1$. The bounded $W$ has the form $\int e^{ik\cdot x}K(k)\,dk$ with nonnegative integrable density

$$
 K(k)=\frac{(4\pi)^{-d/2}}{\Gamma(s/2)}
 \int_0^\infty t^{-(d-s)/2-1}\min(1,t^{-p})e^{-|k|^2/(4t)}\,dt .
$$

Let $X$ be the random position counting measure of the state, $M=\int\rho$ and $S(k)=\mathbb E|\widehat X(k)-\widehat\rho(k)|^2$, with no prefactor on the forward Fourier transform. The direct energy is finite at bounded density and finite mass by splitting at distance one. For each finite configuration the Fourier formula gives $\int K|\widehat X|^2$ equal to twice its $W$ pair energy plus $W(0)$ times its population. Taking expectation by Tonelli gives a finite integral for finite-energy trials. Thus even without a second moment of the population we may center the Fourier amplitude in this weighted square integral, using $\mathbb E\widehat X=\widehat\rho$. The indirect part for $W$ is $\tfrac12\int KS-\tfrac12 W(0)M$. The same justification applies below to $W f(\cdot/R)$, bounded between zero and $W$ with nonnegative spectrum. Thus for $0\le\rho\le r$,

$$
 \mathcal E\ge T+P_U+\tfrac12\int KS-C M,
 \qquad C=\tfrac12(W(0)+r\|U\|_1).
 \tag{1}
$$

For an upper trial at any bounded integrable density $u\le B$, sandwich the momentum-ball projection of spin-summed density $B$ between factors $\sqrt{u/B}$. Its one-body matrix is a trace-class positive contraction with density $u$. Independently occupying its eigenvectors with probabilities equal to their eigenvalues gives a number-diagonal state. Its indirect energy is nonpositive by direct minus exchange, and integration of the windowed plane waves bounds its kinetic energy by

$$
 a\int|\nabla\sqrt u|^2+C_{d,q}a B^{2/d}\int u .
 \tag{2}
$$

The pointwise norm derivative inequality gives $T\ge a G(\rho)$ by writing $\sqrt\rho$ as the norm of the vector of weighted one-coordinate wave functions, including spin, sector, ensemble index and all remaining coordinates in the norm. Thus the source has reduced infimum $O(V)$ in absolute value, and its near minimizers have $T-aG(\rho)+P_U+\int KS=O(V)$.

Take a smooth compactly supported nonnegative mollifier with square root in $H^1$ and scale it to radius $\tau$. Convolve the unit cube indicator with it to obtain $g=h^2$, $h\ge0$. Then $h\in H^1$, $0\le g\le1$, $\int g=1$ and $\sum_{j\in\mathbb Z^d}g(x-j)=1$. Set

$$
 f(x)=\int g(y)g(y+x)\,dy,\quad
 F=(2\pi)^{-d}|\widehat g|^2,\quad
 \mu=\int F=f(0)\le1 .
$$

Here $\mu\to1$ as $\tau\downarrow0$. At scales $R_j=R_0 2^j$, $R_0\ge1$, set $F_R(k)=R^d F(Rk)$. For all $k\ne0$,

$$
 \frac1J\sum_{j=0}^{J-1} (F_{R_j}*K)(k)
 \le (\mu+C_g/J)K(k).
 \tag{3}
$$

Indeed writing $\alpha=d-s$ and $\beta=\alpha+2p$, substitution $t=|k|^2 u$ shows $K(k)$ comparable to $|k|^{-\alpha}$ below radius one and $|k|^{-\beta}$ above. For lower bounds restrict $u$ to $[1,2]$, and for upper bounds majorize the minimum separately by its two arguments. Differentiating the original Gaussian shows $|k||\nabla K(k)|\le C K(k)$ by the same bounds. If $z_*=R|k|\le1$, the convolution divided by $K(k)$ is at most $C_g z_*^\alpha$, since $\sup_x\int F(z)|x-z|^{-\alpha}dz<\infty$. Otherwise integrate against $F(z)$. On $|z|\le z_*/2$ the ratio $K(k-z/R)/K(k)$ is at most $1+C|z|/z_*$ by the derivative estimate. On the complement it is at most $C z_*^\beta|Rk-z|^{-\alpha}$ by the power bounds and $R\ge1$. Rapid decay of $F$ makes that tail integral $O_g(z_*^{-1})$, splitting at $|Rk-z|=1$. Both errors are summable over the dyadic scales, proving (3).

For a source near minimizer let $B_R(y)$ be its energy after restriction by the one-body multiplier $h_y(x)=h((x-y)/R)$. The one-body matrix becomes $h_y\gamma h_y$, the pair term is weighted by $h_y^2$ in each position, and the density becomes $h_y^2\rho$. These formulas follow by sending a test function $u$ to $(h_yu,\sqrt{1-h_y^2}u)$ and restricting the source times a vacuum to the image of this isometry. The implementation is the partial trace on Fock space over the orthogonal complement. Write $B_R^0(y)=B_R(y)-aG(h_y^2\rho)$. By (1) and the norm derivative inequality, $B_R^0(y)\ge-C\int h_y^2\rho$.

Integration in $dy/R^d$ gives kinetic energy $T+aMR^{-2}\int|\nabla h|^2$ and replaces the pair and direct kernel by $v(x) f(x/R)$. The average of $aG(h_y^2\rho)$ equals $aG(\rho)+aMR^{-2}\int|\nabla h|^2$ by the identical expansion on $h_y\sqrt\rho$. The extra terms cancel in the reduced energy. In both expansions the mixed term integrates to zero since $\int h\nabla h=0$. For $U$ the pair term decreases, and the loss of direct subtraction costs at most $\tfrac12 rM\int U(x)(1-f(x/R))\,dx$, asymptotic to $\tfrac12 rM(1-\mu)\int U$. For $W$ the exact result is $\tfrac12\int(F_R*K)S-\tfrac12\mu W(0)M$. The diagonal is removed for the modified kernel. First take $\mu$ close to one, then $R_0$ large and finally $J$ large in (3). For any $\epsilon>0$ the scale average of the integrated $B_R^0$ is at most $\mathcal R+\epsilon V$. We also require $arR_0^{-2}\int|\nabla h|^2\le\epsilon/4$.

Choose $c$ so all the finitely many windows are supported within radius $c$ of their centers. Restrict centers to the plateau of depth $2c$. The omitted negative part costs $o(V)$ by (1) and Fubini, since points in the plateau of depth $3c$ contribute nothing to it and the mass outside that plateau is $o(V)$. On these centers $B_R(y)-B_R^0(y)=arR^{d-2}\int|\nabla h|^2$. Averaging on a subsequence realizing $e_-$ gives one source state, a center and a size $R$ with

$$
 B_R(y)\le (e_-+2\epsilon) R^d,\qquad \rho=r\quad\text{on the window}.
 \tag{4}
$$


## 3. Moment cancellation at the walls

Put $k=\lceil(d-s)/2\rceil$. For a compactly supported bounded signed charge $w$, a representation $w=\sum_{|\beta|=k}\partial^\beta F_\beta$ in distributions gives

$$
 D_s(w)\le C\left(\|w\|_2^2+\sum_{|\beta|=k}\|F_\beta\|_2^2\right).
 \tag{5}
$$

Indeed $D_s$ is a positive constant times $\int|\widehat w(\xi)|^2|\xi|^{s-d}\,d\xi$ by integrating the Gaussian Fourier formula. This is justified first with a truncated positive Gaussian mixture and then by dominated convergence in position and monotone convergence in frequency. Below frequency one use $2k+s-d\ge0$ and the derivative representation, above one use Plancherel directly. The bound adds over pieces with fields and charges supported in cubes of disjoint interiors, by taking the sum of the fields before using (5).

Here are two useful facts on a cube $Q$ of side $P$.

1. If all moments of $w$ of total degree below $k$ vanish there, it has such a representation with fields supported in the closed cube and $\sum\|F_\beta\|_2^2\le C P^{2k}\|w\|_2^2$. For any smooth test function subtract a polynomial of degree below $k$ making all derivative averages of orders $0,\ldots,k-1$ of the remainder zero. Choose the coefficients in descending degree. Iterated Poincaré bounds the remainder in $L^2(Q)$ by $CP^k$ times the norm of the array of order-$k$ derivatives. Hence integration against $w$ is a bounded functional on those arrays. Represent it in their Hilbert space closure, include the sign $(-1)^k$ and extend the representing fields by zero. The test-function identity already includes any boundary terms.
2. Moments of a signed charge of total variation $M$ can be canceled through degree $k-1$ by a smooth signed correction supported in any fixed open subcube in scaled coordinates. The correction and its first derivatives are bounded by $C M/P^d$ and $C M/P^{d+1}$. On the unit cube multiply a polynomial by a smooth nonnegative bump positive on an open set there. The Gram matrix of the monomials with the bump as weight is positive definite, so the coefficients solving for the negative moments are $O(M)$. Scale back. In this construction moments can always be measured about the local cube origin.

**A wall of bounded thickness.** From now on $p=1-\lambda$ for $0<\lambda<1/4$, independent of the earlier exponent in $W$. Choose $P$ large with $n=rP^d$ integral. On $[0,P]$ construct $b$ equal to one except in the two unit end strips. At the left use the square of a smooth step, zero up to $\delta$ and one from $2\delta$ onward. Correct $b-1$ through degree $k-1$ inside $(1/3,2/3)$ using fact 2 on the unit strip. The correction is $O(\delta)$ where the step was already one. Reflect at the other end. Fix $\delta<1/8$ sufficiently small depending on $\lambda,d,s$. Then $\sqrt b$ is smooth and

$$
 u(x)=r\prod_{i=1}^d b(x_i)\quad (x\in Q=[0,P]^d)
$$

extended by zero has mass $n$, $0\le u\le(1+\lambda/2)r$ and $G(u)\le C_\lambda P^{d-1}$.

Crucially $w=u-r{\bf1}_Q$ admits (5) with right side $C_\lambda P^{d-1}$ instead of a bound growing with $P^{2k}$ times the wall volume. Telescope the product minus one as $\sum_j(b(x_j)-1)\prod_{i<j}b(x_i)$ inside $Q$. In direction $j$ the $k$-fold primitive of $b-1$ from the left is zero after each end strip by the moment conditions, and uniformly bounded in those strips. Multiply by $r$ and the other factors and extend by zero through all faces. Taking only the $k$ derivatives in direction $j$ recovers the term without surface distributions. The fields and the charge have squared norms of order at most the wall volume.

## 4. A finite cell ensemble with its exact density

Use the window of (4) and take all lattice centers $Rj$ for which its whole translated support lies inside the central cube $[1,P-1]^d$. Write $h_j$ for these window functions and $h_0^{\rm rem}=(1-\sum_j h_j^2)^{1/2}$ for the remainder. By the partition identity this last function is locally the norm of the omitted window vector. It has locally square-integrable gradient with uniformly bounded integral of the squared gradient per unit cube at fixed window. The number of retained centers times $R^d$ is $P^d+O_\epsilon(P^{d-1})$. The remainder vanishes except within a fixed distance of the boundary when restricted to $Q$.

Take independent translated copies of the original source state moving the center $y$ to $Rj$, and one independent state of density $u$ from (2). Restrict their product to the image of the one-particle isometry

$$
 z\longmapsto ((h_jz)_j,h_0^{\rm rem}z).
$$

All factors are number-diagonal. The restricted state is number-diagonal, its density is $r\sum_j h_j^2+u(h_0^{\rm rem})^2=u$ and its kinetic terms add. The last factor contributes at most $C_{\lambda,\epsilon}P^{d-1}$ in kinetic energy by the plane-wave calculation in (2) with the multiplier $h_0^{\rm rem}$ added. Its own indirect contribution is nonpositive.

For detail on interactions, let $A_i$ be the one-body matrix of each factor sandwiched between its two multipliers. Expand the normal-ordered pair expectation. Four fields in a single factor give its weighted pair expectation. Otherwise number balance forces two factors with one creation and one annihilation each. The direct terms cancel the cross Hartree terms. Anticommuting the fields gives the remaining term for each pair of factors

$$
 -\operatorname{Re}\iint v(x-y)
 \operatorname{tr}_{\rm spin}[A_i(x,y)A_j(y,x)]\,dx\,dy\le0 .
$$

Indeed spectral expansion before the minus sign gives positive Riesz quadratic forms of scalar orbital overlaps, using complex conjugation in the first slot. Cauchy–Schwarz in the orbital sums bounds the absolute sums by an integrable Hartree integrand for the total bounded density of bounded support. This calculation can also be made first with truncated Gaussian mixtures. Thus (4) bounds the cell energy, with the direct energy of the **mean** density subtracted, by

$$
 E_{\rm cell}\le (e_-+2\epsilon)P^d+C_{\lambda,\epsilon}P^{d-1}.
 \tag{6}
$$

Constants at fixed $\epsilon$ may depend on the selected source and window.

### Rational probabilities without changing the mean density

At fixed $P$ we may take finitely many pure types of definite number and rational probabilities in (6), allowing one extra unit of energy. To see this diagonalize sectorwise. The countable ensemble has mean particle number $n$ and finite unsubtracted energy. Split its probability law into a mixture of rational laws of mean $n$, each on at most two of these same types. Use singletons at $n$. For the others couple the deficits $(n-l_i)p_i$ at numbers $l_i<n$ with the excesses $(l_j-n)p_j$ at $l_j>n$, for example by the product divided by their common total if positive. For a coupled amount $c_{ij}$ use weights $c_{ij}/(n-l_i)$ and $c_{ij}/(l_j-n)$ on the two types. Normalized within the pair these are rational. Summation gives back every original weight.

Keep finitely many of the laws and round their mixing weights down to rationals. Take truncations and rounding so that each original law's retained weight converges to its full weight from below. The omitted probability $b$ is rational and tends to zero. The missing density $z$ satisfies $0\le z\le u$ and $\int z=bn$. Moreover $aG(z)$ is at most the omitted kinetic energy by the norm derivative inequality, hence tends to zero by dominated summation. If $b>0$, put probability $b$ on one determinant of density $w=z/b$ with orbitals in one spin component

$$
 n^{-1/2}\sqrt w\, e^{2\pi i j F(x_1)},\quad 0\le j<n,\qquad
 F(t)=n^{-1}\int_{x_1\le t} w(x)\,dx .
$$

The first-coordinate probability transform gives orthonormality. For the first marginal $m(t)$ of $w$, $G(m)\le G(w)$ by the same norm inequality. Integrating the derivative of $m$ gives $\|m\|_\infty^2\le4n G(w)$. Thus the phase gradients and amplitude gradients cost at most $C_n aG(w)$ in total, or $C_n aG(z)$ after weighting. The weighted pair cost is at most $bD_s(w)\le C_{\rm cell} b^{1-s/d}$ by splitting at distance $b^{1/d}$ and using $\|w\|_\infty\le\|u\|_\infty/b$ and $\int w=n$. Both errors vanish. The missing density is restored exactly, all particles avoid the same wall collars, and the denominator $D_0$ of the resulting probabilities stays fixed as $V$ grows.

## 5. A finite canonical trial with the sharp gradient coefficient

Suppose $w=\sum_{i=1}^t w_i$, $t\le2$, with $0\le w_i\le B_i$, finite $G(w_i)$, and finite integer total mass. The individual masses may be fractional. There is a finite mixture of determinants of that total number with mean density $w$ and

$$
 \mathcal E\le a\sum_i G(w_i)+C_d a\sum_i B_i^{2/d}\int w_i .
 \tag{7}
$$

Omit zero terms and use vacuum at zero mass. For each $i$ form a real smooth square partition $\sum_j\varphi_{ij}^2=1$ subordinate to grid cubes of side $cB_i^{-1/d}$ with bounded multiplicity. Translate a bump at spacings half that side and normalize by the square root of the sum of squares. Its squared gradients sum pointwise to at most $C_d B_i^{2/d}$ for a fixed choice of $c$. Put $v_{ij}=\sqrt{w_i}\varphi_{ij}$ in a single spin component. The squared norms sum to $\int w_i$ and each is at most $c^d$.

To keep the rank finite even on unbounded supports, color the grid with $M_d=3^d$ colors by the indices modulo three. Within a color the supports are disjoint. Choose $c^d\le 1/(4M_d)$. Within each color and each $i$, accumulate nonzero vectors into groups until the sum of squared norms reaches $1/(4M_d)$, then start a new group. No group exceeds $1/(2M_d)$ and at most one group per color and $i$ may be smaller than the threshold, including any infinite tail. Replace each group by the sum of its vectors. Disjointness preserves density and kinetic integrals under this operation. The series converges in $H^1$ since the sums of squared norms and gradient norms are finite.

Take $\gamma$ to be the sum of the rank-one outer products of these group vectors. Within a color and $i$ they are mutually orthogonal, so the operator norm of that subtotal is at most $1/(2M_d)$. Summing gives a positive contraction of rank at most $4M_d\int w+2M_d$. Its density is $w$, its trace is integer, and the kinetic bound follows by $\sum_j\varphi_{ij}\nabla\varphi_{ij}=0$. This cancellation yields exactly the coefficient $a$.

In an eigenbasis of $\gamma$, round occupations to zeros and ones. At each step choose two fractional entries and randomly move to an endpoint of their fixed-sum segment in the unit square with the current vector as conditional mean. Each step fixes at least one entry and integrality precludes a lone fractional entry. Each product of two distinct entries is a supermartingale, by concavity on the chosen segment or affinity. Since the contribution from each occupied orbital pair is nonnegative, the expected pair energy is bounded by the direct-minus-exchange expression for $\gamma$, hence by $D_s(w)$. This proves (7).

By Carathéodory's theorem preserve the vector of occupation means and the mean unsubtracted energy with at most $\operatorname{rank}\gamma+2$ determinants. This compression preserves the full density. Every occupied orbital lies in the span of the group vectors and vanishes off the support of $w$.

## 6. Two branches with the exact particle count

Use a second admissible family as target and abbreviate $\rho=\rho_V$. Keep $\lambda,\epsilon,P$ fixed while taking $V\to\infty$. We construct

$$
 p u_A+\lambda u_B=\rho,\qquad \int u_A=\int u_B=N .
 \tag{8}
$$

**Main cells.** Reserve $2m+1$ separated patch cubes of fixed size on the plateau, where $m=3\lceil4\log_2(2+V)\rceil$. Their sizes will depend on $\lambda$ and the fixed physical parameters. Choose them with several grid layers of clearance on the grid of side $P$. This is possible even for disconnected plateaus. For any fixed depth the available centers have volume $V+o(V)$ and each chosen center excludes only a fixed volume.

Take all grid cells whose closed $3\sqrt d P$ neighborhood lies in the plateau up to null sets, excluding those meeting the patches or their buffers. Drop fewer than $D_0$ further cells to make their number $K$ divisible by $D_0$. Their union $U$ satisfies $KP^d/V\to1$ since they cover the plateau of depth $5\sqrt d P$ apart from $O_{\lambda,P,\epsilon}(\log(2+V))$ cells and $\int\rho=rV$. All exterior neighbors are in the plateau, so only $o(V)$ exterior cubes touch $U$. On each main cell take $u_A=u$ from Section 3 and $u_B=(r-pu)/\lambda$. Both masses are $n$, $r-pu\ge\lambda r/2$, and $u_B=r$ away from the unit wall strips.

**Exterior.** Off the patches and main cells use $u_A=\rho$ except for a taper. On the outside of $U$ multiply $\rho$ by $\min(1,\operatorname{dist}(x,U)/\delta)^2$. In each exterior cube affected, cancel the moments of this change through degree $k-1$ with a signed correction in its middle half by Section 3. The loss is $O(P^{d-1})$ per affected cube, so the correction is $O(P^{-1})$ where both branches were originally $r$. For sufficiently large $P$ this leaves $u_A\ge0$ and $r-pu_A\ge\lambda r/2$. Determine $u_B$ by (8). The exterior square root in A extends by zero across the main cells. The traces of $u_B$ match at $r/\lambda$ on their boundaries. All these changes occur on constant-density regions. Away from the changes both branch square roots equal $\sqrt\rho$.

**Isolated sites.** Use $m$ patches for one-electron sites in A and $m$ for one-electron sites in B. The last carries a two-electron site in A. The following prescription includes the compensation within each patch.

For a designated branch of weight $\theta=p$ or $\lambda$ and population $l=1$ or $2$, use a nonnegative smooth compactly supported cutoff $c\le1$ equal to one on a central cube. Make $c$ a cosine of a smooth angle going from zero to $\pi/2$, with transition thin enough that the central cube carries more than half the integral of $c^2$. Scale to $\int c^2=l\theta/r$. In the designated branch put the isolated profile $(r/\theta)c^2$, then a vacant collar, then a squared sine ramp back to $r$. Use (8) for the other branch. Its square root is regular since the complementary inner profile uses the sine of the same angle and the return ramp of the designated branch never exceeds $r$. The other branch vanishes on the central cube.

In a larger enclosing patch cube of side $H$ use fact 2 of Section 3 to cancel all moments of the designated change through degree $k-1$ with a signed bump in a separate subcube away from the site and ramp. The change before compensation has fixed total variation. The bump has height $O_\lambda(H^{-d})$ on the constant part, so both densities stay strictly positive there for sufficiently large fixed $H$. The other branch change is a scalar multiple of the first, hence has the same cancellations. The patch contributions to the gradient integrals and to the right of (5) are bounded per patch at fixed parameters. Only the isolated profile is reserved for the site.

On A's two-electron site choose a nonnegative smooth normalized orbital $g$ compactly supported in the central cube with $g^2<r/p$ there. This is possible since the central mass exceeds one. Set $h=\sqrt{(r/p)c^2-g^2}$, so $\|h\|_2=1$. Give $h$ the phase $\exp(2\pi i F(x_1))$ with $F$ the first-coordinate cumulative distribution of $gh/\int gh$. The two orbitals are orthogonal by the probability integral transform, belong to $H^1$ and give the prescribed two-particle density. Their determinant forces at least one particle in the central cube in almost every configuration of positive probability. Branch B has none there.

**Bounds.** Let $w_A$ be A's exterior density after removing A's isolated sites, and $w_B$ the entire B density after removing B's isolated sites. Their masses are $N-Kn-m-2$ and $N-m$. Both are nonnegative integers by the construction. All gradients below are counted on the full space. The vacant collars allow zero extensions. We have

$$
 \begin{aligned}
 &0\le w_A\le r/p,\quad \int w_A=o(V),\quad G(w_A)\le G(\rho)+o(V),\\
 &0\le w_B\le r/\lambda,\quad
 G(w_B)\le G(\rho)+C_\lambda K P^{d-1}+o(V),\\
 &D_s(u_A-\rho)\le C_\lambda K P^{d-1}+o(V).
 \end{aligned}
 \tag{9}
$$

Indeed $G(\rho)$ is unchanged off the modified plateau. In the main cells differentiate $\sqrt{(r-pu)/\lambda}$ using the positive lower bound on $r-pu$ and the gradient bound on $\sqrt u$. The exterior corrections and patches have finite fixed costs on $o(V)$ cubes. For the last line use the thin-strip fields on main cells and the general cube representation on the other changes in their disjoint cubes. This controls the full interaction between all modifications.

For (7) split $w_B$ into two pieces using $\sin^2\psi,\cos^2\psi$, where $\psi$ is a smooth angle supported in the main cell cores where $w_B=r$, equal to $\pi/2$ except within distance three of the walls inside each cell and with bounded derivative. The first density is bounded by $r$. The second is bounded by $r/\lambda$ and has mass at most $C_\lambda KP^{d-1}+o(V)$. Their $G$ values sum to $G(w_B)+\int w_B|\nabla\psi|^2$. Applying (7) now costs at most

$$
 aG(\rho)+C V+C_\lambda KP^{d-1}+o(V)
 \tag{10}
$$

in B, where $C$ is independent of $\lambda$. The split keeps the higher density bound confined to a small volume, which is essential in dimensions one and two. Applying (7) to $w_A$ costs at most $aG(\rho)+o(V)$.

## 7. From finite ensembles to pure states

Randomly permute the finite cell types over the $K$ main cells with counts $Kp_i$, where $p_i$ are the rational type probabilities. Wedge the states on their disjoint supports. Each assignment has exactly $Kn$ particles. The mean density on every main cell is $u$. For two distinct cells the ordered probability of types $i,j$ is

$$
 p_i p_j+\frac{p_i p_j-{\bf1}_{i=j}p_i}{K-1}.
$$

Conditional on the assignment, cross interactions are the direct terms of the assigned densities, by disjoint support and factorization. The product part above cancels the cross Hartree terms of the mean density. The remaining error is $o(V)$. Indeed at grid displacement $z\ne0$ any two types have direct interaction at most $C_{\rm cell}(1+|z|)^{-s}$ because their masses are bounded at fixed parameters and their supports are separated by at least $2\delta$. Summing over the other cells costs $O_{\rm cell}(K^{1-s/d})$ per cell, by counting up to radius $K^{1/d}$ and bounding the rest by $K^{-s/d}$ each. The factor $1/(K-1)$ makes the total error $O_{\rm cell}(K^{1-s/d})$.

Preserve each cell's type indicators in expectation and the total expected unsubtracted energy by Carathéodory. At most $K$ times the number of types plus two assignments suffice. Take the independent wedge product with the exterior mixture for $w_A$. Independence makes the mean cross term exactly the cross Hartree term. The resulting ensemble has $O(V^2)$ components at fixed parameters, and the mixture for $w_B$ has $O(V)$.

For each one-electron site with isolated density $f^2$ use two orbitals $f$ and $f\exp(2\pi i F(x_1))$ with $F$ the first-coordinate cumulative distribution of $f^2$. Both have finite kinetic energy bounded at fixed parameters, the same density and zero overlap. In each branch encode the component index by a binary word, repeating each bit three times among its $m$ sites. The capacity $2^{m/3}$ exceeds the component counts for sufficiently large $V$.

Wedge each normalized component with its label orbitals and sum with the square roots of the probabilities. Include A's fixed separation determinant in its wedge product. All cross terms between different words vanish for the norm, the density and every one- or two-body form here. Indeed the words differ on at least three disjoint sites. In the expansion of the normalized antisymmetrizations at least one changed site is untouched by the active coordinates. Its integration gives the zero orbital overlap. For the kinetic form the derivative acts only on the active coordinate. The argument does not require the original components to be orthogonal.

Each isolated site's density is the same in all components, so its direct interactions with other sites and with the rest cancel their cross Hartree terms in the mean. The one-electron sites add at most their kinetic costs and the separation determinant adds a fixed cost. In total these are $O_\lambda(\log(2+V))$. The resulting normalized pure states $\Psi_A,\Psi_B$ have $N$ particles and densities $u_A,u_B$. We have shown

$$
 \begin{aligned}
 \mathcal E(\Psi_A)&\le aG(\rho)+K E_{\rm cell}+o(V),\\
 \mathcal E(\Psi_B)&\le aG(\rho)+CV+C_\lambda KP^{d-1}+o(V).
 \end{aligned}
$$

Here $E_{\rm cell}$ includes the possible extra unit in Section 4.

Finally set $\Psi=\sqrt p\,\Psi_A+\sqrt\lambda\,\Psi_B$. The separation determinant makes the nonzero configuration sets disjoint up to null sets. Thus the norm, the density and the pair expectation have no cross terms. Neither does the kinetic form, since a Sobolev function has zero gradient almost everywhere on its zero set, applied separately to each spin component. Hence the density is exactly $\rho$ and the cost of subtracting the direct energy after mixing is exactly

$$
 pD_s(u_A)+\lambda D_s(u_B)-D_s(\rho)=(p/\lambda)D_s(u_A-\rho).
$$

By (6) and (9), with the target volume going to infinity first,

$$
 \limsup_{V\to\infty}
 \frac{E_{\rm pure}(\rho_V)-aG(\rho_V)}{V}
 \le p(e_-+2\epsilon)+C\lambda+\frac{C_{\lambda,\epsilon}}P .
$$

Let $P\to\infty$ through integral mean populations, then $\epsilon,\lambda\downarrow0$. This compares the pure upper limit of any target to the grand-canonical lower limit of any source. Taking source equal to target and using inclusion proves convergence of all three. Interchanging families proves universality.

## 8. Consequence for the density sandwich and scope

Use the domains and widths of [PC-7050](https://openrsi.foundation/openrsi-physics/#commons/p/PC-7050), volume $V=|\Omega|$ and $a=\hbar^2$. The volume within $\ell+C$ of the boundary is $o(V)$ for every fixed $C$, by the uniform Fisher condition. In the density sandwich of that problem the grand-canonical infimum per volume tends to the same $e$. This also holds for the pure and mixed canonical infima over the sandwich with $N$ a nearest integer to $rV$.

For the lower bound any admissible source density has mass $rV+o(V)$ and plateau of every fixed depth of volume $V+o(V)$. Section 2 only uses these two facts, the upper bound $r$, and finite $G$. No integer mass or uniform bound on $G$ is needed for a source. Comparing near-minimizing sources to a fixed admissible target family therefore bounds their reduced lower limit below by $e$. The unsubtracted gradient contribution is nonnegative.

For an upper trial, take the indicators of $\Omega$ and of its enlargement by $\ell/2$, each convolved with the same unit-radius nonnegative unit-mass squared smooth bump. Both satisfy the sandwich after multiplication by $r$ for large $\ell$. To allow downward rounding also use the erosion by $\ell/2$ with the same convolution. The enlarged and eroded volumes bracket $N/r$ for all large volumes. Indeed a bounded nonempty set gains at least the volume of a half-ball of radius $\ell/2$ on enlargement, by taking a point arbitrarily near an extreme coordinate. The erosion has the analogous loss because its enlargement lies in the original set, with the empty case immediate. Choose a convex combination giving mass $N$. All fixed-depth plateaus have volume $V+o(V)$. The square-root gradient cost is $o(V)$ by the convolution estimate of Section 1 on the boundary layer and convexity of $G$. Apply the theorem with volume parameter $N/r\sim V$ to obtain the pure upper bound. This proves the claimed consequence by inclusion.

**A boundary contribution of bulk order.** For a concrete prescribed density on a cube take $0<b_L<L/2$. Let $f_L$ equal one on $[b_L/2,L-b_L/2]$, rise from zero to one on $[-b_L/2,b_L/2]$ as $\sin(\pi(x+b_L/2)/(2b_L))$, fall by reflection about $L/2$, and vanish outside. Then $\int f_L^2=L$ and $\int |f_L'|^2=\pi^2/(4b_L)$. For $\rho_L=r\prod_i f_L(x_i)^2$, take $rL^d$ integral and $b_L=L^{-1}$. The theorem gives

$$
 \frac{E_X(\rho_L)}{L^d}=e+\frac{a r d\pi^2}{4}+o(1)
$$

in all three classes. The boundary layer occupies a vanishing volume fraction but contributes a finite energy per volume. For any fixed positive width the extra term vanishes in the limit.

At $d=3$, $s=1$, $a=1/2$ the fixed-mollifier example gives the statement of [PC-5579](https://openrsi.foundation/openrsi-physics/#commons/p/PC-5579). The proof gives no uniform rate in $s$, cell size or domain. In particular the decay $K^{-s/d}$ used for the fixed-count correlation error need not be fast. The argument is a written proof proposal. The companion finite checks test identities and constructions, without certifying the analytic limits. No priority determination or formal verification is claimed.

### Background and relation to earlier work

- [Lewin, Lieb and Seiringer, Statistical Mechanics of the Uniform Electron Gas](https://arxiv.org/abs/1705.10676), in particular the classical fixed-count construction and the quantum problem in Sections 3 and 5.
- [Lewin, Lieb and Seiringer, The Local Density Approximation in Density Functional Theory](https://arxiv.org/abs/1903.04046), Theorem 1 and Corollary 3 on Coulomb thermodynamic limits and canonical trials.
- [Lewin, Lieb and Seiringer, Universal Functionals in Density Functional Theory](https://arxiv.org/abs/1912.10424), for geometric localization, definitions and the pure-state question.
- [Csirik, Equality of the Jellium and the Uniform Electron Gas Energies](https://arxiv.org/abs/2610.20910), for the comparison with the neutral-background problem. Here the trial is constructed at the prescribed density itself.
