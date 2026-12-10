# Deterministic thermal scrambling bounds and engineered exceptional-pair growth

**Research manuscript, amended after formalization review.** Original mathematical investigation and derivations: ChatGPT (identified in the source draft as GPT-6.2); continuation, Lean verification and internal adversarial review: ChatGPT (GPT-6 Astra Pro); project direction: Willy Nilsson. The finite matrix implication and selected scalar analytic consequences have separate Lean files. The Hamiltonian-to-matrix hypotheses and the complete physical counterexample are not yet formalized. This manuscript has not been accepted by Physics Commons or independently peer reviewed. Natural units $\hbar=k_B=1$. The physical temperature is $T=1/\beta>0$.

## Abstract

For a fixed-order Hamiltonian on a tensor product of finite-dimensional sites, we prove an exact static boundary sum rule for the half-density-regularized squared commutator. Its matrix of integrated responses has weighted spectral norm bounded solely by the interaction order, inverse temperature and local commutator norms. In particular its uniform average is $O(N^{-1})$ without randomness, ergodicity or real-time factorization. This gives the full thermal logarithmic first-crossing coefficient for the system-wide mean, a quadratic bound on the fraction of exceptionally early sources, and the thermal exponent bound for sufficiently widespread common exponential modes. In fact exact saturation with a nonvanishing inverse-$N$ prefactor over a diverging positive-time window is impossible for the bulk average. Conversely, an engineered spin-transfer chain embedded in an extensive complete-graph Hamiltonian admits a selected-pair exponential window with inverse-$N$ prefactor, diverging duration and an arbitrarily super-bound fixed exponent, followed by near-maximal pair response in logarithmic time. The latter is not evidence of chaotic or extensive scrambling. Two further comparison inequalities quantify the relationship between ordinary and regularized thermal commutators and the stability of rare thermal events. These results separate a precise collective theorem from the ambiguous qualitative premise of PC-3084.

## 1. Definitions and problem scope

Let $H=H^\dagger$ act on $\mathcal H=\bigotimes_{i=1}^N\mathcal H_i$. Say it is $k$-local if it is a sum of operators supported on at most $k$ sites. Set $\rho=e^{-\beta H}/Z$, $R=\rho^{1/2}$, $y=\rho^{1/4}$, $h=\beta/4$, $L=2h$, and $\Lambda=\pi/L=2\pi/\beta$. All Hilbert–Schmidt norms and traces are unnormalized. For commuting initially local probes write

$$C_{ij}(t)=\|y[B_i(t),B_j]y\|_2^2,\qquad B_i(t)=e^{itH}B_i e^{-itH}.$$

Take $B_i$ initially to be a Hermitian unitary on site $i$ (including coincident indices, for which it commutes with itself initially). Set $J_i=\|[H,B_i]\|$, $J=\max_iJ_i$, $E=\min_{c\in\mathbb R}\|H-cI\|$. Define the integrated matrix

$$M_{ij}=\int_{\mathbb R}\operatorname{sech}(\Lambda t)C_{ij}(t)\,dt.$$

The norm bound $C_{ij}\le 4$ follows from Schatten Hölder. No normalization by probe thermal expectation is made. PC-3084 asks about a specified pair of sites and a uniform positive-time exponential window whose length diverges and prefactor is $\Theta(1/N)$, using the Gibbs state of the Hamiltonian generating the dynamics. It additionally uses the qualitative phrase “genuine large-N early scrambling regime.” This paper gives a counterexample to the numerical window conditions and a theorem for a precisely specified collective observable. It does not assert that the qualitative premise is automatically met by the engineered construction. The official task package has now been inspected. Its formal definition of the growth window contains the quantitative conditions above and no separate requirement of chaotic or extensive operator spreading. It accepts a formal proof of either the universal bound or an admissible counterexample. Theorem D is therefore a candidate answer to the formal counterexample alternative, but its Hamiltonian construction and Gibbs correlator have not yet been connected to that target in Lean. No official target pass is claimed.

## 2. Theorem A: a static boundary sum rule

**Statement.** For any initially commuting pair of Hermitian involutions, put $R_i=B_i R B_i$ and $\mathcal D=[H,\cdot]$ as a self-adjoint superoperator on Hilbert–Schmidt space. Define

$$S_{ij}=\operatorname{Re}\operatorname{Tr}\bigl(R[B_j,[H,B_i]]R B_iB_j\bigr),\quad K_{ij}=\operatorname{Re}\langle R_i, f(\mathcal D)R_j\rangle,\quad f(\omega)=\omega\tanh(h\omega).$$

Then $K$ is real positive semidefinite, $S$ is real symmetric, and

$$\boxed{S_{ij}-K_{ij}=\frac{\pi}{2L^2}\int_{\mathbb R} C_{ij}(t)\frac{\cosh(\Lambda t)}{\sinh^2(\Lambda t)}\,dt.} \tag{1}$$

Consequently $W=S-K$ is entrywise nonnegative and

$$0\le M_{ij}\le \frac{\beta^2}{2\pi}W_{ij}. \tag{2}$$

**Proof reconstructed.** Let $A=B_i$, $B=B_j$. Define the real overlap $D(t)=\operatorname{Tr}(R B A(t)R A(t) B)=\operatorname{Tr}(R_i(t)R_j)$ and the holomorphic function $F(z)=\operatorname{Tr}(yA(z)yB yA(z)yB)$. On the upper boundary of the strip $|\operatorname{Im}z|\le h$, $A(t+ih)=yA(t)y^{-1}$, so $F(t+ih)=\operatorname{Tr}(R A(t) B R A(t)B)$, and the lower-edge value is its conjugate. Expansion of the commutator gives $C_{ij}(t)=2D(t)-2\operatorname{Re}F(t+ih)$.

Expand $D(t)=\sum_\omega c_\omega e^{it\omega}$ using energy differences. Its harmonic extension with the same values on both boundaries is

$$V(t,\eta)=\sum_\omega c_\omega e^{it\omega}\frac{\cosh(\omega\eta)}{\cosh(\omega h)}.$$

This is real, bounded on the closed strip, and harmonic. Therefore $V-\operatorname{Re}F$ has boundary values $b(t)=C_{ij}(t)/2$ on both edges. These are nonnegative, and $b(t)=O(t^2)$ at $0$ because the probes commute at zero. With strip coordinates $0<v<L$, the combined Poisson kernel for equal upper and lower boundary data is

$$P_v(t)=\frac{\sin(\pi v/L)\cosh(\pi t/L)}{L[\sinh^2(\pi t/L)+\sin^2(\pi v/L)]}.$$

It follows from the usual upper-half-plane kernel under the exponential conformal map. Dividing by $v$ and taking $v\downarrow0$ gives the inward boundary derivative $(\pi/L^2)\int b(t)\cosh(\Lambda t)/\sinh^2(\Lambda t)\,dt$. Dominated convergence holds because $b(t)=O(t^2)$ near zero and is bounded at infinity. Equal boundary data give the same inward derivative at the upper edge.

On the upper edge at $t=0$, the inward derivative of $V$ is $-\sum c_\omega\omega\tanh(h\omega)=-K_{ij}$ by the spectral decomposition of $\mathcal D$. Meanwhile differentiating $F$ at $ih$ gives

$$\partial_\eta\operatorname{Re}F(i\eta)|_{\eta=h}=-2\operatorname{Re}\operatorname{Tr}(R[H,A]B R AB)=S_{ij}.$$

The last equality follows by conjugating the trace, cyclically permuting the factors, and using $[A,B]=0$ and $[H,A]^\dagger=-[H,A]$. Thus the boundary derivative is $S_{ij}-K_{ij}$, proving (1). The positivity of $K$ follows from $f\ge0$: for real $x$, $x^TKx=\|f(\mathcal D)^{1/2}\sum_i x_iR_i\|_2^2\ge0$. Jacobi and $[B_i,B_j]=0$ give symmetry of $S$. Finally $\operatorname{sech}u\le\cosh u/\sinh^2u$ away from zero, proving (2). The formula also implies symmetry of the integrated response (or use $C_{ij}(t)=C_{ji}(-t)$). QED.

**Independent numerical check.** In an energy basis, each $[A(t),B]_{ab}$ is a finite sum $\sum_l d_l e^{i\omega_l t}$. Its coefficients sum to zero. The exact Fourier transform of the two kernels gives, for frequency difference $\nu$,

$$\int\operatorname{sech}(\Lambda t)e^{i\nu t}dt=\frac\pi\Lambda\operatorname{sech}\left(\frac{\pi\nu}{2\Lambda}\right),$$

$$\int(\cos(\nu t)-1)\frac{\cosh(\Lambda t)}{\sinh^2(\Lambda t)}dt=-\frac{\pi\nu}{\Lambda^2}\tanh\left(\frac{\pi\nu}{2\Lambda}\right).$$

The second follows by integration by parts using $-\Lambda^{-1}(\operatorname{csch}\Lambda t)'$ and the elementary sine transform of $\operatorname{csch}$. The singularity at zero cancels against $\cos(\nu t)-1$. `independent_audit.py` evaluates the dynamical Fourier coefficients directly rather than using the strip argument or earlier quadrature scripts. The transforms are also checked separately by scalar quadrature. Across 72 Hamiltonian-temperature cases, the largest boundary sum-rule discrepancy was $1.954\times10^{-14}$. This is an internal implementation cross-check, not an external proof assessment or certified arithmetic.

## 3. Theorem B: a deterministic response-matrix norm bound

**Statement.** For the above site-local family and fixed $k$,

$$\boxed{|x^TMz|\le\frac{k\beta^2}{\pi}\left(\sum_i J_i x_i^2\right)^{1/2}\left(\sum_jJ_j z_j^2\right)^{1/2}} \tag{3}$$

for all real $x,z$. In particular $\|M\|_{2\to2}\le k\beta^2J/\pi$. Also

$$\frac1{N^2}\sum_{ij}M_{ij}\le\frac{\beta^2}{2\pi}\min\left(\frac{4k^2E}{N^2},\frac{2k\overline J}{N}\right). \tag{4}$$

This uses no bound on the sum of absolute coupling strengths. The alternative with $E=O(N)$ needs no uniform bound on the individual $J_i$ for the averaged integral alone.

**Proof reconstructed.** In a simultaneous product eigenbasis $|q\rangle$ for the $B_i$, write $B_i|q\rangle=b_i(q)|q\rangle$, $b_i(q)=\pm1$. For real weights $x,z$ let $L_{x,q}=\sum_i x_i b_i(q)B_i$. Direct expansion gives the conditioned trace formula

$$x^TSz=-\sum_q\langle Rq|[L_{z,q},[L_{x,q},H]]|Rq\rangle.$$

Indeed the $(a,b)$ entry of the inner double commutator in $S_{ij}$ is $-(b_i(a)-b_i(b))(b_j(a)-b_j(b))H_{ab}$, and the final $B_iB_j$ contributes $b_i(q)b_j(q)$. Since $\sum_q\|R|q\rangle\|^2=1$, its magnitude is bounded by the maximum over $q$ of the indicated operator norm.

For a subset $P$, $G_{P,q}=\sum_{i\in P} b_i(q)B_i$ has the property that $e^{i\theta G_{P,q}}X e^{-i\theta G_{P,q}}$ is an operator-valued trigonometric polynomial of degree at most $2k$ whenever $X$ is $k$-local. Each term of $X$ has at most $k$ active sites, with local frequencies in $\{0,2,-2\}$. Scalar trigonometric Bernstein's inequality applied to each matrix element between unit vectors yields $\|[G_{P,q},X]\|\le2k\|X\|$ (the elementary Fourier coefficient bound also suffices for the scaling). Commuting with a sum of one-site operators preserves $k$-locality. Hence

$$\left|\sum_{i\in P,j\in Q}S_{ij}\right|\le2k\min\left(\sum_{i\in P}J_i,\sum_{j\in Q}J_j\right).$$

This holds for overlapping subsets, since the two on-site sums commute. Take $x\ge0$ and $P_s=\{i:x_i>s\}$. The layer-cake representation with nested sets gives

$$x^TSx\le2k\int_0^\infty\int_0^\infty\sum_{i\in P_s\cap P_t}J_i\,ds\,dt=2k\sum_iJ_ix_i^2.$$

Since $K\succeq0$, $x^TWx\le x^TSx$. Since $W$ is entrywise nonnegative, the same bound holds for $|x^TWx|$ for arbitrary real $x$ by replacing $x$ by $|x|$. If $J_i=0$ the corresponding response row and column vanish: the probe is stationary and commutes initially with all the others. On positive-$J_i$ indices, conjugate by $\operatorname{diag}(J_i)^{-1/2}$. The resulting symmetric matrix has norm at most $2k$. Equation (2), entrywise nonnegativity and the same absolute-value argument give (3). For (4), use either $x=z=(1/N)\mathbf1$ in the quadratic form, or apply the Bernstein lemma twice to $H-cI$ for the $4k^2E/N^2$ bound on the swap quadratic form. QED.

**Other local probes.** For the extensions in this paragraph, introduce the uniform all-probe constant $J_{\mathrm{all}}=\sup_{i,\|O_i\|\le1}\|[H,O_i]\|$, where $O_i$ is supported on site $i$. The original selected-probe $J_i$ and $J$ need not control a different probe. Every uniform bound in this paragraph uses $J_{\mathrm{all}}$. If sources and targets are different Hermitian involutions, independently choose one of the two at each site and average the uniform deterministic inequality. Each ordered off-diagonal pair has its desired choices with probability at least $1/4$. Entrywise positivity bounds the norm of the mixed-family matrix by four times the universal constant; the diagonal is discarded. Hermitian contractions are convex combinations of involutions by spectral decomposition, and the square of the norm is convex in each probe. Arbitrary contractions are sums of their Hermitian real and imaginary parts; using the squared-norm inequality for four summands gives at most a further factor 16. The exact constants above are for one involution family; the asymptotic statements and mixed-matrix norm are valid with these factors. Fixed-size disjoint block probes may be handled by treating a block as a site, with $\|[H,O_S]\|\le2|S|J_{\mathrm{all}}\|O_S\|$ by successive on-site Haar twirls of $H$. For example, selected probes $B_i=Z_i$ can have $J=0$ for $H=\sum_i Z_i$, while $X_i$ has a nonzero commutator, so the two constants cannot be conflated.

**Limitations.** The rowwise signed $K_{ij}$ is not nonnegative. For a fixed source $r$, averaging (1) over $Q=[N]\setminus\{r\}$ gives $I_{rQ}\le(\beta^2/2\pi)(2kJ_r/(N-1)-K_{rQ})$. PSD yields only an $O(N^{-1/2})$ row-average budget without further assumptions; a fixed negative covariance could in principle be more troublesome than the desired $O(N^{-1})$. The new Fourier audit finds an off-diagonal covariance as low as $-0.37165124$ in a four-site example. This refutes the simplistic entrywise positivity argument, not the desired asymptotic row estimate. We have no general proof of that stronger row estimate. Site transitivity makes all row averages equal (if probes transform covariantly), not all individual entries equal. Majorana probes that anticommute between sites do not meet the commuting hypothesis; no extension to unrestricted SYK is asserted.

## 4. Theorem C: consequences for exponential windows and first crossings

Let $C_{\rm av}$ be the mean over distinct ordered local source-target pairs. For $E=O(N)$ or bounded local norms, (4) and the probe extension give an $N$-independent $K_0$ with

$$\int \operatorname{sech}(\Lambda t)C_{\rm av}(t)dt\le K_0/N.\tag{5}$$

### 4.1 Critical-window refinement (new in this consolidation)

Suppose for $0\le s_N<t_N$, uniformly on $[s_N,t_N]$, $C_{\rm av}(u)=a_N e^{\lambda_N u}(1+o(1))$, $a_N\ge a_*/N>0$, and $\ell_N=t_N-s_N\to\infty$. The lower estimate and $\operatorname{sech}(\Lambda u)\ge e^{-\Lambda u}$ imply

$$\boxed{\int_{s_N}^{t_N}e^{(\lambda_N-\Lambda)u}\,du\le 2K_0/a_* .}\tag{6}$$

A fixed $\lambda>\Lambda$ is impossible. A fixed $\lambda=\Lambda$ is also impossible: the left side equals $\ell_N$. Thus **under exactly these bulk exponential-window and fixed-prefactor hypotheses, a fixed exponent must be strictly smaller than $\Lambda$**, not merely at most $\Lambda$. This is not a claim of a universal N-independent gap below $\Lambda$ for changing exponents or amplitudes.

For sufficiently large $N$ with $\ell_N>2K_0/a_*$, one has $\lambda_N<\Lambda$, and

$$\Lambda-\lambda_N\ge\frac{\log(a_*\ell_N/(2K_0))}{t_N}.\tag{7}$$

Indeed each integrand is at least $e^{-(\Lambda-\lambda_N)t_N}$. If both the window length and terminal time are proportional to $\log N$, (7) requires a deficit at least of order $\log\log N/\log N$. Alternatively, a critical-rate window requires $a_N\le2K_0/(N\ell_N)$ for a uniform relative approximation, rather than a fixed positive multiple of $1/N$. The same conclusions hold for a positive density of comparable pairs on a common window, with the density included in $a_*$.

More generally, for different ordered pairs with lower envelopes $C_{ij}(u)\ge a_{ij}e^{\lambda_{ij}u}$ on $[s_{ij},t_{ij}]\subset[0,\infty)$, form the nonnegative matrix with entries $a_{ij}\int_{s_{ij}}^{t_{ij}}e^{(\lambda_{ij}-\Lambda)u}du$ and zero entries off the chosen set. It is entrywise bounded by $M$, hence has bounded spectral norm. This treats asynchronous and heterogeneous windows. For a fixed excess $\lambda_{ij}\ge\Lambda+\delta$ and windows of length at least one with terminal time at least $t_N$, the amplitude matrix must have spectral norm $O(e^{-\delta(t_N-1)})$. For $\lambda_{ij}=\Lambda$ the bound instead controls the matrix with entries $a_{ij}(t_{ij}-s_{ij})$. With inverse-$N$ amplitudes and a common endpoint $t_N=\Theta(\log N)$, a graph of $N^{2-o(1)}$ comparable entries suffices to exclude a fixed positive excess exponent. The relation between density loss and terminal time is required; $N^{2-o(1)}$ alone with arbitrary slowly growing terminal times is not sufficient.

### 4.2 System-wide and heterogeneous first-crossing times

For the original same-probe family assume uniform selected-probe $J$; for the mixed-probe extensions assume uniform $J_{\mathrm{all}}$ and use it in the following Lipschitz bounds. The thermal norm of each commutator is at most 2 and is $2J$-Lipschitz in $t$, from differentiating $B_i(t)$. The square root of any normalized positive weighted average of their squares is likewise Lipschitz (direct-sum norm). A first crossing of a fixed threshold $c>0$ at $\tau$ thus contributes at least $m_c e^{-\Lambda\tau}$ to the integral (5), where $m_c>0$ depends only on $c,J,\beta$: use the following interval of length $\sqrt c/(2\max(2J,2))$ and retain half the amplitude. Therefore

$$\tau_{\rm av}\ge\frac\beta{2\pi}\log N-O(1).\tag{8}$$

For row-average thresholds $\tau_i$, $M\mathbf1$ has each component at least $(N-1)m_c e^{-\Lambda\tau_i}$ (set the diagonal to zero). The matrix bound gives $\|M\mathbf1\|_2^2\le L_0^2N$, so

$$\boxed{\sum_i e^{-2\Lambda\tau_i}\le\frac{L_0^2N}{m_c^2(N-1)^2}=O(1/N).}\tag{9}$$

An infinite first-crossing time contributes zero. Thus the fraction of sources with $\tau_i\le(1-\epsilon)\Lambda^{-1}\log N$ is $O(N^{-2\epsilon})$. For every diverging $b_N>0$, the fraction with $\tau_i\le\Lambda^{-1}\log N-b_N$ tends to zero as $O(e^{-2\Lambda b_N})$. **Correction to earlier summaries:** the latter vanishing fraction is not proved when $b_N=O(1)$; (8) with an additive constant is guaranteed for the whole-system average and site-transitive row averages, not almost every arbitrary source with a fixed constant. An arbitrary source has at least $\frac{1}{2\Lambda}\log N-O(1)$ by (9). Fixed thresholds for ordinary correlators inherit the same coefficients using Theorem E below or the bounded-energy second-moment argument. A threshold lower bound does not by itself prove a bound for an exponential window ending at vanishing amplitude.

## 5. Theorem D: explicit exceptional-pair counterexample to the numerical window

**Statement.** For fixed positive $g,J,\beta$, on $N$ qubits there are deterministic two-local time-independent $H_N$, with every pair coupled by a nonzero ZZ term, $\|H_N\|=\Theta(N)$, energy width $\Theta(N)$, and uniformly bounded one-site commutators, and specified norm-one local Pauli probes such that

$$C_N(t)=a_N e^{2gt}(1+o(1)),\quad a_N=\Theta(N^{-1}),$$

uniformly on a window of diverging width after microscopic transients, with $\sup C_N\to0$. Taking $g>\pi/\beta$ violates $\Lambda$ by any prescribed fixed factor. In addition the same selected pair reaches $C_N(t_*)\to4$ at $t_*=\Theta(\log N)$ (new explicit consequence of the audited construction). The window can have any half-width $\Delta_N\to\infty$ with $g\Delta_N=o(\sqrt{\log N})$; it cannot represent a uniformly affine logarithm over a fixed fraction of $\log N$ in this transfer-front mechanism where the relative charge correction is negligible.

**Proof reconstructed.** Let $c=\log 2+\pi/2$, choose an odd integer $n$ within one of $\log N/c$, and set $m=n+1$. Divide the qubits into blocks of length $m$ and a possible shorter remainder. On a block of length $b\ge2$ use Jordan–Wigner annihilation operators $c_l=(\prod_{r<l}Z_r)(X_l-iY_l)/2$. The Hamiltonian

$$H_b=\sum_{l=1}^{b-1}\frac{g\sqrt{l(b-l)}}{b-1}(c_l^\dagger c_{l+1}+c_{l+1}^\dagger c_l)$$

is a nearest-neighbor spin XX+YY exchange (minus sign with this annihilation convention). Put $H_0=\sum H_b$, $Q=\tfrac12\sum_iZ_i$, $H_N=H_0+(J/N)Q^2$. The latter adds $J/(2N)Z_iZ_j$ to every distinct pair and a scalar. The hopping strengths are at most $g$; $\|H_N\|\le(g+J/4)N$ and the fully polarized eigenstate has energy $JN/4$. Also $\operatorname{Tr}(H_N)/2^N=J/4$, so the spectral width is at least $J(N-1)/4$. Local commutator norms are at most $4g+J$. The full model conserves $Q$ and the individual block charges. Choose $A=X_1$, $B=X_m$ in the first block; relabel its target to site 2 if fixed labels are required.

The single-particle hopping matrix of this block is $(2g/n)S_x$ in spin $n/2$. Realize this representation as the symmetric subspace of $n$ spin-halves: the endpoint transition amplitude is exactly $u(t)=(-i)^n\sin(gt/n)^n$. This perfect-transfer mechanism is established in Christandl et al. (2004). Under $H_0$, $c_1(t)=\sum_l U_{1l}c_l$. All except $c_m$ commute with $B$; with $P=\prod_{l=1}^m Z_l$, $[c_m,B]=-P$ and $[c_m^\dagger,B]=P$. Since $n$ is odd, $\bar u=-u$, and the unperturbed squared commutator is exactly $4|u|^2$ in its Gibbs state: the leading operator is $-2uP$ with $P$ a unitary commuting with $H_0$.

For the full model use $[Q,c_1(t)]=-c_1(t)$ and $[Q,c_1(t)^\dagger]=c_1(t)^\dagger$. The $Q^2$ evolution multiplies those two operators on the right by $f_\mp(Q)=e^{iJt(1\mp2Q)/N}$. A single-site raising or lowering operator shifts $Q$ by one; hence $\|[f_\pm(Q),B]\|\le4J|t|/N$. Expanding the full commutator gives

$$[A(t),B]=-2u(t)e^{iJt/N}P\cos(2JtQ/N)+\mathcal R(t),\quad \|\mathcal R(t)\|\le8J|t|/N.$$

The leading factor commutes with the full Gibbs state. The unperturbed Gibbs state factors across blocks, and flipping all spins of a block reverses its charge while preserving its Hamiltonian. Thus $\mathbb E_0Q^2\le Nm/4$. The full charge distribution is tilted by the decreasing weight $e^{-\beta JQ^2/N}$, and the independent-copy covariance inequality for a decreasing function of $Q^2$ proves $\mathbb E_\rho Q^2\le Nm/4$. Consequently

$$1-\mathbb E_\rho\cos^2(2JtQ/N)\le J^2t^2m/N.$$

By Schatten Hölder, $\|y\mathcal R y\|_2\le\|\mathcal R\|$. The triangle inequality gives

$$\left|\sqrt{C_N(t)}-2|u(t)|\sqrt{\mathbb E_\rho\cos^2(2JtQ/N)}\right|\le8J|t|/N.\tag{10}$$

In particular at $t_*=n\pi/(2g)$, $|u|=1$, and the two errors vanish, proving $C_N(t_*)\to4$. This is a pairwise transfer threshold, not a bulk threshold.

For the exponential window choose $t_N=n\pi/(4g)$ and $|s|\le\Delta_N$ with $g\Delta_N=o(\sqrt n)$ and $\Delta_N\to\infty$. Taylor expansion about $\pi/4$ shows, uniformly,

$$\log(4|u(t_N+s)|^2)=\log4-n\log2+2gs+O(g^2\Delta_N^2/n).$$

Thus $a_N=4e^{-cn}$ has $Na_N$ bounded above and below by positive constants. On the whole window $|u|=N^{-\log2/(2c)+o(1)}$; the remainder in (10) is relatively negligible, and the charge error is $O((\log N)^3/N)$. Hence the actual full-Gibbs $C_N=a_Ne^{2gt}(1+o(1))$ uniformly and $\sup C_N\to0$. This proof works at every fixed positive temperature. QED for the numerical window statement.

**Wider-window stress test (new).** Away from its zeros, the unperturbed log-profile has curvature

$$\frac{d^2}{dt^2}\log(4|u(t)|^2)=-\frac{2g^2}{n}\csc^2(gt/n)\le-2g^2/n.$$

On an interval of length $\ell$ free of zeros, its midpoint exceeds the mean of the two endpoint log-values by at least $g^2\ell^2/(4n)$, by the concavity inequality for $f(t)+(g^2/n)t^2$. A uniform log approximation by any affine function with error $\varepsilon$ must therefore obey $2\varepsilon\ge g^2\ell^2/(4n)$. A zero inside the interval rules out a positive relative exponential approximation outright. Thus an $o(1)$ affine log approximation requires $\ell=o(\sqrt n/g)$ for this profile, and for full-Gibbs windows where (10) implies a uniform relative $o(1)$ charge correction. A constant fraction of $\log N$ cannot be reached by merely extending the Taylor window. No impossibility is claimed for arbitrary other Hamiltonians.

**Scope.** The construction meets all explicitly numerical hypotheses of PC-3084, including genuine complete-graph nonzero couplings and the actual Gibbs state. It is engineered transfer, with independent block charges and no demonstrated extensive fast chaotic scrambling. Reaching order-one pair response later does not cure this. V2 constructs a connected tree with near-linear numbers of simultaneous violating targets and removes exact proper-subsystem conserved observables, but gives an explicit $O(\log N/N)$ upper bound on the target average at logarithmic times; its detailed proof is preserved, not re-audited here. V7 conditionally embeds the engineered mechanism into any genuine extensive fast scrambler; the existence of the requisite autonomous base model is still unproved here. Neither is needed for Theorems A–D. No contradiction with the original MSS theorem under its factorization assumptions is claimed.

## 6. Theorem E: thermal comparison inequalities (V18–V19)

These are independent of Theorems A–D. They require a stronger microscopic assumption: there is a fixed-order decomposition $H=\sum_X h_X$, $|X|\le k$, with $G=\sup_i\sum_{X\ni i}\|h_X\|$ bounded. Bounded single-site commutator norms do not in general imply this condition when $k\ge3$ (see V5's Hadamard example).

### E1. Time-uniform energy tails and ordinary-to-regularized comparison

Take Hermitian single-site contractions $A,B$ and $D_t=[A(t),B]$, $U_t=\operatorname{Tr}\rho D_t^\dagger D_t$, $C_t=\|yD_ty\|_2^2$. Let $K_*=2kG>0$. A nested commutator history with $j$ terms has at most $1+(k-1)j$ sites, so summing the norms of eligible next terms gives

$$\|\mathcal D^n A\|,\|\mathcal D^n B\|\le K_*^n n!.$$

Real-time conjugation leaves the bound unchanged. The derivation rule and binomial expansion on $D_t$ give $\|\mathcal D^n D_t\|\le2(n+1)K_*^n n!$, hence $\|e^{sH}D_te^{-sH}\|\le2/(1-K_*|s|)^2$ for $|s|<1/K_*$. In an energy basis set $w_{ab}=(p_a+p_b)|D_{ab}|^2/2$, $\omega_{ab}=E_a-E_b$, $p_a=e^{-\beta E_a}/Z$. Anti-Hermiticity gives a symmetric measure with mass $U_t$, and exactly $C_t=\sum w_{ab}\operatorname{sech}(\beta\omega_{ab}/2)$. The modular norm bound, summed for both signs of $s>0$, gives $\sum w_{ab}e^{2s|\omega_{ab}|}\le L_s=8/(1-K_*s)^4$. In particular,

$$\sum_{|\omega|>\Omega}w_{ab}\le128e^{-\Omega/K_*}.\tag{11}$$

For $p=(1+\beta/(4s))^{-1}$ use $1\le\operatorname{sech}(\beta\omega/2)^p e^{2s(1-p)|\omega|}$ and scalar Hölder. It gives $U_t\le C_t^pL_s^{1-p}$. Choosing $s=1/(2K_*)$ yields

$$\boxed{U_t(U_t/128)^{\beta K_*/2}\le C_t\le U_t.}\tag{12}$$

All constants are independent of $N$ and real time. At $K_*=0$ there is no nontrivial local evolution and the comparison is trivial. Formula (12) proves threshold equivalence up to constants, but does not prove equality of small-signal exponents. For an alternative threshold comparison under *only* bounded one-site commutator norms, $\|[H,D_t]\|\le4J$ and the same symmetric energy measure imply $\sum w\omega^2\le16J^2$. Jensen on $e^{-\beta|\omega|/2}$ and Cauchy–Schwarz then give $C_t\ge U_t e^{-2\beta J/\sqrt{U_t}}$ (continuous at zero). Both comparisons also hold for normalized averages, by combining the measures and uniform bounds.

### E2. Fractional Gibbs comparison for rare events and local insertions

Let $\rho,\sigma$ be full-rank density operators, $0\le E_0\le I$, and $B$ any operator. For $0<\theta\le1$, put $M_0=\|\sigma^{-\theta/2}B\rho^{\theta/2}\|$. Then

$$\boxed{\operatorname{Tr}\rho B^\dagger E_0B\le M_0^2(\operatorname{Tr}\sigma E_0)^\theta.}\tag{13}$$

To prove this, interpolate $E_0^{1/2}\sigma^{z/2}$ on $0\le\operatorname{Re}z\le1$, with boundary Schatten exponents infinity and 2, using unitarity of imaginary powers. Thus $\|E_0^{1/2}\sigma^{\theta/2}\|_{2/\theta}\le(\operatorname{Tr}\sigma E_0)^{\theta/2}$. Factor $E_0^{1/2}B\rho^{1/2}$ as that matrix, $\sigma^{-\theta/2}B\rho^{\theta/2}$, and $\rho^{(1-\theta)/2}$; Hölder with exponents $2/\theta,\infty,2/(1-\theta)$ proves (13). At $\theta=1$ the last factor is identity. No commutation of $E_0$ with either state is assumed.

For $B$ a contraction supported on at most $k$ sites, or its real-time evolution under the same $H$, the history bound with support $k$ yields $\|e^{sH}Be^{-sH}\|\le(1-K_*|s|)^{-1}$. With $\sigma=\rho$, $s=\min(\beta/2,1/(2K_*))$, $\theta=2s/\beta$, we have $M_0\le2$, so

$$\operatorname{Tr}\rho B^\dagger E_0B\le4(\operatorname{Tr}\rho E_0)^\theta.\tag{14}$$

An exponentially rare event remains exponentially rare after a bounded number of such insertions; the operator-norm modular bounds multiply. The same method applies to $H=H_0+V$ where $V$ is a sum of terms with supports at most $k$, total norm budget $v$ and bounded incidence for $H_0$. With $\sigma$ the Gibbs state of $H_0$, $\rho$ that of $H$, the derivative of $e^{uH_0}e^{-uH}$ gives a Gronwall norm bound $e^{2sv}$ for $u=s$; $|\log Z_H-\log Z_{H_0}|\le\beta v$ supplies $M_0\le e^{3sv}$ with $B=I$. Thus $\operatorname{Tr}\rho E_0\le e^{6sv}(\operatorname{Tr}\sigma E_0)^\theta$. This is a fractional, not a linear Loewner comparison. It has no requirement that $\beta$ be small, but the power deteriorates at low temperature. QED.

## 7. Relationship to literature and audit status

The primary closely related work is Ma, Li and Deng, *Static Bounds on Thermal Fast Scrambling*, arXiv:2611.20958v1 (16 November 2026). Their Theorem 1 and Proposition 1 already give a deterministic analytic-strip reduction to a static defect, and Appendix E, Lemma E1, proves the Poisson boundary derivative and swap-energy bound. Proposition E2 estimates the defect using independent centered terms. Their spin theorem controls a fixed-source target average with high probability; their SYK theorem concerns fixed Majorana pairs. We re-opened the paper's mirror PDF and inspected pages 20–21 and the relevant theorem statements. The candidate contributions here are the harmonic continuation of the actual overlap giving the signed Gram covariance in (1), the conditioned basis plus Bernstein and layer-cake argument yielding (3)–(4) deterministically, the resulting critical-window and exceptional-source statements, and their contrast with the engineered exceptional pair. We do not claim the strip, Poisson kernel, swap energy, double-average idea, or source-isolation technique originated in this project. The fact that a text search found no occurrence of “Bernstein” in their PDF is not proof of novelty. A full priority search and expert comparison remain necessary.

Maldacena, Shenker and Stanford's 2015 preprint established the bound under physical assumptions including factorization. Tsuji, Shitara and Ueda (2018) obtained a bound under a different exponential-growth ansatz across an entire regularization family of OTOCs. These hypotheses are not established by Theorem D. Xu, Scaffidi and Cao (2020) and Hashimoto et al. (2020) already showed that exponential OTOCs need not be evidence of chaos. The spin-chain transfer itself is known since Christandl et al. (2004); any novelty would lie in this precise bounded complete-graph, fixed-temperature and inverse-N asymptotic formulation and in the deterministic collective theorem. Vikram, Shou and Galitski's 2026 universal scrambling speed limit concerns sustained entanglement/return-probability diagnostics, not the same local squared commutator. The local energy-transfer bounds used in E1 have precedent in Arad, Kuwahara and Landau (2016); interpolation and modular-time estimates used in E2 are established mathematical tools. We do not make a priority claim for them.

## 8. Verification and unresolved objective

`independent_audit.py` and `thermal_audit.py` were newly written and executed. The first passed 1,699 checks, including 72 full response-matrix identities evaluated using exact Fourier transforms, direct full spin-chain tests through eight qubits and checks of the kernel transforms. The second passed 2,016 checks of short modular-time norms, power-law comparisons, exponential energy tails, fractional comparison and perturbed Gibbs states. These are floating-point diagnostics; the proofs above are the basis of the general claims. No numerical experiment certifies asymptotic fast scrambling. Both numerical scripts were rerun successfully in the verification continuation. Separate Lean modules check the finite matrix implication, thermal-budget scalar consequences and transfer-profile estimates; their exact scope, versions and logs are in the verification report. The internal review used additional agents of the same ChatGPT model, rather than an independent human or an independently developed AI system.

Inspection of the official PC-3084 task package settles the formal-definition question: its registered target uses the quantitative window alone. The remaining formal proof work is to instantiate the defined Hamiltonian family, prove admissibility and the exact or controlled Gibbs correlator, and assemble every asymptotic window condition. Theorem D is a written candidate for that counterexample. Stronger requirements such as extensive autonomous order-one operator spreading in logarithmic time have not been established in the current construction. Theorem B gives a clean theorem for collective growth; it cannot alone force an arbitrary pair into a collective mode. The V1 transfer cannot be made a constant-fraction logarithmic exponential by simply extending its Taylor window. The more ambitious autonomous constructions of V8–V20 do not resolve this, so they are retained as exploratory supporting work rather than presented as a solution. The formal scope and local checker status must accompany any submission. Independent scientific scrutiny and the original redacted conversation export or share link remain needed. The review copy corrects the all-probe norm constant above while preserving the original same-probe statements.

## References (accessed during this audit; links)

1. Physics Commons, PC-3084, official catalog https://github.com/OpenRSI-Foundation/openrsi-physics/blob/main/data/commons_founding.json ; public page https://openrsi.foundation/openrsi-physics/#commons/p/PC-3084 ; submission rules https://openrsi.foundation/openrsi-physics/join.txt . Catalog generated 2026-12-04; GitHub issue search for PC-3084 returned no matches on this audit.
2. J. Maldacena, S. H. Shenker, D. Stanford, *A bound on chaos*, JHEP 08 (2016) 106, https://arxiv.org/abs/1503.01409 .
3. Y. Ma, W. Li, D.-L. Deng, *Static Bounds on Thermal Fast Scrambling*, 16 Nov 2026, https://arxiv.org/abs/2611.20958 ; consulted PDF mirror https://arxiv.cnoctave.top/pdf/2611.20958 , especially Appendix E Lemma E1 and Proposition E2.
4. M. Christandl, N. Datta, A. Ekert, A. J. Landahl, *Perfect State Transfer in Quantum Spin Networks*, PRL 92 (2004) 187902, https://arxiv.org/abs/quant-ph/0309131 .
5. T. Xu, T. Scaffidi, X. Cao, *Does Scrambling Equal Chaos?*, PRL 124 (2020) 140602, https://arxiv.org/abs/1912.11063 .
6. K. Hashimoto, K.-B. Huh, K.-Y. Kim, R. Watanabe, *Exponential growth of out-of-time-order correlator without chaos: inverted harmonic oscillator*, JHEP 11 (2020) 068, https://arxiv.org/abs/2007.04746 .
7. N. Tsuji, T. Shitara, M. Ueda, *Bound on the exponential growth rate of out-of-time-ordered correlators*, PRE 98 (2018) 012216, https://doi.org/10.1103/PhysRevE.98.012216 .
8. A. Vikram, L. Shou, V. Galitski, *Proof of a Universal Speed Limit on Fast Scrambling in Quantum Systems*, PRL 136 (2026) 150401, https://doi.org/10.1103/y9z4-v641 .
9. I. Arad, T. Kuwahara, Z. Landau, *Connecting global and local energy distributions in quantum spin models on a lattice*, J. Stat. Mech. (2016) 033301, https://arxiv.org/abs/1406.3898 .

Standard mathematical tools: classical trigonometric Bernstein inequality, strip Poisson formula, Schatten Hölder and three-lines interpolation. The proofs above specify the applications; no novelty is claimed for these tools.



