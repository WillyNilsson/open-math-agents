# Pure states at the prescribed density of the quantum uniform electron gas

**PC-5579 · Proposed full proof for mathematical review · 12 December 2026**

ChatGPT (Codex) developed the mathematical argument and wrote the manuscript. Willy Nilsson directed the research. The claim is submitted for independent review.

## Theorem and strategy

Let $\Omega\subset\mathbb R^3$ be open, convex, of volume one. Let $\chi\ge0$ be radial of compact support, $\int\chi=1$, $\sqrt\chi\in H^1$. Fix $r>0$ and positive integer spin multiplicity $q$. Put $V=L^3$, $\rho=r({\bf1}_{L\Omega}*\chi)$ and take $L\to\infty$ with $N=rV$ integral. For the Hamiltonian $-\frac12\sum_i\Delta_i+\sum_{i<j}|x_i-x_j|^{-1}$ and $D(u)=\frac12\iint u(x)u(y)|x-y|^{-1}dx\,dy$, we claim

$$
 \lim_{L\to\infty} V^{-1}\big(F_{\rm LL}[\rho]-D(\rho)\big)=f(r)
$$

where $F_{\rm LL}$ uses pure normalized antisymmetric $N$-particle wave functions and $f$ is the grand-canonical limit from [PC-5579](https://openrsi.foundation/openrsi-physics/#commons/p/PC-5579). Write $E(\Gamma)=T(\Gamma)+P(\Gamma)-D(\rho_\Gamma)$, with $P$ the expected pair energy. We use the known grand-canonical limit for the target and for cubes with any fixed admissible mollifier [1, Theorem 1], adjusting the kinetic coefficient by scaling. The lower bound is immediate by inclusion.

The upper bound uses two branches. The main branch fills most of the domain with disjoint copies of a cell ensemble. Its density has small gaps at the walls. A low-probability second branch exactly repairs the density. A neutral charge in each cell keeps the Coulomb cost small. We turn both ensembles into wave functions by encoding their labels in spatially separated one-electron regions. These electrons are part of the prescribed $N$. An additional fixed region makes the two branches orthogonal in every energy and density calculation.

Throughout, $C$ may change from line to line. Unless indicated it is independent of the cell size, smoothing width and branch probability. Limits in $L$ always keep the cell and branch parameters fixed. All wave functions are understood in the form domain.

## 1. Three elementary tools

**Coulomb cost.** If $\operatorname{div}F=u$ on $\mathbb R^3$ and $F\in L^2$, then $D(u)\le 2\pi\|F\|_2^2$ by Fourier transformation. For a mean-zero $u$ on a cube of side $P_0$, solve the Neumann Poisson problem there and extend the gradient by zero. The normal trace vanishes and Poincaré gives $\|F\|_2\le C P_0\|u\|_2$. Such fields on disjoint cubes have additive squared norms. We will also use this on fixed small cubes.

**A finite mixed state.** Suppose $0\le u\le B$, $\sqrt u\in H^1$, with compact support and integer mass $m$. There is a finite mixture of $m$-electron determinants of density $u$ in the mean, supported where $u$ is supported, with

$$
 E\le \int|\nabla\sqrt u|^2+C B^{2/3}m. \tag{1}
$$

The zero case uses vacuum. Take a smooth real square partition $\sum_j\varphi_j^2=1$ subordinate to translates of a cube of side $cB^{-1/3}$, of bounded multiplicity and $\sum_j|\nabla\varphi_j|^2\le C B^{2/3}$. Such a partition follows by translating a bump on a grid with half the support side and normalizing pointwise by the square root of the sum of squares. Put $v_j=\sqrt u\,\varphi_j$ in one spin component. Then $\gamma=\sum_j|v_j\rangle\langle v_j|$ has trace $m$ and is a contraction for small fixed $c$. Indeed each squared norm is at most $c^3$ and Cauchy–Schwarz on the supports costs at most the overlap multiplicity. Expanding the gradients bounds its kinetic energy by (1).

In an eigenbasis of $\gamma$, round occupations in $[0,1]$ to zeros and ones. At each step choose two fractional entries, preserve their sum, and randomly move to one of the endpoints of the allowed segment with the original vector as conditional mean. Each step fixes at least one entry. Each product of two distinct entries is a supermartingale by concavity on the chosen segment or affinity. The final determinants therefore have mean matrix $\gamma$ and pair energy bounded by the direct-minus-exchange expression for $\gamma$, since each occupied orbital pair contributes a nonnegative interaction. This proves (1). When $B$ is fixed and the support lies in a box of side $O(L)$, the rank is $O_B(V)$. By Carathéodory applied to the vector of occupation means and the single number giving the expected energy before Hartree subtraction, at most $\operatorname{rank}\gamma+2$ determinants are needed. This finite-rank variant of the mixed canonical bound in [1, Corollary 3] will keep the encoding small.

**Labels in physical space.** In an isolated region with smooth density $u=f^2$, $\int u=1$, we can use two orthogonal orbitals of the same density. They are $f$ and $f e^{2\pi i G(x_1)}$ with $G$ the cumulative distribution of the first coordinate of $u$. This follows by the probability integral transform. We use bounded compactly supported smooth profiles, so both orbitals have finite kinetic energy. With $m$ such disjoint sites one may label $2^{\lfloor m/3\rfloor}$ pure components by repeating each binary digit three times. Any two code words differ on at least three sites.

Wedge each normalized component, supported away from the sites, with the appropriate orbitals and sum with the square roots of the mixture probabilities. In the fixed particle sector this gives a normalized pure state. All cross terms for one- and two-body forms vanish. Indeed at least one changed orbital is untouched by a term acting on at most two particles, and its overlap vanishes. This argument also follows by expanding the normalized antisymmetrizations and integrating untouched coordinates, and applies to the kinetic form by differentiation in the active coordinate. Different components of the original mixture need not be orthogonal. Each site has the same density in all components, so its direct interactions with other sites and with the rest cancel the corresponding Hartree cross terms after averaging. Its own contribution to $E$ is at most its kinetic cost. This reasoning uses only disjoint spatial supports between regions, with zero extensions in $H^1$.

## 2. A cell of integral mean population

Choose $0<\lambda<1/4$ and write $p=1-\lambda$. Fix $0<\delta<1$ and later take $P_0$ arbitrarily large with $n=rP_0^3$ integral. Write $Q_a$ for a centered cube of side $a$. Use a smooth radial unit mollifier $\zeta_\delta$ of radius $\delta$ with square root in $H^1$, obtained by scaling a fixed squared bump. Put

$$
 b=P_0-4\delta,\qquad
 u_*=r(P_0/b)^3({\bf1}_{Q_b}*\zeta_\delta).
$$

It is supported at distance at least $\delta$ from the wall of $Q_{P_0}$, has mass $n$, and satisfies

$$
 0\le u_*\le r(1+C\delta/P_0),\qquad
 \int|\nabla\sqrt{u_*}|^2\le C P_0^2/\delta . \tag{2}
$$

The gradient vanishes off the transition layer and the pointwise squared bound $C/\delta^2$ follows by Cauchy–Schwarz applied to the convolution. There are grand-canonical states of this exact density with $E/P_0^3\le f(r)+o_{P_0}(1)$ for fixed $\delta$. To see this start at side $P_0$ and density $r{\bf1}_{Q_{P_0}}*\zeta_{\delta P_0/b}$. Theorem 1 of [1] permits this varying width. Contract space by $b/P_0$. Kinetic and indirect energy scale by $(P_0/b)^2$ and $P_0/b$ respectively, and each is $O(P_0^3)$ before scaling. For the latter bounds one can split $|x|^{-1}$ at Gaussian parameter one in its integral representation. The part from zero to one is bounded positive definite and contributes at least minus half its value at zero times the mass by nonnegativity of the density fluctuation quadratic form. The remainder is nonnegative integrable, so its indirect contribution is bounded below by minus a constant times mass at bounded density. This bounds the kinetic term of the near minimizers as claimed.

A more precise charge estimate than the cube Poincaré bound is needed. There is a field supported on the closed cell with
$$
 \operatorname{div}F_*=(u_*-r){\bf1}_{Q_{P_0}},\qquad
 \|F_*\|_2^2\le C\delta^2 P_0^3. \tag{3}
$$
Indeed, for each translation $y$ in the mollifier support, set $a_j(t)=(P_0/b){\bf1}_{[-b/2,b/2]+y_j}(t)$ on the corresponding full interval. The primitive of $a_j-1$ starting at the left endpoint vanishes at both ends and is bounded by $C\delta$. Telescope $\prod_j a_j-1=\sum_j(a_j-1)\prod_{i<j}a_i$. Use the primitive in component $j$ with the other factors unchanged, multiply by $r$, extend by zero, and average in $y$. This proves (3) without any regularity requirement on tangential jumps.

### Finite types with exact mean number

For fixed cell parameters choose a near minimizer above. Its sectorwise spectral decomposition is a countable mixture of pure states of definite particle number, all supported in the same inner region since the density vanishes elsewhere. We may replace this by a finite ensemble with **rational** probabilities, mean number exactly $n$, and mean density $u$ satisfying, for sufficiently large $P_0$ at fixed $\lambda,\delta$,

$$
 \begin{aligned}
 &u\le (1+\lambda/2)r,\qquad \int |\nabla\sqrt u|^2\le C P_0^2/\delta+1,\\
 &\operatorname{div}F=(u-r){\bf1}_{Q_{P_0}},\qquad
 \|F\|_2^2\le C\delta^2P_0^3,\qquad
 E_{\rm cell}/P_0^3\le f(r)+o_{P_0}(1).
 \end{aligned} \tag{4}
$$

Here $E_{\rm cell}$ subtracts $D(u)$ from the ensemble energy. To justify the replacement, reserve a fraction $\varepsilon$ by scaling all probabilities by $1-\varepsilon$. Truncate and round the retained probabilities down to rationals so the additional lost mass of probability and lost mean number are each at most $\varepsilon^2$. If the total lost probability and number are $a$ and $b'$ then $b'/a\to n$. Put probability $b'/(2n)$ on a fixed smooth $2n$-electron determinant supported strictly inside the same inner region, the remaining $a-b'/(2n)$ on vacuum. Both are nonnegative rationals for small $\varepsilon$. The added density is uniformly $O_{\rm cell}(\varepsilon)$, and the densities converge to $u_*$ in $L^1$ and $L^2$. Direct energy thus converges on the fixed bounded cell. The positive kinetic and pair sums have limsup at most the original sums.

For the gradient claim let $u_{\rm ret}$ be the retained density. It converges almost everywhere to $u_*$ along this construction. For each pure component of density $u_j$, $|\nabla\sqrt{u_j}|^2$ is bounded pointwise by its one-body gradient density, by differentiating the marginal and using Cauchy–Schwarz. The weighted sum of these bounds is integrable. The gradient of $\sqrt{u_{\rm ret}}$ converges almost everywhere to that of $\sqrt{u_*}$ by the norm derivative of the vector $(\sqrt{p_j u_j})_j$ in $\ell^2$, where $p_j$ are the original probabilities. Indeed the vector and its weak derivatives converge pointwise in $\ell^2$ by dominated summation for the retained weights. On the common zero set the gradients vanish almost everywhere. Dominated convergence applies to the squared norm gradients. Adding the auxiliary determinant increases the bound by at most its weighted square-root gradient energy, by subadditivity of this functional. Finally the charge difference $u-u_*$ has zero mean, so use the first tool with arbitrarily small $L^2$ error at fixed $P_0$. This proves (4), for example with an added energy tolerance of one per cell. The type denominator $D_0$ may be very large but stays fixed as $L\to\infty$.


## 3. Two exact branch densities

We construct densities $u_A,u_B$ with
$$
 p u_A+\lambda u_B=\rho,\qquad \int u_A=\int u_B=N. \tag{5}
$$
In the bulk we specify $u_A$ and set $u_B=(\rho-pu_A)/\lambda$. In a few reserved regions we prescribe one branch and obtain the other by the same identity.

Use a grid of side $P_0$. Reserve an interior block large enough for $O(\log V)$ small auxiliary sites, with a buffer of at least two grid layers on each side. This uses $O_{\lambda,P_0}(1+\log V)$ grid cubes, since the sites will have fixed size. Such a block fits inside the constant part of the density by the positive inradius of $\Omega$. Outside that block use all grid cubes at distance greater than $4\sqrt3 P_0+\operatorname{rad}(\operatorname{supp}\chi)$ inside $L\Omega$, dropping fewer than $D_0$ cubes so their number $K$ is divisible by $D_0$. Call them the main cells. Their union $U$ (take closed cells) has $KP_0^3/V\to1$. Convexity and the fixed parameters give a boundary volume of order $O_{P_0,\chi}(L^2)$, with constants also depending on $\Omega$. All cubes neighboring a main cell are in the constant-density region. On each main cell put a copy of $u$ from (4) in branch A. By (4), $r-pu\ge \lambda r/2$, so both branches have nonnegative density, and each has mass $n$ per cell.

**Exterior of the main cells.** Away from the reserved sites take $u_A=\rho$ except for the following wall correction. On the outside of $U$ first use $\rho\min(1,\operatorname{dist}(x,U)/\delta)^2$. In each exterior grid cube losing mass, return exactly that mass in a nonnegative smooth bump in its middle half. Such a cube lies entirely on the plateau. The loss is $O(r\delta P_0^2)$ per cube and the bump is bounded by $C r\delta/P_0$. For large $P_0$ this again leaves $\rho-pu_A\ge\lambda r/2$ in those cubes. Thus branch A's exterior portion extends by zero through the main cells with square root in $H^1$. The density of B joins continuously in the sense of traces, with value $r/\lambda$ at these interfaces. This exterior adjustment is neutral in every adjusted cube. There are only $o(V)$ of them at fixed parameters. On the original outer boundary the square-root gradient energy is $o(V)$, by the same convolution estimate as (2) and the fixed-width convex boundary layer.

**Reserved sites.** Choose
$m=3\lceil 4\log_2(2+V)\rceil$
one-electron label sites for each branch. Also use one two-electron separation site for A. All sites and their surrounding compensation regions are pairwise disjoint, well inside the reserved plateau away from wall corrections. Here are explicit instructions for a site of branch weight $\theta=p$ or $\lambda$ and population $k=1$ or $2$.

Choose a nonnegative smooth compactly supported cutoff $a\le1$ equal to one on a central cube, with $\int a^2=k\theta/r$, by scaling. Make the central cube contain more than half of the squared integral, using a sufficiently thin transition. The designated branch has density $(r/\theta)a^2$ on the site, then a vacant collar, then returns smoothly to $r$ using a squared sine ramp, say $\sin^2$ of a smooth angle from zero to $\pi/2$. The other branch density is determined by (5), and in particular vanishes on the central cube. Take the inner cutoff also as the cosine of a smooth angle so both square roots are regular. Make the collar large enough that the designated branch has a net deficit relative to constant density on this whole patch. Return the deficit by a smooth nonnegative bump in a further disjoint outer part of the same patch where both densities were $r$, with height less than $(r/\theta-r)/2$ by taking enough volume. Thus both branch modifications are neutral in each enclosing patch cube. All costs per patch are finite constants at fixed $\lambda$. Only the central supported profile $(r/\theta)a^2$ is the isolated site. The ramps and return bumps belong to the remaining density.

On the two-electron site choose a smooth real normalized orbital $g$ compactly supported in the central cube with $g\ge0$ and $g^2<r/p$ there. This is possible because the plateau has mass greater than one. Write $h=\sqrt{(r/p)a^2-g^2}$, so $\|h\|_2=1$. Give $h$ the phase $e^{2\pi i G(x_1)}$ using the first-coordinate cumulative distribution of $gh/\int gh$. The resulting orbital is orthogonal to $g$, belongs to $H^1$, and their determinant has exactly the desired density. Every configuration in its support up to a null set has at least one electron in the central cube. B has none there. A single such separation site suffices because the density and potential are multiplication forms and the kinetic form is local. For two $H^1$ functions with disjoint nonzero sets the gradient cross term vanishes, since a Sobolev function has zero gradient almost everywhere on its zero set. This applies componentwise including spin.

These choices prove (5). They give the following bounds with $P_0$ large enough and the limits in $V$ taken first. Here $u_{\rm ext}$ is the A density after removing the main cells and A's own isolated sites, and $u_{\rm rem}$ is the B density after removing B's own isolated sites.

$$
\begin{aligned}
 &\int u_{\rm ext}+\int|\nabla\sqrt{u_{\rm ext}}|^2=o(V),\qquad
 0\le u_{\rm ext}\le r/p,\\
 &0\le u_{\rm rem}\le r/\lambda,\qquad
 \lambda\int|\nabla\sqrt{u_{\rm rem}}|^2
 \le C\lambda^{-1}K(P_0^2/\delta+1)+o(V),\\
 &D(u_A-\rho)\le C\delta^2 V+o(V).
\end{aligned} \tag{6}
$$

For the second line differentiate $\sqrt{(r-pu)/\lambda}$ on main cells using the lower bound on $r-pu$ and the upper bound on $u$. Elsewhere the costs of adjusted cells and sites are subextensive. For the last line use (4) in main cells and the Neumann construction on exterior cubes and reserved patches. These charges are separately neutral, and the supporting cubes for the nonzero fields have disjoint interiors. No estimate that drops interactions between different charged regions is needed.

## 4. Fixed particle number in the main branch

In the $K$ main cells randomly permute a multiset of the pure types from (4), each with multiplicity $K$ times its rational probability. Wedge the corresponding wave functions. Each realization has exactly $Kn$ particles. Its averaged density on each cell is $u$. The mean internal contribution to the Hartree-subtracted energy, with subtraction taken after averaging, is $K E_{\rm cell}$.

For different cells $i,j$ the ordered type law is
$$
 \mathbb P(t_i=a,t_j=b)=p_a p_b+
 \frac{p_a p_b-{\bf1}_{a=b}p_a}{K-1}.
$$
Here $p_a$ denotes a type probability. Thus the remaining cross contribution is $o(V)$. Indeed at fixed cell parameters the type list is finite, all masses are bounded, and supports are separated by at least $2\delta$. Hence the Coulomb integral for any pair of types on cells at grid displacement $z\ne0$ is at most $C_{\rm cell}/(1+|z|)$. Summing this bound for $K$ other distinct grid points costs $O_{\rm cell}(K^{2/3})$ per cell by shell counting. The factor $1/(K-1)$ yields $O_{\rm cell}(K^{2/3})$ in total. By Carathéodory preserve the mean indicator of every type at each cell and the expected total energy, using at most $K$ times the number of types plus two assignments. This leaves both the density and energy unchanged.

For $u_{\rm ext}$ the mass is $N-Kn-m-2$, an integer. Apply (1) and take the independent wedge product with the main ensemble. The two supports are disjoint, so kinetic energies add and the cross expectation equals the cross Hartree energy by independence. For B apply (1) directly to $u_{\rm rem}$ of mass $N-m$. These mixtures have respectively $O(V^2)$ and $O(V)$ components at fixed parameters. Implicit constants may depend on the full finite list of types. For sufficiently large $V$ both lengths are less than $2^{\lfloor m/3\rfloor}$.

Use the label sites in Section 1 to turn these mixtures into two pure states and wedge A also with its separation determinant. The common separation determinant adds only a fixed cost after Hartree subtraction. The label sites cost $O_\lambda(\log V)$. The resulting states $\Psi_A,\Psi_B$ each have precisely $N$ electrons and densities $u_A,u_B$. We have
$$
\begin{aligned}
 E(\Psi_A)&\le K E_{\rm cell}+o(V),\\
 \lambda E(\Psi_B)&\le C\lambda^{1/3}V
   + C\lambda^{-1}K(P_0^2/\delta+1)+o(V).
\end{aligned}
$$

## 5. The final wave function

Set $\Psi=\sqrt p\,\Psi_A+\sqrt\lambda\,\Psi_B$. The separation site guarantees the disjointness needed in Section 3, so $\Psi$ is normalized, has density exactly $\rho$, and has the weighted average of the two unsubtracted energies. The price of subtracting the Hartree energy after mixing is exactly
$$
 pD(u_A)+\lambda D(u_B)-D(\rho)
 = (p/\lambda)D(u_A-\rho).
$$
Combining (4) and (6) and taking $V\to\infty$ gives
$$
 \limsup V^{-1}(F_{\rm LL}[\rho]-D(\rho))
 \le p\big(f(r)+o_{P_0}(1)\big)+C\lambda^{1/3}
 +\frac C\lambda\left(\frac1{P_0\delta}+\frac1{P_0^3}+\delta^2\right).
$$
Take $\delta=\lambda$, send $P_0\to\infty$ along integer mean populations at each fixed $\lambda$, then send $\lambda\downarrow0$. This gives the matching upper bound. The same limit holds by inclusion for the mixed canonical functional. The proof makes no claim of a uniform convergence rate or of a determinant achieving the interacting limit.

## Sources and dependence

1. [Lewin, Lieb and Seiringer, The Local Density Approximation in Density Functional Theory](https://arxiv.org/abs/1903.04046), Theorem 1 for the grand-canonical limit and Corollary 3 for related mixed-state estimates. Changing a coefficient of the kinetic energy from one to $c>0$ is equivalent under $x=cy$ to multiplying the unit-coefficient Hamiltonian by $1/c$ with density $c^3\rho(cy)$, which preserves the hypotheses.
2. [Lewin, Lieb and Seiringer, Universal Functionals in Density Functional Theory](https://arxiv.org/abs/1912.10424), Theorem 6, the ensuing canonical question and Lemma 26.
3. [Lewin, Lieb and Seiringer, Statistical Mechanics of the Uniform Electron Gas](https://arxiv.org/abs/1705.10676), in particular the classical fixed-count construction in Section 3 and the quantum problem in Section 5.
4. [Csirik, Equality of the Jellium and the Uniform Electron Gas Energies](https://arxiv.org/abs/2610.20910), especially the comparison of the two constraints and Lemma 4.5 on disjoint products. The equality for neutral-background Jellium is not used as a substitute for the prescribed-density trial.
