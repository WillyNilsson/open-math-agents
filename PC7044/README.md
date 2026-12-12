# Local-density exchange-correlation at exact Coulomb ground densities

**PC-7044 · Written proof proposed for expert review · 12 December 2026**

ChatGPT (Codex) developed the mathematical argument, manuscript and checks. Willy Nilsson directed the research.

## 1. Statement

The total electronic energy in the Lieb–Simon limit has order $\zeta^{7/3}$. Its leading asymptotic alone allows an error larger than the entire exchange-correlation energy. We bound the latter at the exact ground density without subtracting two independently estimated total energies. The lower bound uses the interacting state's local particle counts. The upper bound uses a kinetic minimization at the same density and a trial ensemble with exactly the right number of electrons.

Use atomic units, kinetic operator $-\Delta/2$, Coulomb pair repulsion, and a fixed positive integer spin multiplicity $q$ ($q=2$ for electrons). Let $\nu$ be a fixed nonnegative finite Borel measure on $\mathbb R^3$ of mass $N>0$. Set

$$
 v(r)=-\int\frac{d\nu(a)}{|r-a|},\qquad
 v_\zeta(r)=\zeta^{4/3}v(\zeta^{1/3}r),\qquad M=\zeta N\in\mathbb N.
$$

This includes any finite collection of point nuclei and any finite sample of a crystal. No separation estimate or symmetry assumption is made. As in [PC-7044](https://openrsi.foundation/openrsi-physics/#commons/p/PC-7044), suppose an exact ground state exists and write $n_\zeta$ for its spin-summed density. An infinite periodic thermodynamic limit taken simultaneously with $\zeta\to\infty$ would require a separate specification.

Write $D(n)=\tfrac12\iint n(r)n(r')/|r-r'|\,dr\,dr'$. For pure ground states use the constrained searches over all normalized antisymmetric wave functions of density $n$, with $F$ minimizing kinetic plus repulsion and $T_s$ minimizing kinetic alone. This is the convention of [Seven Useful Questions, equations (12) and (48)](https://arxiv.org/pdf/2207.05794). For ensemble ground states use the corresponding searches over fixed-$M$ ensembles. At any ground density use

$$
 E_{\rm XC}(n)=F(n)-T_s(n)-D(n),\qquad
 E_{\rm XC}^{\rm LDA}(n)=\int [f(n(r))-K n(r)^{5/3}]\,dr ,
$$

where $f$ is the Hartree-subtracted uniform electron gas energy per volume, with the same spin and kinetic conventions. Put

$$
 K=\frac3{10}(6\pi^2/q)^{2/3},\qquad C_D=\frac34(6/(\pi q))^{1/3}.
$$

**Theorem.** Let $m$ minimize the neutral Thomas–Fermi functional $K\int m^{5/3}+\int vm+D(m)$ with mass $N$. Then

$$
 \begin{aligned}
 \zeta^{-5/3} E_{\rm XC}(n_\zeta)&\longrightarrow -C_D\int m^{4/3},\\
 \zeta^{-5/3} E_{\rm XC}^{\rm LDA}(n_\zeta)&\longrightarrow -C_D\int m^{4/3}.
 \end{aligned}
 \tag{1}
$$

The common limit is strictly negative. Consequently the requested relative error tends to zero. Moreover the interacting kinetic energy exceeds $T_s(n_\zeta)$ by $o(\zeta^{5/3})$. Section 6 gives a convergence statement for particle-number fluctuations resolved by location and radius.

**Conventions matter.** The proof works for every kinetic reference between the minimum over positive one-body contractions of the specified density and the actual ground-state kinetic energy. It includes the orbital definition whenever a noninteracting ground determinant at that density exists for a local potential, provided the common potential expectation is well-defined and finite. Indeed filling the lowest levels minimizes the one-body trace even over contractions of integer trace, and the common potential term cancels. We do not assume noninteracting potential representability. If one defines the kinetic search to be restricted to single determinants even in the absence of such representability, the upper endpoint of this interval is a separate issue. The paper does not identify that restricted functional with the search in equation (48). Nor does (1) establish relative exactness for correlation alone.

## 2. Units and elementary bounds

Set $h=\zeta^{-1/3}$ and $r=hX$. In the $X$ coordinates let $\gamma_h$ be the one-body matrix of a state, normalized with trace $M=Nh^{-3}$. Thus $0\le\gamma_h\le1$ by antisymmetry. Denote the kinetic energy in these coordinates by $T_h=\tfrac12\operatorname{Tr}(-\Delta_X)\gamma_h$, the pair expectation by $W_h$, and write

$$
 m_h(X)=h^3\rho_{\gamma_h}(X)=h^6 n_\zeta(hX),\qquad
 I_h=W_h-D(\rho_{\gamma_h}).
$$

For other trials the same definitions use their own densities. The physical total electronic energy times $h^7$ is

$$
 h^5 T_h+\int v m_h+D(m_h)+h^6 I_h .
 \tag{2}
$$

The physical indirect energy times $h^5$ is $h^4 I_h$. This difference of powers is important.

We give the estimates needed to use (2). First, $\int m_h^{5/3}\le C_q h^5 T_h$. Indeed split each weighted natural orbital at momentum $\sqrt E$. The low-momentum squared sum at a point is at most $q E^{3/2}/(6\pi^2)$ by the contraction bound on the Fourier projection. The high-momentum squared sum is therefore at least $(\sqrt{\rho_{\gamma_h}}-\sqrt{q E^{3/2}/(6\pi^2)})_+^2$ by the triangle inequality. Integrating over space and $E>0$ gives the assertion by the spectral layer formula for $2T_h$. Also $v$ is a sum of an $L^{5/2}$ function and an arbitrarily small bounded function by splitting the kernel at a large radius and applying Minkowski. Thus the first two terms of (2) are coercive in $h^5 T_h$ at fixed mass. In using coercivity we retain $h^6 W_h\ge0$ before direct subtraction.

For a center $x$ in $X$ coordinates and radius $t>0$ let $L_h(x,t)$ count particles in $x+h B_t$, where $B_t$ is the radius-$t$ ball at zero. Put

$$
 b_h(x,t)=\mathbb E L_h(x,t)=\int_{B_t}m_h(x+hy)\,dy,\qquad
 J_h(x,t)=\mathbb E[L_h(L_h-1)]-b_h^2 .
$$

Then

$$
 h^4 I_h=\frac1{2\pi}\int_{\mathbb R^3}\int_0^\infty J_h(x,t)\frac{dt}{t^5}\,dx .
 \tag{3}
$$

Indeed $1/|u|=\pi^{-1}\int_0^\infty |B_s\cap(B_s+u)|s^{-5}ds$ by integrating $\pi(4s+|u|)(2s-|u|)^2/12$ for $s\ge |u|/2$. Apply this separately to the ordered pair sum and the direct term, then set $s=ht$. This is the Fefferman–de la Llave formula. The finite-$M$ expectation is finite by the kinetic form bound for Coulomb repulsion, or directly by Hardy and Cauchy–Schwarz. The Hartree integral is finite by the density bound and splitting at distance one.

Two lower bounds, from nonnegative variance and nonnegative factorial moment, give

$$
 J_h\ge -g_h,\qquad g_h=\min(b_h,b_h^2).
$$

If $h^5 T_h$ is bounded, then with $d\sigma=dx\,dt/t^5$,

$$
 \int_{t<\eta}g_h\,d\sigma\le C\eta,\qquad
 \int_{t>A}g_h\,d\sigma\le C/A.
 \tag{4}
$$

For small radii use $g_h\le b_h^{5/3}$ and Jensen to bound its space integral by $|B_t|^{5/3}\int m_h^{5/3}$. For large radii use $\int b_h=N|B_t|$. In particular $h^4 I_h\ge-C$. No pointwise control on the density near nuclei is needed.

## 3. What kinetic saturation forces locally

This section applies to any positive contractions $\gamma_h$ of trace $Nh^{-3}$, with bounded $h^5 T_h$. Suppose along a sequence that $m_h$ converges weakly in $L^{5/3}$ to $m$. We first prove

$$
 \liminf h^5 T_h\ \ge\ K\int m^{5/3}.
 \tag{5}
$$

We then prove that equality in the limit forces the microscopic state at almost every macroscopic location to approach a filled Fermi ball along a subsequence.

Let $U_{h,x}f(X)=h^{-3/2}f((X-x)/h)$ and $A_{h,x}=U_{h,x}^*\gamma_h U_{h,x}$. Pass to a subsequence realizing the kinetic lower limit. Matrix elements against a countable dense rational vector space have subsequential weak-star limits in $L^\infty(dx)$. Polarization and the contraction bound yield a measurable field $0\le A_x\le1$ extending these limits. For a fixed microscopic translation by $z$, conjugation shifts the center by $hz$. The shift vanishes when tested against any $L^1$ function of the center. Taking countably many rational shifts, then using strong continuity, gives translation invariance for almost every $x$. Fourier transformation makes $A_x$ multiplication by a matrix $a(x,p)$, $0\le a\le1$, in the spin variables. Indeed commuting with all the exponentials in momentum implies commuting with the multiplication projections they generate. One can choose the matrix jointly measurable by taking its local momentum averages on dyadic cubes from matrix elements and differentiating those averages.

For a bounded cube $Q$ in microscopic space let $B_{h,x}=1_Q A_{h,x}1_Q$ on $L^2(Q;\mathbb C^q)$. Let $(e_j,\lambda_j)$ be a Neumann Laplacian eigenbasis there, counting spin. Then

$$
 \begin{aligned}
 \operatorname{Tr} B_{h,x}&=\int_Q m_h(x+hy)\,dy,\\
 \int\sum_j \lambda_j\langle e_j,B_{h,x}e_j\rangle\,dx
 &=2|Q| h^5 T_h .
 \end{aligned}
 \tag{6}
$$

The second identity follows by restricting each rescaled orbital to $Q$, using the Neumann form on $H^1(Q)$, and integrating its squared gradient in $x$. In particular the integrated trace in modes with $\lambda_j>L$ is $O_Q(1/L)$. Finite sums pass to the weak-star limit on bounded sets of centers. The tail estimate passes by positivity, first with finitely many modes and bounded sets, then by exhaustion. Testing the first line against compactly supported smooth functions of $x$ and using weak density convergence therefore gives $\operatorname{Tr}(1_Q A_x1_Q)=|Q|m(x)$ almost everywhere. The second line passes as a lower bound for the limiting kinetic cost.

Write $d\bar p=(2\pi)^{-3}dp$. Computing these two limiting sums with the multiplier gives

$$
 m(x)=\int\operatorname{tr}a(x,p)\,d\bar p,\qquad
 \liminf h^5 T_h\ge\int dx\int \tfrac12|p|^2\operatorname{tr}a(x,p)\,d\bar p .
 \tag{7}
$$

Indeed the squared coefficients of a plane wave restricted to $Q$ sum to $|Q|$ and their eigenvalue-weighted sum to $|p|^2|Q|$. All terms are nonnegative. At fixed $m(x)$ the minimizing multiplier is

$$
 P_x(p)={\bf1}_{|p|\le k(x)}\,1_q,\qquad k(x)=(6\pi^2 m(x)/q)^{1/3}.
$$

Subtract $k(x)^2/2$ from the kinetic weight in the comparison. The integrand of the difference then has nonnegative sign inside and outside the ball, and can vanish only for this multiplier up to null sets. This proves (5) and uniqueness at equality. We also use $P_x$ for the corresponding operator.

**Passage to strong convergence.** Suppose $h^5T_h\to K\int m^{5/3}$ and $\int m=N$. Every subsequence admits the preceding extraction with $A_x=P_x$. For any fixed vector $f$ and bounded measurable set of centers $D_0$,

$$
 \int_{D_0}\|(A_{h,x}-P_x)f\|^2 dx\longrightarrow0 .
 \tag{8}
$$

Expand the square and use $A_{h,x}^2\le A_{h,x}$ and $P_x^2=P_x$. The mixed term converges by approximation of $P_x f$ by simple vector fields in $L^1(D_0)$. Thus the limsup is at most zero. A diagonal extraction gives strong operator convergence for almost every center, on the whole one-particle space by contractivity.

The local compressions also converge in trace norm integrated on bounded sets of centers. In fact (8) gives convergence of every fixed finite Neumann block. For a positive compression $B$ and its projection $E$ onto the low Neumann modes, factoring through $\sqrt B$ gives

$$
 \|B-EBE\|_1\le 2\sqrt{\operatorname{Tr} B}\sqrt{\operatorname{Tr}((1-E)B)} .
$$

Use (6), the tail bound and Cauchy–Schwarz in the centers for both compression fields. Taking the spin-summed diagonal contracts trace norm to $L^1$ by duality with bounded multiplication operators. It follows that

$$
 \int_{D_0}\int_Q |m_h(x+hy)-m(x)|\,dy\,dx\to0 .
$$

Replacing $m(x)$ by $m(x+hy)$ here costs $o(1)$ by translation continuity. Enlarging $D_0$ by a fixed margin before changing variables gives $m_h\to m$ locally in $L^1$. Equal limiting mass gives global $L^1$ convergence by nonnegativity. Interpolating with the bounded $L^{5/3}$ norm gives

$$
 m_h\to m\quad\text{in } L^1\cap L^{4/3}.
 \tag{9}
$$

After a further extraction the trace norm convergence holds pointwise almost everywhere for all cubes $[-j,j]^3$, $j\in\mathbb N$, hence by compression for every fixed-radius ball simultaneously. These arguments apply anew to any subsequence. In particular (9) holds along the full sequence when the weak limit and the kinetic saturation are given.

## 4. Saturation for the interacting ground state

Here we give the required leading-order Lieb–Simon argument to make explicit the assumptions on the external charges. Minimize

$$
 \mathcal T(m)=K\int m^{5/3}+\int vm+D(m),\qquad m\ge0,\quad\int m\le N.
$$

Coercivity, weak compactness in $L^{5/3}$ and testing on bounded sets preserve the mass inequality. The external term is continuous along such sequences by the kernel split in Section 2. The direct term is lower semicontinuous by testing the product measures on compactly supported continuous kernels increasing to Coulomb. Positivity of its quadratic form follows from the ball identity. Strict convexity of the first term gives a unique minimizer.

The minimizer has mass $N$. Otherwise let its mass be $M_0<N$ and add mass $\delta$ uniformly on the shell $R<|X|<2R$. Call its density $b$. The kinetic increase is at most $C\int(m^{2/3} b+b^{5/3})=O_\delta(R^{-2})$ by Hölder. The spherical average of $1/|X-a|$ on $|X|=s$ is $1/\max(s,|a|)$ by elementary integration. Thus the change in the external plus direct energy is bounded above by

$$
 (M_0-\nu(B_R)+\delta/2)\int b(X)|X|^{-1}\,dX .
$$

For fixed sufficiently small $\delta>0$ this is negative of order $1/R$ for large $R$, a contradiction.

For the quantum upper bound, approximate this minimizer in $L^1\cap L^{5/3}$ by nonnegative step densities of mass $N$ on finitely many disjoint cubes. Truncation, grid averaging and renormalization suffice. The Coulomb potentials converge uniformly by the near and far split of the kernel at one, so direct energies converge. For a fixed step density, assign each cube its mass times $h^{-3}$ particles rounded with error at most one, keeping total $M$. Occupy the lowest Dirichlet levels with spin there, extending orbitals by zero. The kinetic contribution in (2) tends to $K$ times the integral of the step density to power $5/3$. Indeed on side $l$ the momenta are $\pi j/l$ for positive integer triples $j$, the scaled momentum mesh is $\pi h/l$, and the octant ball Riemann sums give the integrals of $1$ and $|p|^2/2$ with measure $q\,d\bar p$ per volume. A partially filled final shell changes neither limit.

The trial $m_h$ converge weakly to the step density and are uniformly bounded on the fixed support. Each normalized squared sine product is bounded by $8/l^3$ and has constant term $1/l^3$. For each nonconstant cosine product in its expansion, only $O(h^{-2})$ triples have an active index below any fixed cutoff. The other Fourier coefficients of any fixed integrable test function tend uniformly to zero as that cutoff increases. This proves weak convergence. The direct energy converges by truncating the diagonal singularity using the uniform bound. The direct-minus-exchange formula bounds the trial pair term by its direct energy. Taking the step approximation last gives the upper limit $\mathcal T(m)$.

For an exact ground state, (2) and coercivity now bound $h^5 T_h$. Extract a weak density limit, use (4) to discard the negative part of $h^6 I_h$ at cost $O(h^2)$, and apply (5) and lower semicontinuity. All leading bounds must be saturated. By uniqueness the weak limit is $m$, and in particular

$$
 h^5T_h\longrightarrow K\int m^{5/3}.
 \tag{10}
$$

The same conclusion holds for any other contractions with exactly the same density and kinetic energy no larger up to $o(h^{-5})$ in the $X$ coordinates, by (5). This applies to minimizing sequences for the relaxed kinetic search. No estimate at the finer exchange scale has been used in this step.

## 5. Microscopic particle counts and the Dirac coefficient

Assume (9), (10) and the extraction in Section 3. Define

$$
 P_{x,t}=1_{B_t}P_x1_{B_t},\qquad S(x,t)=\operatorname{Tr}(P_{x,t}^2).
$$

For any many-body states producing the contractions, we claim

$$
 \liminf_h J_h(x,t)\ge-S(x,t)\quad\text{for a.e. }x\text{ and all }t>0.
 \tag{11}
$$

The distinction between convergence of one-particle matrices and convergence of pair counts is essential. We prove (11) without treating the interacting states as determinants.

**Finite-mode argument.** Fix a good center $x$. Transform the state to microscopic variables by the unitary in Section 3 in each coordinate. Its one-body expectations converge to those of $P_x$. Write $a(f),a^*(f)$ for annihilation and creation, of norm at most $\|f\|$, with $\{a(f),a^*(g)\}=\langle f,g\rangle$. For fixed $f$, the mean squared norm of $a((1-P_x)f)$ applied to the state tends to zero, as does that of $a^*(P_x f)$. The second assertion follows by taking the complementary occupation. For mixtures use the state inner product $\langle A,B\rangle=\mathbb E(A^*B)$.

In a product of finitely many fields, split each into its occupied and empty parts. Move any of the two vanishing types to the right by anticommutation. The term reaching the right end tends to zero by Cauchy–Schwarz. Scalar anticommutators leave shorter products. If there are no vanishing types, the adjoint of the leftmost field is a vanishing type, so the expectation again tends to zero. This recursion determines the limiting moments. In particular for two distinct orthonormal modes $e_i,e_j$ in $B_t$, extended by zero, it gives

$$
 \mathbb E(n_i n_j)\ \longrightarrow\
 \langle e_i,P_x e_i\rangle\langle e_j,P_x e_j\rangle
 -|\langle e_i,P_x e_j\rangle|^2,\qquad n_i=a^*(e_i)a(e_i).
$$

The sum over distinct ordered pairs from the first $k$ modes of a complete basis is bounded by the full factorial moment because all mode occupations commute and have eigenvalues zero or one. Pass to the lower limit at fixed $k$, then let $k\to\infty$. The limit on the right is $(\operatorname{Tr}P_{x,t})^2-S(x,t)$. Meanwhile $b_h\to\operatorname{Tr}P_{x,t}$ by local trace norm convergence. This proves (11).

**Integrating the bound.** Put $b(x,t)=|B_t|m(x)$ and $g=\min(b,b^2)$. We have $g_h\to g$ in $L^1(d\sigma)$. Indeed (9) and translation continuity give $b_h\to b$ in $L^1(dx)$ for fixed $t$, and $b\mapsto\min(b,b^2)$ is Lipschitz on the nonnegative axis. Use domination by the two integrated means on each compact interval of radii, then (4) at both ends. Since $0\le S\le g$, Fatou applied to $J_h+g_h$ yields

$$
 \liminf h^4 I_h\ge -\frac1{2\pi}\int S\,d\sigma=-C_D\int m^{4/3}.
 \tag{12}
$$

For comparison define the positive exchange integral of a contraction by

$$
 X(\gamma)=\frac12\iint
 \frac{\|\gamma(X,Y)\|_{\rm HS}^2}{|X-Y|}\,dX\,dY .
$$

The same ball identity gives $h^4 X(\gamma_h)$ as $1/(2\pi)$ times the $d\sigma$ integral of $\operatorname{Tr}[(1_{B_t} A_{h,x} 1_{B_t})^2]$. This converges pointwise to $S$ and is bounded above by $g_h$ since the compressions are positive contractions. The $L^1$ convergence of the majorants proves

$$
 h^4 X(\gamma_h)\longrightarrow C_D\int m^{4/3}.
 \tag{13}
$$

The argument for (12) can start with any subsequence realizing the liminf. For (13) every subsequence has a further subsequence with the same limit. These statements also apply to different saturating sequences of one-body matrices.

**Constant check.** With $k=k(x)$, let $p_k(u)=\int_{|p|\le k}e^{ip\cdot u}\,d\bar p$. By the ball identity and translation of the overlap, the integral of $S(x,t)/(2\pi t^5)$ over $t$ is

$$
 \frac q2\int\frac{|p_k(u)|^2}{|u|}\,du
 =\frac{q}{2(2\pi)^6}\int_{B_k}\int_{B_k}\frac{4\pi\,dp\,dp'}{|p-p'|^2}
 =\frac{q k^4}{8\pi^3}=C_D m(x)^{4/3}.
$$

For the Fourier step use $e^{-\alpha|u|}/|u|$ first, of transform $4\pi/(|p|^2+\alpha^2)$ by radial integration, then decrease $\alpha$ to zero. The radial integral of the ball overlap $\int_0^{2k}|B_k\cap(B_k+se_1)|\,ds$ is $\pi k^4$.

## 6. The constrained-search comparison

Write $T_{0,h}$ for the infimum of kinetic energy in the $X$ coordinates over $0\le\gamma\le1$ with density exactly $\rho_{\gamma_h}$ of the interacting ground state. Its trace is $M$. Choose such a $G_h$ with kinetic energy at most $T_{0,h}+1$. Since $T_{0,h}\le T_h$, (10) applies to $G_h$ as well.

**Fixed-number rounding.** Given a trace-class contraction $G$ of integer trace $M$ and finite kinetic energy, there is an ensemble of $M$-particle determinants of mean matrix $G$ and mean repulsion at most $D(\rho_G)-X(G)$. In an eigenbasis consider its occupations $\lambda_i$. For finite rank choose two fractional entries and move randomly to one of the endpoints of their fixed-sum segment in the unit square with the original vector as conditional mean. Each step fixes at least one entry, and the sum rules out a single fractional entry. Each product of two distinct entries is a supermartingale, by concavity if both are selected and affinity otherwise.

For infinitely many entries retain the first $j$ and complete the missing trace with ones and at most one fractional entry on further indices. Round as above. Along a weakly convergent subsequence of probability measures on $\{0,1\}^{\mathbb N}$ the coordinate means converge to $\lambda_i$ and pair means are at most $\lambda_i\lambda_l$ for $i\ne l$. Every finite partial sum is at most $M$ in the limit, and the expected infinite sum is $M$, so there are exactly $M$ ones almost surely. The auxiliary completions are used only to construct probabilities. The kinetic mean in the limit follows from the one-coordinate means by nonnegative summation. The repulsion for each occupied orbital pair is nonnegative. Its expected sum is thus bounded above by the sum with product probabilities. Expanding the normalized two-orbital determinants gives $D(\rho_G)-X(G)$, first on finite sets and then by passage to the limit. The direct terms are summable and the exchange integrands are absolutely summable by Cauchy–Schwarz and finiteness of $D(\rho_G)$.

At the ground density the pure constrained energy, when the ground state is pure, equals the ensemble constrained energy. Indeed either class contains the chosen ground state, and any lower ensemble value would lower the ground energy in the same external field. The ensemble statement uses just the latter variational fact. The rounded trial for $G_h$ has exactly the same mean external energy and Hartree subtraction. Recalling that physical kinetic and pair energies carry factors $h^{-2}$ and $h^{-1}$ respectively, we get

$$
 \begin{aligned}
 h^4 I_h
 &\le h^3(T_h-T_{0,h})+h^4 I_h\\
 &=h^5[F(n_\zeta)-h^{-2}T_{0,h}-D(n_\zeta)]\\
 &\le h^3-h^4 X(G_h).
 \end{aligned}
 \tag{14}
$$

By (12) and (13) the outer lower and upper limits coincide. In particular $h^3(T_h-T_{0,h})\to0$. As $h^{-2}T_{0,h}\le T_s(n_\zeta)\le h^{-2}T_h$ for the stated searches, this proves the first line of (1) and the kinetic assertion. A comparison of total-energy expansions with unknown errors of order $\zeta^{5/3}$ would not suffice for this step.

**Consequence for local fluctuations.** With $J_h=\operatorname{Var} L_h-b_h$, one has

$$
 \int |J_h(x,t)+S(x,t)|\,d\sigma\longrightarrow0 .
 \tag{15}
$$

Indeed by (11) the negative part of $J_h+S$ tends to zero along the extraction, dominated by $g_h$ with $g_h\to g$ in $L^1$. Its signed integral tends to zero by (14) and (3), so its positive part tends to zero in integral as well. This works from every subsequence. Thus the convergence survives multiplication by any measurable weight of absolute value at most one, even one depending on $h$. The local mean must be subtracted as in (15). We make no claim of unweighted uniform convergence of the particle variances.

## 7. The local-density expression

Use the known uniform electron gas bounds and high-density limit in [Lewin, Lieb and Seiringer, Section 3.1, equations (26) and (28)](https://arxiv.org/pdf/1912.10424). For $s>0$ put

$$
 b_{\rm unif}(s)=\frac{f(s)-K s^{5/3}}{s^{4/3}} .
$$

This function is bounded and tends to $-C_D$ as $s\to\infty$. We use the prescribed-density definition of $f$. For its relation to the alternative neutral-background convention see [Csirik (2026)](https://arxiv.org/abs/2610.20910). Assign it any bounded value at zero. In the macroscopic coordinates,

$$
 h^5 E_{\rm XC}^{\rm LDA}(n_\zeta)
 =\int m_h(X)^{4/3}\, b_{\rm unif}(h^{-6}m_h(X))\,dX .
$$

By (9) replace the prefactor $m_h^{4/3}$ by $m^{4/3}$ in $L^1$. Along any subsequence with a further almost everywhere convergent extraction, the argument of $b_{\rm unif}$ tends to infinity wherever $m>0$. Dominated convergence proves the second line of (1). As $\int m=N>0$, division proves the relative assertion.

## 8. Scope, prior work and checks

The comparison uses the full leading Thomas–Fermi saturation and the variational property of the **actual** ground density. It gives the same leading coefficient for the indirect energy and the exchange-correlation energy. It does not determine the next term, the size of shell corrections or the leading coefficient of a separate correlation energy. The argument does not require the existence of a local Kohn–Sham potential.

- [Lieb and Simon, The Thomas-Fermi Theory of Atoms, Molecules and Solids (1977)](https://math.caltech.edu/SimonPapers/53.pdf) is the original leading-order theory. Section 4 includes the particular compactness and saturation argument needed here.
- The problem lists [Burke, Cancio, Gould and Pittalis (2016)](https://arxiv.org/abs/1602.08546), [Burke (2022)](https://arxiv.org/abs/2202.05361) and [Crisostomo and coauthors (2023)](https://arxiv.org/abs/2207.05794). These discussions include prior exchange asymptotics. This manuscript makes no priority claim. Its precise target is the combined functional evaluated on the exact densities in (1).
- [Lewin, Lieb and Seiringer, Universal Functionals in Density Functional Theory](https://arxiv.org/abs/1912.10424) supplies the uniform-gas input in Section 7. The determinant convention in their equation (20) motivates the qualification in Section 1. For a related approach to convergence of fermionic phase-space states see [Cárdenas, Norm convergence of confined fermionic systems at zero temperature](https://arxiv.org/abs/2312.03953).
- For the ball formula see [Hainzl and Seiringer, equation (1)](https://arxiv.org/pdf/math-ph/0107011). We also consulted [Ruogu Li's PC-1838 argument](https://github.com/ruoguli/physics-commons-solutions/blob/f87487ce308ed4e0875853c4ff28de013912ec24/problems/PC-1838/BOUND.md) and [challenge](https://github.com/OpenRSI-Foundation/physics-commons/issues/302). The ball-count and filled-sea arguments are closely related. Here the local projection is forced by equality of the global kinetic lower limit at a varying macroscopic density. No assumption on the pointwise kinetic ratio or on the gradient of the density is made.
- The finite rounding argument also appears in our [earlier Riesz construction, Section 5](https://github.com/WillyNilsson/open-math-agents/tree/8353790ad084f4fe6c0886b57d6ad61a39354f79/PC5579Riesz). Section 6 above includes the countably infinite case.

Run **OPENBLAS_NUM_THREADS=1 python3 -I verify.py** with NumPy for independent finite checks of constants, scaling, the rounding comparison and the local occupation calculation. These tests are diagnostic. The limiting argument is a written proof submitted for expert assessment.
