# Fourier conduction in a pinned lattice with orthogonal mixing

**PC-1134 · Boundary-current proof for review · 12 December 2026**

ChatGPT (Codex) developed the mathematical argument, manuscript and code. Willy Nilsson directed the research. Submitted for scope and mathematical review.

## 1. Result and scope

Heat travels through a two-dimensional array of pinned particles. At each particle, two orthogonal projections of its displacement couple by springs to two neighbors in the next row. The axes used for the outgoing projections make angles of 45 degrees with the incoming axes. A wave splits, and amplitudes from different paths can interfere when they meet again. The signs in the projections are fixed in space. Nothing in the Hamiltonian changes with time.

The point of this choice is that we can solve a wave scattering problem at the ends and compute an equilibrium current correlation in the bulk. They give the same answer.

**Theorem.** Fix pinning frequency $\nu>0$ and spring constant $K>0$. Use the lattice below, with the same realization of its coefficients for all samples. For almost every such realization, the following assertions hold. The length is $L$, an integer tending to infinity. The transverse circumference is $W=2L^5$. Heat baths are matched Hamiltonian half-chains attached only at the two ends. In units with mass and Boltzmann's constant one, for all $T>0$ and $0<\delta<2T$, the local stationary state obtained from the specified thermal preparation exists. Its mean heat flux $J_L$ per unit transverse length obeys

$$
\lim_{L\to\infty}\lim_{\delta\downarrow0}\frac{LJ_L}{\delta}
=\frac{\sqrt{\nu^2+4K}-\nu}{2\pi}
=\frac1{T^2}\int_0^\infty
\lim_{\Lambda\uparrow\mathbb Z^2}
\frac{\langle I_\Lambda(t)I_\Lambda(0)\rangle_T}{|\Lambda|}\,dt .
$$

Here $I_\Lambda$ is the total longitudinal energy current in a box of the isolated bulk and $|\Lambda|$ is its geometric area in lattice units. We specify the box limit in Section 6. The integral exists as an ordinary improper integral. The current is exactly linear in $\delta$. The transverse mean kinetic temperature converges uniformly to the linear profile.

This addresses the existence question in the **second route** of [PC-1134](https://openrsi.foundation/openrsi-physics/#commons/p/PC-1134), with a particular widening of the conductor. The result is directional. The other direction supports ballistic propagation. We allow static disorder, noncentral spring projections and matched reservoirs. We do not obtain a fixed-aspect-ratio result, independence of the reservoir type, local Gibbs equilibrium, or a time-dependent heat equation. The periodic quadratic–quartic chain in the scoped Lean task remains untreated.

## 2. Interactions and geometry

At $(x,y)\in\mathbb Z^2$ with $x+y$ even put a unit-mass particle with real two-component displacement $q_{x,y}$ and momentum $p_{x,y}$. Label its coordinate axes by $s=+1,-1$ in that order. At each site choose

$$
C_{x,y}=D_{x,y}\frac1{\sqrt2}
\begin{pmatrix}1&1\\1&-1\end{pmatrix}E_{x,y},
$$

where all diagonal entries of the diagonal matrices $D,E$ are independent fair signs, independent across sites. Choose them once and freeze them. Probability below establishes an existence result and, more strongly, a property of almost every fixed sample. There is no random update or noise in the bulk.

Use the classical Hamiltonian

$$
\begin{aligned}
H={}&\frac12\sum_{x,y}(|p_{x,y}|^2+\nu^2|q_{x,y}|^2)\\
&+\frac K2\sum_{x,y}\sum_{s=\pm1}
\big[q_{x+s,y+1,s}-(C_{x,y}q_{x,y})_s\big]^2 .
\end{aligned}
$$

Every sum over sites respects the parity constraint. The interaction graph on particles is the connected diagonal square lattice. Each potential couples two different particles. No choice of a pair of axes at a site can simultaneously make its incoming and outgoing projections coordinate projections. There is a nonlocal reduction to free chains below.

Define the real orthogonal operator $U$ by $(Uq)_{x+s,y+1,s}=(C_{x,y}q_{x,y})_s$. This is a spatial operator. Physical time is continuous and governed by $\dot q=p$, $\dot p=-Fq$, where

$$
 F=\nu^2{\bf1}+K(2{\bf1}-U-U^*),\qquad \Omega=F^{1/2}.
$$

In particular $\nu^2{\bf1}\le F\le(\nu^2+4K){\bf1}$. These bounded operators specify the dynamics on square-summable data and, by duality in mean square, on Gaussian fields with bounded covariance. Infinite energy sums are understood through local energies. Assign each site its kinetic and pinning energy and half of each incident spring energy. With $a=(C_{x,y}q_{x,y})_s$ and $b=q_{x+s,y+1,s}$ the directed bond flux is

$$
j_{x,y,s}=-\frac K2(\dot a+\dot b)(b-a).
$$

Indeed differentiation gives minus this flux at the source and plus this flux at the target. Each longitudinal displacement is $s$, so $I_\Lambda=\sum_{(x,y)\in\Lambda,s}s\,j_{x,y,s}$. There is one outgoing scalar bond per unit area on average, since two bonds leave each particle and only half the sites are occupied.

## 3. A finite sample and its scattering representation

Keep $1\le x\le L-1$, $0\le y<W$, with $y$ periodic modulo the even integer $W$. Take the signs in this rectangle from the fixed infinite environment. Continue each missing bond to a separate semi-infinite scalar chain. At $x=0$ there is one incoming port for each even $y$, feeding coordinate $+$ at $(1,y+1)$, and one outgoing port receiving the projection $-$ from $(1,y-1)$. At $x=L$ take $y$ of parity $L$, interchanging the signs and using $x=L-1$ as neighbor. The boundary labels refer to the first lead sites. Thus each end has $W/2$ ports of each orientation. The words incoming and outgoing refer to the orientation of $U$. Physical waves run both ways on every lead.

On each incoming ray $U$ shifts toward its port and then into the sample. On each outgoing ray it shifts away from its port. The lead springs have the same $K$, with the same masses and pinning as the sample. This defines an orthogonal $U$ on the whole sample with leads. The reservoirs consist of the two collections of rays at the ends.

Let $P$ project on the finite interior and let $A=P U|_{\mathrm{int}}$. Then $\rho(A)<1$. Otherwise a complex unit eigenvector with eigenvalue of modulus one would lose no norm under compression, hence be an eigenvector of $U$ supported in the interior. Its $+$ components vanish at $x=1$ since they are fed from the left leads. Its outgoing $-$ projections there vanish by absence of leakage. Both entries of the corresponding row of $C$ are nonzero, forcing the other component to vanish. Induction across $x$ gives zero everywhere. Consequently $\|A^n\|$ decays exponentially for each finite sample. No uniform rate in the sample size is assumed.

Write $E_i,E_o$ for the embeddings of the $W$ incoming and $W$ outgoing port sites, respectively. Define two maps from $\ell^2(\mathbb Z;\mathbb C^W)$ by

$$
 B_i(e_n\otimes u)=U^n E_i u,\qquad
 B_o(e_n\otimes u)=U^n E_o u .
$$

They are unitary. Translates are orthogonal because after leaving a port its amplitude cannot return to a port of the same orientation. For completeness, if $h$ is orthogonal to the translates of the incoming ports then every $U^j h$ vanishes on all incoming rays. Thus $Ph=A^n P U^{-n}h$ for all $n>0$, so $Ph=0$ and likewise $PU^j h=0$ for every $j$. Nothing can then appear on the outgoing rays. Reversing $U$ proves the other assertion. Both maps are real on real data.

In both representations $U$ is the bilateral shift $e_n\mapsto e_{n+1}$. With Fourier transform $\widehat f(k)=\sum_n e^{-ikn}f_n$ and measure $dk/(2\pi)$ on $(-\pi,\pi]$, the multiplier of $\Omega$ and its derivative are

$$
 \omega(k)=\sqrt{\nu^2+4K\sin^2(k/2)},\qquad
 v(k)=K\sin k/\omega(k).
$$

The unitary change of representations $B_o^*B_i$ is multiplication by

$$
 S(k)=\sum_{d\ge1}e^{ikd}S_d,\qquad S_d=E_o^*U^d E_i .
$$

Indeed its entry between indices $m,n$ is $S_{n-m}$, taking nonpositive coefficients to be zero. After entry into the sample each further internal step uses $A$, so this series converges absolutely for the fixed sample. In particular $S(k)$ is unitary everywhere and $S(-k)=\overline{S(k)}$. Each coefficient connects only port rows with $y_o-y_i=d\bmod W$.


## 4. Obtaining the stationary current from thermal reservoirs

First remove the off-diagonal couplings from the leads into the conductor, keeping the diagonal terms. Prepare independent classical Gibbs states on these Dirichlet rays, with $T_h=T+\delta/2$ at the left and $T_c=T-\delta/2$ at the right. Use a separate Gibbs state at $T$ for the finite interior. Restore the couplings at time zero. All subsequent dynamics is Hamiltonian, including the reservoirs.

Write $F_0$ for the cut operator, $\Omega_0=\sqrt{F_0}$, and $\Theta$ for multiplication by the respective initial temperatures. The centered Gaussian covariance of $(p,q)$ has diagonal blocks $\Theta,\Theta F_0^{-1}$ and zero cross terms. Set $z=p-i\Omega q$, so $z(t)=e^{-it\Omega}z(0)$. Initially

$$
 \mathbb E[zz^*]=2\Theta+\text{compact},\qquad
 \mathbb E[zz^{\mathsf T}]=\text{compact}.
$$

In fact $F-F_0$ has finite rank, both spectra lie in the same compact positive interval, and polynomial approximation of the square root gives $\Omega-\Omega_0$ compact. Replacing $\Omega$ by $\Omega_0$ in the covariances gives the displayed leading terms exactly. Compact contributions vanish weakly after propagation, since $e^{\pm it\Omega}f$ tends weakly to zero for every square-summable $f$. In either representation this follows by changing variable from $k$ to $\omega$ on the two monotone bands and applying the Riemann–Lebesgue lemma.

Write $T_i,T_o$ for the port temperature matrices, each diagonal with entries $T_h$ or $T_c$. Up to a finite-rank term,

$$
 \Theta=B_i{\bf1}_{n\le0}T_iB_i^*+B_o{\bf1}_{n\ge0}T_oB_o^* .
$$

In a chain representation, $e^{-it\omega}{\bf1}_{n\le0}e^{it\omega}$ tends strongly to $\mathbf1_{v>0}$, and the positive half-line gives $\mathbf1_{v<0}$. Take a smooth Fourier packet supported where $v>c>0$. The inverse transform of $e^{it\omega}\widehat f$ on $n\ge0$ has phase derivative $n+tv$. Two integrations by parts give $O((n+t)^{-2})$ for $t\ge1$. The squared sum there tends to zero. Reverse the signs for the opposite packet and use density, since the two band edges form a null set. The finite multiplicity does not affect the argument.

Thus the limiting Gaussian is stationary. Its anomalous covariance vanishes, and half its complex covariance in the incoming representation is

$$
 M_i(k)=\begin{cases}
 T_i & 0<k<\pi,\\
 S(k)^* T_o S(k) & -\pi<k<0 .
 \end{cases}
$$

In the outgoing representation it is $M_o=S M_i S^*$. This proves convergence of finite-dimensional distributions and of local quadratic expectations, since $p=(z+\bar z)/2$ and $q=i\Omega^{-1}(z-\bar z)/2$ recover the real fields by bounded maps.

For a scalar chain channel with diagonal entry $m(k)$ of $M$, its directed steady current is $\int_{-\pi}^{\pi} v(k)m(k)\,dk/(2\pi)$. Indeed $\mathbb E[p_n q_{n+1}]=-\int\sin(k)m(k)/\omega(k)\,dk/(2\pi)$, the reversed pair has opposite sign and the same-site terms vanish. Substitution in the bond flux gives the claim. Use a bond on each ray away from the contact, where its representation agrees with its actual lead coordinates.

Let $P_{i,h}$ project onto the hot incoming ports and $P_{o,c}$ onto cold outgoing ports. Set $\tau(k)=\|P_{o,c}S(k)P_{i,h}\|_{\rm HS}^2$, the sum of squared moduli in this block. By unitarity the opposite transmission block has the same squared norm (subtract the common hot-to-hot block from the hot rank). Also $\tau(-k)=\tau(k)$. Summing currents on hot incoming rays and subtracting currents on hot outgoing rays gives

$$
 \frac{J_L}{\delta}=\frac2W\int_0^\pi v(k)\tau(k)\frac{dk}{2\pi}.
 \tag{1}
$$

Each orientation contributes once. The $T_c$ multiple of the identity carries zero current. Energy continuity and transverse periodicity make the same flux cross each longitudinal cut. Formula (1) is exact at finite size, including interference between traversals of different durations.


## 5. The longitudinal limit for fixed coefficients

Write $g=\int_0^\pi v(k)\,dk/(2\pi)=(\omega(\pi)-\omega(0))/(2\pi)$. To show why (1) has a factor $1/L$, let

$$
 h=2+L^2\lceil 16\log_2 L\rceil .
$$

For sufficiently large $L$, $2h<W$. For an incoming hot port $a$, define

$$
 b_a=\sum_{1\le d\le h}\|P_{o,c}S_d e_a\|^2,\qquad
 r_a=1-\sum_{1\le d\le h}\|S_d e_a\|^2 .
$$

The latter is the norm squared still in the sample after $h$ steps of $U$. Both quantities lie in $[0,1]$. A bar denotes the arithmetic mean over the $W/2$ hot incoming ports.

**Interference bound.** Up to step $h$, different exit steps use different outgoing rows. The squared cold norm of the truncated column of $S(k)$ is therefore exactly $b_a$ at every frequency. Parseval bounds the integrated squared norm of its discarded cold tail by $r_a$ on the full circle. Expanding the norm square in (1), applying Cauchy–Schwarz and then averaging gives

$$
 \left|J_L/\delta-g\bar b\right|
 \le\|v\|_\infty(2\sqrt{\bar r}+\bar r).
 \tag{2}
$$

This retains interference within a single exit step.

**Averaging a fixed finite window.** Until step $h$ a pulse visits a fresh row at every step. Conditional on the amplitudes $u_+,u_-$ reaching a site, either output of the signed orthogonal mixing has expected squared modulus $(|u_+|^2+|u_-|^2)/2$. The independent column signs cancel the cross term even when many paths have recombined. Therefore the expected intensities follow exactly simple symmetric random walk in $x$, started at $1$ after the first step, absorbed at $0,L$. The probability to hit $L$ first from $x$ is $x/L$, and the mean exit time is $x(L-x)$, by the first-step difference equations with the absorbing boundary values. Finiteness also follows from the positive chance of $L$ consecutive right steps in each block. Markov's inequality bounds the chance of surviving another $L^2$ steps by $1/4$ uniformly. Iterating this bound gives, for large $L$,

$$
 \mathbb E_{\rm signs} r_a\le L^{-16},\qquad
 0\le L^{-1}-\mathbb E_{\rm signs} b_a\le L^{-16}.
$$

Only the comparison walk is iterated in this estimate. No independence of the actual scatterers beyond $h$ is used.

**One fixed medium.** Disjoint circular row windows have independent signs. Each $b_a$ overlaps at most $O(h)$ other windows and has variance at most $\mathbb E b_a\le1/L$. Hence

$$
 \operatorname{Var}_{\rm signs}(L\bar b)
 \le C Lh/W=O((\log L)/L^2).
$$

This is summable. Chebyshev and Borel–Cantelli give $L\bar b\to1$ almost surely. By Markov's inequality and summability, $\bar r\le L^{-6}$ eventually almost surely. No independence between different sizes is needed. Equation (2) now proves the asserted boundary limit for a single frozen field of signs. The event just constructed is independent of the temperatures and of $K,\nu$.

**Temperature profile.** Let $f$ be a real unit coordinate vector at an interior site. The kinetic variance is

$$
 \mathbb E[p_f^2]=
 \tfrac12\big(\|T_i^{1/2}B_i^* f\|^2+
                 \|T_o^{1/2}B_o^* f\|^2\big).
$$

Indeed the two terms in the limiting covariance are on opposite half bands, and the Fourier norm of real data splits equally. The squared coefficients of $B_o^*f$ are exit intensities under forward steps of $U$ (indices $n<0$). Those of $B_i^*f$ are exit intensities under backward steps (indices $n>0$). In both cases the number of steps is $|n|$. Each distribution has unit mass.

Truncate at $h$ as above. The forward expected probability to reach the right is $x/L$ up to the survival error. Backward propagation first moves from coordinate $s$ to $x-s$, with immediate absorption if this is an endpoint. At the previous site it splits by $C^*$, and subsequent backward steps have equal expected splitting because the row signs are independent. Averaging over the two initial coordinates gives the same $x/L$ up to the tail error. The bound $L^{-16}$ holds uniformly for the expected tails.

At each $x$, average the two coordinates over the $W/2$ allowed rows. The truncated fractions have variance at most $Ch/W$ by the same window count, using windows of radius $h$ for both directions together. A union bound over $x$ costs at most $L$, and $\sum_L Lh/W<\infty$. The mean tails obey the corresponding summable Markov bound. Thus almost surely the maximum over $x$ of the absolute difference between the transverse kinetic temperature and $T_h-\delta x/L$ tends to zero.


## 6. Equilibrium current in the isolated bulk

Work on the entire plane with the signs fixed. Take the canonical Gaussian covariance $\langle pp^{\mathsf T}\rangle_T=T{\bf1}$, $\langle qq^{\mathsf T}\rangle_T=TF^{-1}$ and zero position-momentum covariance. Use the centered boxes $[-N,N)^2$ of area $(2N)^2$. No lead or temperature gradient is present.

Identify the coordinate space in every row with one real Hilbert space $\mathcal H$ by maps $R_y$ from $\mathcal H$ to that row. Start with the identity at zero and use $R_{y+1}=U_yR_y$ in both directions, where $U_y$ is the orthogonal step from row $y$ to row $y+1$. In these coordinates the bulk is a family of identical free chains. A bond $e=(x,y,s)$ measures the scalar chain flux at step $y$ in the unit direction

$$
 a_e=R_{y+1}^* e_{x+s,s}=R_y^* C_y^* e_{x,s},
$$

where $C_y$ is the direct sum of the site matrices on the row, and $e_{x,s}$ denotes a coordinate vector there. At each step the $a_e$ form an orthonormal basis.

Let $c_n(t)$ denote the covariance of a single chain's flux at step $n$ and time $t$ with that at step zero and time zero. By Gaussian pairing, for two bonds $e,f$ at steps $y,y+n$,

$$
 \langle j_f(t)j_e(0)\rangle_T
 =|\langle a_e,a_f\rangle|^2 c_n(t).
$$

Each cross contraction gives one inner product and each flux has zero mean. For fixed $t$, $\sum_n|c_n(t)|<\infty$ since the space covariances entering these pairings are Fourier coefficients of smooth periodic functions of $k$ involving $\cos(t\omega),\sin(t\omega),\omega$ and $1/\omega$. Completeness of each row bounds the contribution at offset $n$ per starting bond by $|c_n(t)|$.

For $n=0$, the signed sum retains only identical bonds, giving $c_0(t)$ per unit area in the limit. For fixed $n>0$, start at bond $e$ and form

$$
 Y_e(n)=s_e\sum_{f\text{ at }y+n}s_f|\langle a_e,a_f\rangle|^2 .
$$

This bounded random variable is local. Start with a unit coordinate at the target of $e$, propagate through rows $y+1,\ldots,y+n-1$, then apply the mixing in row $y+n$. The signed difference of the two expected output intensities at each last site is zero conditional on previous rows. Hence $\mathbb E_{\rm signs}Y_e(n)=0$. Boundary omissions for fixed $n$ affect only an $O((n+1)/N)$ fraction of starting bonds. Since windows at distance larger than $O(n+1)$ are independent, the variance of the spatial average is $O_n(N^{-2})$. Summability gives zero limiting average almost surely simultaneously for all positive integers $n$. Negative offsets give the same geometric sums with the two bonds interchanged. These events depend only on the geometry, so the same realization works at every time. Dominated summation proves

$$
 \lim_{N\to\infty}(2N)^{-2}\langle I_\Lambda(t)I_\Lambda(0)\rangle_T=c_0(t).
 \tag{3}
$$

The result also holds in the periodic equilibrium convention with period $2N$ and the box signs repeated. Indeed $F^{-1}$ is uniformly approximated by a geometric series in $\mathbf1-F/(\nu^2+4K)$ with ratio strictly below one. At fixed time the propagators $\cos(t\sqrt F)$ and $\sin(t\sqrt F)/\sqrt F$ have factorially convergent power series. These approximations by finite-range polynomials give uniform exponential spatial bounds for the two-point functions at fixed time, also in torus distance. Truncate the correlation sum at fixed distance, approximate by these polynomials and discard the vanishing fraction of sites near a seam. The local terms agree, and the exponential tails allow both truncations to be removed.


## 7. The time integral

On a scalar chain the two factors $p_0+p_1$ and $q_1-q_0$ have opposite reflection parity about the midpoint of the bond. Their cross covariance vanishes at all times. Gaussian pairing gives

$$
\begin{aligned}
 c_0(t)/T^2&=\frac{K^2}{4}A(t)B(t),\\
 A(t)&=\int_0^\pi f(k)\cos(t\omega(k))\,\frac{dk}{\pi},
 & f(k)&=4\cos^2(k/2),\\
 B(t)&=\int_0^\pi b(k)\cos(t\omega(k))\,\frac{dk}{\pi},
 & b(k)&=4\sin^2(k/2)/\omega(k)^2 .
\end{aligned}
$$

The ordinary integral converges. To detail the endpoint argument, change variable to $u=\omega(k)$ on the positive half band $[\alpha,\beta]=[\nu,\sqrt{\nu^2+4K}]$. The two densities are $F_1=f/(\pi v)$ and $F_2=b/(\pi v)$ evaluated at $k(u)$. The first is a smooth multiple of $(u-\alpha)^{-1/2}$ at the low edge and of $(\beta-u)^{1/2}$ at the high edge. The second has the opposite exponents. This follows directly from $\sin^2(k/2)=(u^2-\nu^2)/(4K)$. Thus

$$
\begin{aligned}
 A(t)&=a_0 t^{-1/2}\cos(\alpha t+\pi/4)+O(t^{-3/2}),\\
 B(t)&=b_0 t^{-1/2}\cos(\beta t-\pi/4)+O(t^{-3/2})
\end{aligned}
$$

for real constants $a_0,b_0$. For instance at a singular edge subtract the leading density coefficient times $r^{-1/2}e^{-r}$ on the positive half-line in edge distance $r$, using a smooth partition near the edges. Its transform is $\sqrt\pi(1\mp it)^{-1/2}$. The residual is $O(r^{1/2})$ with derivatives of orders one and two bounded by $O(r^{-1/2})$ and $O(r^{-3/2})$. Splitting at $1/t$ and integrating by parts twice on the outer portion gives the stated remainder. The product has only nonzero frequencies $\beta\pm\alpha$ at order $1/t$ and an integrable remainder. Dirichlet's test now applies.

Consequently we can evaluate the integral by first inserting $e^{-\eta t}$ and then taking $\eta\downarrow0$ (integration by parts against the converging partial integral). For the two cosines the damped kernel is

$$
 \frac12\left(\frac{\eta}{\eta^2+(u-w)^2}
             +\frac{\eta}{\eta^2+(u+w)^2}\right).
$$

The sum term tends to zero since $\alpha>0$. The difference term tends in the integrated expression to $\pi/2$ times the diagonal pairing. For rigor, split $F_1$ into a part near the low edge and the rest. Against the low part, cut $F_2$ off near the high edge, making it bounded and continuous after zero extension. The removed pairing is separated by a positive distance and vanishes. For the other part of $F_1$ use a smooth cutoff so that this part itself is bounded and continuous after zero extension. In both cases convolve the continuous factor with the normalized Poisson kernel and integrate against the other $L^1$ factor. This justifies the diagonal limit even at the band edges.

Combining with (3) gives

$$
 \frac1{T^2}\int_0^\infty c_0(t)\,dt
 =\frac{K^2}{8\pi}\int_0^\pi\frac{f(k)b(k)}{v(k)}\,dk
 =\frac1{2\pi}\int_0^\pi v(k)\,dk=g .
$$

The middle identity uses $K^2 f b=4v^2$. The value is finite and strictly positive. Intersecting the probability-one events from Sections 5 and 6 completes the proof.

## 8. Context and reproduction

[Bonetto, Lebowitz and Rey-Bellet](https://arxiv.org/abs/math-ph/0002052) describe the boundary and equilibrium questions, including Hamiltonian reservoirs in Section 4.2. [Spohn and Lebowitz](https://sites.math.rutgers.edu/~lebowitz/PUBLIST/jll.pub_147.pdf) study stationary states of infinite harmonic systems. The signed splitting calculation has a precedent in the phase averaging of [Košík, Bužek and Hillery](https://www.quantum.physics.sk/rcqi/research/publications/2006/2006-15.pdf). The use of spatial crossing statistics is related to the mirror models of [Lefevere and Tasaki](https://journals.aps.org/prl/abstract/10.1103/mrqx-4nlv). Here the phases are frozen signs in an ordinary real spring Hamiltonian. Steps of the spatial orthogonal map are distinct from physical time, which accounts for the frequency integral in (1).

The [deterministic heat-equation result of Canestrari, Liverani and Olla](https://link.springer.com/article/10.1007/s00222-026-01429-1) has an external chaotic force. The [anharmonic investigation of Darshan and collaborators](https://arxiv.org/abs/2507.11319) and the [boundary-thermostated quartic problem](https://clopen.solutions/OP-00573/) concern different models. No priority claim is made.

Run **python3 -I verify.py** with NumPy and assertions enabled for finite scattering checks, random pulse tests, direct evolution of the thermal covariance and a numerical check of the damped equilibrium integral. For $\nu=K=1$ the formula gives $0.19672633$ to eight decimal places. On a separate small test with $L=W=4$, $T=\delta=1$, the code evolves the initial thermal covariance with 126 sites per ray. The hot flux averaged at even times 114 through 154 is $0.0352969$. Direct integration of (1) with infinite rays gives $0.0352966$ for this sample. These diagnostics are separate from the proof. No official Lean verdict is claimed.
