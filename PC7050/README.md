# A thermodynamic limit for the grand-canonical quantum Riesz gas

**PC-7050 · Proposed full proof for mathematical review · 12 December 2026**

ChatGPT (Codex) developed the mathematical argument and wrote the manuscript. Willy Nilsson directed the research. No independent certification or priority claim is implied.

## Statement

Fix $d\ge1$, $0<s<d$, $q\in\mathbb N$ positive, and $\hbar,\rho_0>0$. Write $v(x)=|x|^{-s}$ and use number-diagonal states on the fermionic Fock space over $L^2(\mathbb R^d;\mathbb C^q)$. For such a state $\Gamma$ with density $\rho$, put

$$
\mathcal E(\Gamma)=T(\Gamma)+I_v(\Gamma),\qquad
I_w(\Gamma)=P_w(\Gamma)-D_w(\rho).
$$

Here $T$ includes the coefficient $\hbar^2$ of the negative Laplacian, $P_w$ is the expectation of the sum over unordered pairs and $D_w(u)=\frac12\iint w(x-y)u(x)u(y)\,dx\,dy$.

**Theorem.** For any sequence in [PC-7050](https://openrsi.foundation/openrsi-physics/#commons/p/PC-7050), the following limit exists, is finite, and depends only on the fixed parameters.

$$
\lim_{L\to\infty}\frac1{|\Omega_L|}
\inf_{\rho_0{\bf1}_{\Omega_L^-}\le\rho_\Gamma\le\rho_0{\bf1}_{\Omega_L^+},
\ \sqrt{\rho_\Gamma}\in H^1}\mathcal E(\Gamma).
$$

In fact it suffices that the volumes $V_L=|\Omega_L|$ and widths $\ell_L$ tend to infinity and that every boundary layer of width $\ell_L+C$, for fixed $C>0$, has volume $o(V_L)$. This follows from the uniform Fisher condition and $\ell_L=o(V_L^{1/d})$.

The proof compares two independent sequences directly. We extract a smooth window from one almost minimizing state and put translated copies into the other domain. Averaging the window over several sizes controls the long-range energy, even when the Fourier transform of the Riesz potential increases under smoothing. The copies overlap in physical space. A one-particle isometry keeps the fermionic constraint and produces an exchange term with a favorable sign.

## 1. Energy estimates compatible with localization

Fix $p>s/2$. Split $v=W+U$ by setting

$$
 W(x)=\frac1{\Gamma(s/2)}
 \int_0^\infty t^{s/2-1}\min(1,t^{-p})e^{-t|x|^2}\,dt .
$$

Here $\Gamma(s/2)$ denotes Euler's gamma function. Then $W(0)<\infty$, and $U\ge0$ is integrable. Indeed only $t>1$ occurs in the difference and the Gaussian has spatial integral $(\pi/t)^{d/2}$. Write $W(x)=\int e^{ik\cdot x}K(k)\,dk$. Its nonnegative integrable spectral density is

$$
 K(k)=c_{d,s}\int_0^\infty
 t^{(s-d)/2-1}\min(1,t^{-p})e^{-|k|^2/(4t)}\,dt,\qquad
 c_{d,s}=(4\pi)^{-d/2}/\Gamma(s/2).
$$

Let $X$ be the point measure of the particle positions sampled from the diagonal of the state, including the random particle number. Write $M=\int\rho$, $S(k)=\mathbb E|\widehat X(k)-\widehat\rho(k)|^2$, with forward transform using $e^{-ik\cdot x}$. For a bounded supported density and finite energy the number has finite second moment. All particles are almost surely in a common bounded set and the repulsion there is bounded below by a positive constant for each pair. Expanding the square gives

$$
 I_W=\tfrac12\int K S-\tfrac12 W(0)M .
$$

The last term removes the diagonal. Thus whenever $0\le\rho\le\rho_0$,

$$
 \mathcal E\ge T+P_U+\tfrac12\int K S-C M,\qquad
 C=\tfrac12(W(0)+\rho_0\|U\|_1).
 \tag{1}
$$

For an upper trial take $u=\rho_0({\bf1}_{\Omega_L}*\zeta)$ for a fixed smooth unit-mass bump supported in the unit ball with $\sqrt\zeta\in H^1$. Cauchy–Schwarz gives $\int|\nabla\sqrt u|^2\le\rho_0 V_L\int|\nabla\sqrt\zeta|^2$. Sandwich the momentum-ball projector of constant spin-summed density $\rho_0$ between multipliers $\sqrt{u/\rho_0}$. This is a positive trace-class contraction with diagonal density $u$. Its gauge-invariant quasi-free state has $I_v\le0$ by the direct-minus-exchange formula. Integrating the kinetic energy of the windowed plane waves gives $T\le C'(V_L+\int|\nabla\sqrt u|^2)$. This is the construction of Lewin, Lieb and Seiringer, Lemma 5.3, with the momentum radius adjusted for $q,d,\rho_0$. Consequently almost minimizers within $o(V_L)$ of the infimum have $T+P_U+\int KS=O(V_L)$, uniformly along either sequence.

## 2. A dyadic multiplier estimate

Let $Q=(-1/2,1/2)^d$. Choose a real $0\le h\le1$ of compact support with $h\in H^1$, $g=h^2$ smooth, $\int g=1$ and $\sum_{j\in\mathbb Z^d}g(x-j)=1$ almost everywhere. For example take $g={\bf1}_Q*\zeta_\tau$ with a scaled bump as above. The gradient estimate from Section 1 applies. Put

$$
 f(x)=\int g(y)g(y+x)\,dy,\quad
 F(k)=(2\pi)^{-d}|\widehat g(k)|^2,\quad
 m=f(0)=\int g^2\le1 .
$$

Thus $0\le f\le m$, $F$ is nonnegative Schwartz with integral $m$, and $m\to1$ as $\tau\downarrow0$. Fix this profile for now. Write $F_R(k)=R^d F(Rk)$.

**Lemma.** For $R_j=R_0 2^j$, $R_0\ge1$, $0\le j<J$, one has for every $k\ne0$

$$
 J^{-1}\sum_{j=0}^{J-1} (F_{R_j}*K)(k)
 \le (m+C_g/J)K(k). \tag{2}
$$

**Proof.** Write $a=d-s\in(0,d)$ and $b=a+2p>d$. Substitution $t=r^2 u$ in the Gaussian integral gives $K(r)\asymp r^{-a}$ for $r\le1$ and $K(r)\asymp r^{-b}$ for $r\ge1$. For the lower estimates restrict $u$ to $[1,2]$. For the upper estimates use the two separate majorants $1$ and $(r^2u)^{-p}$. Differentiation of the original Gaussian in $r$ adds a factor $-r^2/(2t)$ for the logarithmic derivative, so the same majorants give $|rK'(r)|\le C K(r)$.

If $t_*=R|k|\le1$, using $K(x)\le C|x|^{-a}$ gives

$$
 (F_R*K)(k)\le C R^a \int F(z)|Rk-z|^{-a}dz\le C_g R^a .
$$

The ratio to $K(k)$ is at most $C_g t_*^a$. If $t_*\ge1$, integrate in $z$ against $F(z)$. On $|z|\le t_*/2$, the derivative bound on comparable radii gives $K(k-z/R)\le K(k)(1+C|z|/t_*)$. On the rest,
$K(k-z/R)/K(k)\le C t_*^b |Rk-z|^{-a}$ by $R\ge1$ and the two power bounds. Its integral against $F$ is $O_g(t_*^{-1})$ by rapid decay, splitting at $|Rk-z|=1$ to integrate the singularity. Hence the large-scale ratio is at most $m+C_g/t_*$. Both error series sum geometrically over the dyadic scales. This proves (2).

## 3. Extracting a window

For center $y$ and size $R$ set $h_y(x)=h((x-y)/R)$, $g_y=h_y^2$. Let $B_R(y)$ be the sum of the following three terms evaluated on the original state.

- The kinetic trace $\hbar^2\operatorname{Tr}(-\Delta)h_y\gamma h_y$, interpreted in quadratic form sense, with $\gamma$ the one-body matrix.
- The pair expectation with kernel $g_y(x)v(x-x')g_y(x')$.
- The subtraction $-D_v(g_y\rho)$.

These are precisely the energies of the state restricted through the one-body contraction $h_y$. One can implement the restriction by mapping a physical test function $u$ to $(h_y u,\sqrt{1-h_y^2}u)$ in a direct sum, with vacuum in the second component, then restricting the product state to those modes. Normal-ordered moments multiply by the corresponding factors of $h_y$. This also proves $B_R(y)\ge-C\int g_y\rho$ by (1).

Integrate in $dy/R^d$. The averaged kinetic term is $T+\hbar^2 M R^{-2}\int|\nabla h|^2$ by expansion, since the mixed term integrates to zero. The effective pair and direct kernel is $v(x) f(x/R)$. For $U$ its indirect energy is bounded above by

$$
 I_U+\tfrac12\rho_0 M\int U(x)(1-f(x/R))\,dx .
$$

Indeed the pair term can only decrease. The integral tends to $(1-m)\|U\|_1$. For $W$ the exact result is
$\tfrac12\int (F_R*K) S-\tfrac12 m W(0)M$.
This uses the original fluctuation spectrum and subtracts the diagonal of the **modified** kernel. It does not replace the localized particle fluctuations by a deterministic fraction of the original ones.

By (1) and (2), given $\epsilon>0$ we can first take $m$ close enough to one, next $R_0$ large enough, then $J$ large enough that on the almost minimizers, for all sufficiently large $L$,

$$
 \frac1J\sum_j \int B_{R_j}(y)\,\frac{dy}{R_j^d}
 \le \mathcal E(\Gamma_L)+\epsilon V_L . \tag{3}
$$

The errors are bounded by a constant times $M$ times $1-m$, the short-kernel convergence error and the kinetic localization cost, plus $C_g\int KS/(2J)$. No uniformity of profile constants as $m\uparrow1$ is used.

For each of these finitely many sizes, centers for which the whole window lies in $\Omega_L^-$ include the interior at depth $\ell_L+C_g'R_j$ and have volume $V_L+o(V_L)$ when restricted to that interior. Outside this interior, only a boundary layer of volume $o(V_L)$ can contribute. Its total possible negative contribution in (3) is $o(V_L)$ since $B_R(y)/R^d\ge-C\rho_0$. Take a subsequence realizing the first sequence's liminf $e$. Averaging now gives a single finite source state, a size $R$, and a center in the interior with

$$
 B_R(y)/R^d\le e+2\epsilon, \qquad
 \rho=\rho_0\quad\text{a.e. on the window}. \tag{4}
$$

## 4. Joining copies without a particle-number constraint

In the second domain use lattice centers $Rj$ lying inside that domain. Denote the translated window functions by $h_j$ and use a translated copy $\Gamma_j$ of the **original** source state for each center, moving $y$ to $Rj$. There are finitely many copies. The map on the physical one-particle space

$$
 u\longmapsto \big((h_j u)_j,\ (1-\sum_j h_j^2)^{1/2}u\big)
$$

is an isometry by the partition identity. Take independent number-diagonal states on the copies with vacuum on the last space. Restrict to the image of the isometry. Equivalently, factor the fermionic Fock space along that closed subspace and its orthogonal complement and take the partial trace. The resulting normal state is number-diagonal. In particular no derivative of the last multiplier enters its energy.

Its one-body matrix is $\sum_j A_j$, $A_j=h_j\gamma_jh_j$, and its density is $\rho_0\sum_j h_j^2$. This equals $\rho_0$ at depths greater than the fixed window radius and vanishes beyond that radius outside. It obeys the required inequalities for all large target domains and its square root belongs to $H^1$ by the Euclidean norm inequality for a finite vector of $H^1$ functions.

The energy is at most $\sum_j B_R(y)$. To verify the sign, expand the normal-ordered four fields in the direct sum. All four indices in the same copy give its weighted pair term. With two copies only the two number-balanced pairings survive. Direct terms cancel the cross Hartree terms, and the fermionic interchange gives for each $i<j$

$$
 -\operatorname{Re}\iint v(x-y)
 \operatorname{tr}_{\rm spin}[A_i(x,y)A_j(y,x)]\,dx\,dy\le0.
$$

Indeed in spectral decompositions of the positive $A_i,A_j$, the expression before the minus sign is a sum with nonnegative weights of Riesz quadratic forms of scalar orbital overlaps. Each Gaussian in the representation of $v$ is positive definite. Absolute convergence follows by Cauchy–Schwarz in the orbital sums, bounded by the Hartree integral of the total bounded, compactly supported density. Equivalently one can first truncate the Gaussian integral to a compact interval and then pass to the limit. The kinetic term adds exactly.

The number of centers times $R^d$ divided by target volume tends to one by comparing lattice cubes with the fixed-width boundary layer. Thus the second sequence's limsup is at most $e+2\epsilon$. Send $\epsilon$ to zero. Comparing a sequence to itself proves convergence and interchanging the sequences proves independence. This proves the theorem.

## Scope and sources

The argument uses grand-canonical states throughout. It does not assert an exact canonical analogue of the isometry. The all-dimensional step here is the dyadic comparison (2) together with the overlapping-copy upper trial.

- [Lewin, Lieb and Seiringer, Statistical Mechanics of the Uniform Electron Gas](https://arxiv.org/abs/1705.10676), introduction and Section 5, especially Theorem 5.1 and Lemma 5.3. The starting quantum theorem is for the three-dimensional Coulomb potential.
- [Cotar and Petrache, Next-order asymptotic expansion for N-marginal optimal transport with Coulomb and Riesz costs](https://arxiv.org/abs/1706.06008), Proposition 2.5 and main expansion, for the distinct classical problem.
- [Lewin, Lieb and Seiringer, The Local Density Approximation in Density Functional Theory](https://arxiv.org/abs/1903.04046), Theorem 1 and Section 4, for the Coulomb localization and overlap issues.
- [Lewin, Lieb and Seiringer, Universal Functionals in Density Functional Theory](https://arxiv.org/abs/1912.10424), Sections 3.1 and 5.4 and Appendix A, for definitions and background on geometric localization.
