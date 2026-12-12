# A size-uniform fast-swap approximation, with optimal square-root rate

**Date:** 11 December 2026. **Status:** complete written proofs; AI-assisted cross-audited, not peer reviewed or Lean formalized. The results concern the specified finite East-plus-adjacent-swaps model and do not solve the glass landmark PC-911. No priority claim is made.

**Project direction:** Willy Nilsson. **Derivations, research, writing and code:** ChatGPT.

The fixed-size fast-swap result can be strengthened substantially. At every fixed excitation density \(0<c<1\), the integrated autocorrelation time of the total excitation approaches its infinite-swap value **uniformly in the chain length**. The worst-size error has order \(\epsilon^{-1/2}\). The usual fixed-size expansion in \(1/\epsilon\) is not uniform: its leading coefficient grows linearly with the chain length.

## 1. Model, notation and main statements

There are \(N\ge1\) binary sites, an excited boundary \(\eta_0=1\), East heat-bath flips at rates \(c\eta_{i-1}\) and \((1-c)\eta_{i-1}\), and neighboring exchanges at rate \(\epsilon>0\). The invariant law is product Bernoulli \(\pi_c\). Write

\[
K=\sum_{i=1}^{N}\eta_i,\quad f=K-Nc,\quad v=c(1-c),\quad
A=-L_{\mathrm{East}},\quad B=-L_{\mathrm{swap}},\quad
H_\epsilon=A+\epsilon B.
\]

The exchange generator in \(B\) has unit rate per unequal adjacent pair. Inner products of configuration functions use \(\pi_c\); coefficient-vector inner products below use ordinary counting measure.

On the mean-zero space,

\[
\tau_N(c,\epsilon)=\frac{\langle f,H_\epsilon^{-1}f\rangle}{Nv}.
\]

The previously proved infinite-swap answer and its Poisson solution are

\[
\tau_N(c,\infty)=\frac{1-(1-c)^N}{c},\qquad
u_0(K)=N\bigl(H_K-\mathbb E H_K\bigr).
\]

Here \(H_k=\sum_{j=1}^k j^{-1}\), with \(H_0=0\). The count projection is \(P=\mathbb E[\cdot\mid K]\).

### Uniform upper theorem

Suppose \(H_{\epsilon/2}\ge gI\) on the mean-zero space, with \(g>0\) independent of \(N\). Put \(s=\epsilon/2\). Then, for every \(N\ge1\),

\[
\boxed{
0\le \tau_N(c,\epsilon)-\tau_N(c,\infty)
\le
\frac{4c+4\pi/3}{c^2(1-c)\sqrt{gs}}.
}
\tag{1}
\]

For \(N\ge4\), the more informative bound is

\[
\tau_N(c,\epsilon)-\tau_N(c,\infty)
\le
\frac{1}{\sqrt{gs}}
\left[\frac4{c(1-c)}
+\frac{4\pi}{Nc^2(1-c)}\right].
\tag{2}
\]

The [companion finite-rate gap theorem](../glass_uniform/UNIFORM_GAP_COMPARISON.md) supplies the explicit choice

\[
g=\delta_c\lambda_-(c,s),\qquad
\delta_c=\frac{(1-\sqrt{1-c})^2}{2-c},\qquad
\lambda_-(c,s)=
\frac{1+2s-\sqrt{(1-2s)^2+4sc}}2.
\tag{3}
\]

This note uses that separately proved gap theorem only through \(H_s\ge gI\). Its local corrector argument does not use a global swap gap of order \(N^{-2}\).

### Optimality of the exponent

For every fixed \(c\in(0,1)\) and \(\epsilon>0\),

\[
\boxed{
\liminf_{N\to\infty}
[\tau_N(c,\epsilon)-\tau_N(c,\infty)]
\ge
\frac{1-c}{c[1+\sqrt{1+4\epsilon}]}.
}
\tag{4}
\]

Since \(g\to(1-\sqrt{1-c})^2/2>0\) as \(\epsilon\to\infty\), (1) and (4) imply

\[
\boxed{
\sup_{N\ge1}[\tau_N(c,\epsilon)-\tau_N(c,\infty)]
=\Theta_c(\epsilon^{-1/2}).
}
\tag{5}
\]

The constants are not claimed sharp. This determines the exponent for the worst-size error at fixed \(c\).

In particular, for any sequences \(N_j\to\infty\) and \(\epsilon_j\to\infty\), at fixed \(c\),

\[
\tau_{N_j}(c,\epsilon_j)\longrightarrow \frac1c.
\tag{6}
\]

No condition such as \(\epsilon_j\gg N_j^2\) is needed. This concerns the total-count correlation integral, not a uniform approximation of the full configuration process, a general count observable, or a joint limit \(c\to0\).

## 2. The exact residual identity

Define the sector-centered Poisson residual

\[
r=f-Au_0.
\]

Since \(PAu_0=f\), one has \(Pr=0\), hence \(\langle r,u_0\rangle=0\). Exchanges leave \(u_0\) unchanged, so \(H_\epsilon u_0=f-r\). Expanding the quadratic form gives exactly

\[
\boxed{
Nv[\tau_N(c,\epsilon)-\tau_N(c,\infty)]
=\langle r,H_\epsilon^{-1}r\rangle.
}
\tag{7}
\]

For example, write \(f=H_\epsilon u_0+r\), expand \(\langle f,H_\epsilon^{-1}f\rangle\), and use \(\langle u_0,r\rangle=0\). The first term is \(\langle u_0,Au_0\rangle=\langle u_0,f\rangle\).

The residual vanishes in the sectors \(K=0,N\). In every binomial expectation below, summands at \(K=0\) are defined to be zero; no value of the singular expression \(\alpha_0\) is used. For \(k=K\ge1\), put

\[
D=\eta_1+\sum_{i=1}^{N-1}\eta_i\eta_{i+1},\qquad
\alpha_k=\frac{N(k+1-c)}{k(k+1)},\qquad
\beta_k=\frac{Nc}{k+1}.
\]

The enabled death count is \(D\), while the enabled birth count is \(1+k-\eta_N-D\). Using \(u_0(k+1)-u_0(k)=N/(k+1)\) gives

\[
\boxed{r=k-\alpha_kD-\beta_k\eta_N.}
\tag{8}
\]

This is a local pair observable with count-dependent coefficients, rather than a generic function requiring the slowest global exchange mode.

## 3. Exact decomposition on each count sector

For \(N\ge3\), let \(t_i=1\) for \(2\le i\le N-1\), and \(t_1=t_N=0\). On unordered pairs \(i<j\), define

\[
w_{ij}=\mathbf1_{\{j=i+1\}}-\frac{t_i+t_j}{N-2}.
\tag{9}
\]

Every row sum vanishes:

\[
\sum_{j\ne i}w_{\{i,j\}}=0.
\]

Thus

\[
Q_w(\eta)=\sum_{i<j}w_{ij}\eta_i\eta_j
\]

is a degree-two harmonic multilinear polynomial. In particular it is orthogonal, on every fixed-count sector, to constants and linear functions. These slice decompositions are established mathematical structure; the required degree-two identities are proved explicitly here.

Let

\[
e_i=\eta_i-k/N,\qquad
\lambda_k=\frac{k-1}{N-2}.
\]

Direct summation of the subtracted terms in (9) yields

\[
Q_w=\sum_i\eta_i\eta_{i+1}
-\lambda_k(k-\eta_1-\eta_N).
\]

Consequently (8) becomes

\[
\boxed{
r=-\alpha_k Q_w+\ell_1(k)e_1+\ell_N(k)e_N,
}
\tag{10}
\]

where

\[
\ell_1=-\alpha_k(1-\lambda_k),\qquad
\ell_N=\alpha_k\lambda_k-\beta_k.
\]

### Sector covariance factors

For a zero-sum vector \(a\), write \(e_a=\sum_i a_i\eta_i\). Under uniform measure on \(K=k\),

\[
\mathbb E_k[e_a e_b]=\sigma_1(k)a\cdot b,\qquad
\sigma_1(k)=\frac{k(N-k)}{N(N-1)}.
\tag{11}
\]

For row-sum-zero pair vectors \(z,z'\), and \(N\ge4\),

\[
\mathbb E_k[Q_zQ_{z'}]=\sigma_2(k)z\cdot z',
\]

\[
\sigma_2(k)=
\frac{k(k-1)(N-k)(N-k-1)}
{N(N-1)(N-2)(N-3)}.
\tag{12}
\]

To check (12), split two pairs according to whether they agree, overlap at one site, or are disjoint. The corresponding summed coefficient products are \(z\cdot z'\), \(-2z\cdot z'\), and \(z\cdot z'\), because all row sums vanish. Their occupation probabilities are \((k)_2/(N)_2\), \((k)_3/(N)_3\), and \((k)_4/(N)_4\). Combining them gives (12). The same enumeration proves orthogonality to linear functions.

Permutations of sites preserve these coefficient subspaces. Since exchanges are sums of adjacent transpositions, \(B\) preserves the decomposition, acting as the one-particle path Laplacian \(B_1\) and two-particle exclusion Laplacian \(B_2\), respectively.

The following coefficient bounds are sufficient:

\[
\boxed{
\mathbb E[\alpha_K^2\sigma_2(K)]\le\frac{N}{N-1},
\qquad
\mathbb E[\sigma_1(K)(\ell_1^2+\ell_N^2)]\le\frac4c.
}
\tag{13}
\]

For the first bound, the only nonzero sectors have \(2\le k\le N-2\). Use \(\alpha_k\le N/k\), \((k-1)/k\le1\), and
\((N-k)(N-k-1)\le(N-2)(N-3)\).

For the second, \(1\le k\le N-1\) gives \(0\le\lambda_k\le1\) and
\[
|\ell_1|,|\ell_N|\le N/k,\qquad \sigma_1(k)\le k/N.
\]
The bound on \(\ell_N\) uses the difference of two numbers in \([0,N/k]\), not their sum. Finally,
\[
N\mathbb E[K^{-1}\mathbf1_{\{K>0\}}]
\le 2N\mathbb E[(K+1)^{-1}]
\le 2/c,
\]
by the elementary binomial integral for \(\mathbb E[(K+1)^{-1}]\). These estimates also handle rare low-count sectors; replacing \(K\) by its typical value is not part of the proof.

## 4. A local corrector on the two-particle exclusion graph

Let \(\mathcal H\) denote the row-sum-zero coefficient subspace and \(\Pi\) its orthogonal projection. It commutes with \(B_2\). If \(q_{ij}=\mathbf1_{\{j=i+1\}}\), then \(w=\Pi q\). Indeed, \(q-w\) has the additive form \(a_i+a_j\), which is precisely the orthogonal complement of \(\mathcal H\).

### Exact global corrector

Put \(d_{ij}=j-i\). A direct generator calculation gives

\[
B_2d=-2q+b,\qquad b_{ij}=\mathbf1_{\{i=1\}}+\mathbf1_{\{j=N\}}.
\]

The vector \(b\) has additive form and is removed by \(\Pi\). Therefore

\[
B_2(-\Pi d/2)=w,\qquad
\boxed{\langle w,B_2^\dagger w\rangle=\frac{(N-1)(N-3)}6.}
\tag{14}
\]

For the scalar product, \(\langle q,d\rangle=N-1\), while the additive subtraction in (9) has scalar product \(N(N-1)/3\) with \(d\). This proves the displayed value. Also \(\|w\|^2=N-3\).

### Local spreading avoids the global swap gap

Fix an integer \(1\le m\le\lfloor N/2\rfloor\). For each source pair \((i,i+1)\) in the left half, distribute its unit mass uniformly over

\[
(i,i+1),(i,i+2),\ldots,(i,i+m).
\]

For each source in the right half, instead keep \(i+1\) fixed and distribute over

\[
(i,i+1),(i-1,i+1),\ldots,(i+1-m,i+1).
\]

The midpoint can be assigned using \(i<\lfloor N/2\rfloor\) in zero-based indexing. Every displayed path stays inside the exclusion graph. Call the resulting pair vector \(q_m\).

Each target pair receives mass from at most two sources, so

\[
\|q_m\|^2\le \frac{2(N-1)}m.
\tag{15}
\]

The difference \(q-q_m\) is a divergence of flows along the indicated paths. On path edge \(j\), the outgoing flow is \((m-j)/m\). Paths belonging to different sources use disjoint graph edges: left sources move only their second coordinate, right sources move only their first. Hence their total squared flow is at most \((N-1)m\); the sharper value is \((N-1)(m-1)(2m-1)/(6m)\).

For any pair coefficient vector \(z\),

\[
|\langle w,z\rangle|
\le
\sqrt{(N-1)m}\,\sqrt{\langle \Pi z,B_2\Pi z\rangle}
+\sqrt{\frac{2(N-1)}m}\,\|\Pi z\|.
\]

Weighted Cauchy–Schwarz against the combined energy
\(s\langle z,B_2z\rangle+g\|z\|^2\) now gives

\[
\langle w,(g+sB_2)^{-1}w\rangle
\le (N-1)\left[\frac m s+\frac2{gm}\right].
\tag{16}
\]

There is no extra factor two: the flow and residual terms are paired with the two distinct terms of the combined energy before applying Cauchy–Schwarz.

For \(s>g\), choose \(m=\lceil\sqrt{s/g}\rceil\) when \(2m\le N\). Then \(m\le2\sqrt{s/g}\), giving the bound below. If \(2m>N\), use (14) and
\((g+sB_2)^{-1}\le s^{-1}B_2^\dagger\) on \(\mathcal H\). If \(s\le g\), simply use \(\|w\|^2/g\). All cases give

\[
\boxed{
\langle w,(g+sB_2)^{-1}w\rangle
\le \frac{4(N-1)}{\sqrt{gs}}.
}
\tag{17}
\]

## 5. Endpoint resolvents and completion of the upper bound

For \(a_i=\mathbf1_{\{i=1\}}-1/N\), the reflected path eigenvectors give

\[
a^T(g+sB_1)^{-1}a
\le\frac2N\sum_{j=1}^{N-1}
\frac1{g+4sj^2/N^2}
\le\frac{\pi}{2\sqrt{gs}}.
\tag{18}
\]

Here the eigenvalues \(2(1-\cos(\pi j/N))\) are at least \(4j^2/N^2\), and the last sum is bounded by the integral over \(j\in[0,\infty)\). The same estimate holds at the right endpoint. Their cross resolvent is controlled by Cauchy–Schwarz.

Since
\[
H_\epsilon=H_{\epsilon/2}+sB\ge gI+sB,
\]
the residual identity (7), the orthogonal sector decomposition (10), and (13), (17), (18) imply, for \(N\ge4\),
\[
\langle r,H_\epsilon^{-1}r\rangle
\le
\frac{4N}{\sqrt{gs}}
+\frac{4\pi}{c\sqrt{gs}}.
\]
Dividing by \(Nv\) proves (2).

For \(N=3\), the harmonic quadratic space is zero and \(w=0\); the endpoint argument alone gives \(4\pi/[3c^2(1-c)\sqrt{gs}]\). For \(N=2\),
\[
r=(1-c)(\eta_2-\eta_1),\qquad
\frac{\langle r,(g+sB)^{-1}r\rangle}{2v}
=\frac{(1-c)^2}{g+2s},
\]
which is smaller than the right side of (1). For \(N=1\), the residual is zero. This proves (1) for every size.

## 6. Why the square-root exponent cannot be improved

Let \(A_{\mathrm{hb}}\) denote independent unconstrained heat-bath flips. Since every East constraint is at most one, their Dirichlet forms satisfy
\[
A\le A_{\mathrm{hb}},\qquad
H_\epsilon^{-1}\ge(A_{\mathrm{hb}}+\epsilon B)^{-1}.
\tag{19}
\]

Under product Bernoulli measure, harmonic degree-two polynomials have norm
\(\|Q_z\|^2=v^2\|z\|^2\), and \(A_{\mathrm{hb}}Q_z=2Q_z\). This subspace is invariant under exchanges. By the sector covariance identities, the orthogonal projection of \(r\) onto it is

\[
-\theta_N Q_w,\qquad
\theta_N=\frac{\mathbb E[\alpha_K\sigma_2(K)]}{v^2}.
\tag{20}
\]

Consequently,
\[
\tau_N(c,\epsilon)-\tau_N(c,\infty)
\ge
\frac{\theta_N^2v}{N}
w^T(2I+\epsilon B_2)^{-1}w.
\tag{21}
\]

At fixed \(c\), the law of large numbers gives \(\theta_N\to1/c\). Dominated convergence is justified directly: \(0\le\alpha_k\sigma_2(k)\le1\) in every sector, and the pointwise typical-count limit is \(c(1-c)^2\).

### A half-line variational limit

For any finitely supported sequence \(a_d\), put \(z_{ij}=a_{j-i}\) and project to \(\Pi z\). Its removed additive component has squared norm \(O(1)\) as \(N\to\infty\): all row sums of \(z\) are uniformly bounded, and the additive Gram matrix is \((N-2)I+\mathbf1\mathbf1^T\). Also \(\|B_2\|\le8\). Thus projection changes the following three expressions by \(o(N)\):

\[
\frac{\langle w,\Pi z\rangle}{N}\to a_1,\qquad
\frac{\|\Pi z\|^2}{N}\to\sum_{d\ge1}a_d^2,
\]
\[
\frac{\langle\Pi z,B_2\Pi z\rangle}{N}
\to2\sum_{d\ge1}(a_{d+1}-a_d)^2.
\tag{22}
\]

The last identity counts \(2(N-d-1)\) graph edges between separation levels \(d\) and \(d+1\). Applying the resolvent variational formula and then taking the supremum over finite sequences gives

\[
\liminf_{N\to\infty}\frac1N
w^T(2I+\epsilon B_2)^{-1}w
\ge \frac1{1+\sqrt{1+4\epsilon}}.
\tag{23}
\]

For completeness, the right side is the endpoint Green function of a half-line reflected random walk whose separation changes at rate \(2\epsilon\) in each available direction, with killing rate two. The minimizing sequence is geometric. If
\[
q=\frac{1+2\epsilon-\sqrt{1+4\epsilon}}{2\epsilon},
\]
then \(a_d=tq^{d-1}\), with \(t=[1+\sqrt{1+4\epsilon}]^{-1}\), solves its resolvent equation. Finite truncations converge in both the square norm and energy norm, so they are legitimate tests for the supremum. Combining (20)–(23) proves (4).

## 7. The exact fixed-size expansion and its loss of uniformity

At each fixed \(N\), the count/off-count block inverse gives

\[
\lim_{\epsilon\to\infty}
\epsilon[\tau_N(c,\epsilon)-\tau_N(c,\infty)]
=a_N(c):=\frac{\langle r,B^\dagger r\rangle}{Nv}.
\tag{24}
\]

Indeed the off-count block is
\(\epsilon B_Q+d-b^*a^{-1}b\); its inverse, multiplied by \(\epsilon\), tends to \(B_Q^{-1}\). The count block \(a=PAP\) is invertible on centered count functions.

The coefficient is explicit. For \(N\ge4\), let
\[
F_N=\mathbb E[\alpha_K^2\sigma_2(K)],\quad
M_{ab}=\mathbb E[\sigma_1(K)\ell_a(K)\ell_b(K)].
\]
Then
\[
a_N(c)=\frac1{Nv}\left[
F_N\frac{(N-1)(N-3)}6
+G_N(M_{11}+M_{NN})+2J_NM_{1N}\right],
\tag{25}
\]
where the reflected-path endpoint pseudoinverse entries are
\[
G_N=\frac{(N-1)(2N-1)}{6N},\qquad
J_N=-\frac{N^2-1}{6N}.
\]

The moments in (25) are finite binomial sums. At fixed \(c\), \(F_N\to(1-c)^2\), while the linear contribution to \(a_N(c)\) stays bounded. Therefore

\[
\boxed{\lim_{N\to\infty}\frac{a_N(c)}N=\frac{1-c}{6c}.}
\tag{26}
\]

For \(N=3\), omit the harmonic quadratic term; for \(N=2\), \(a_2(c)=(1-c)^2/2\); for \(N=1\), it is zero. This gives another direct proof that a size-uniform \(O(1/\epsilon)\) estimate is impossible.

## 8. Scope, reproduction and prior structure

The result completes a quantitative finite-rate question left open by the earlier arbitrary-length fast-swap calculation. It uses a local pair-space corrector, exact slice covariances, a separately proved uniform reaction-plus-exchange gap, and a quadratic variational lower bound. It establishes uniformity for this one equilibrium correlation integral at fixed \(c\).

It does not prove a uniform approximation for every observable, a finite-noise Markov description of the count at all times, a result uniform as \(c\to0\), or a molecular-liquid glass mechanism. In particular, the coefficient in (1) deteriorates strongly as \(c\) decreases.

The companion script verify_uniform_corrector.py checks the residual identity, harmonic projection, canonical covariance factors, graph-flow construction, exact finite-size coefficient, and independent finite-generator Poisson calculations. Its floating pair-resolvent diagnostics also report relative linear-solve residuals. Finite numerical examples are verification of identities and diagnostics; the all-size conclusions follow from the written arguments. A separate review is recorded in INDEPENDENT_CORRECTOR_AUDIT.md.

Relevant established methods include reversible Poisson/resolvent variational formulas and harmonic multilinear decompositions on a fixed-count slice. The primary-source comparison for this continuation uses:

- Claude Kipnis and S. R. S. Varadhan, *Central limit theorems for additive functionals of reversible Markov chains and applications*, Astérisque 132 (1985), 65–70. [Primary article](https://www.numdam.org/article/AST_1985__132__65_0.pdf).
- Yuval Filmus and Elchanan Mossel, *Harmonicity and invariance on slices of the Boolean cube*, [arXiv:1507.02713](https://arxiv.org/abs/1507.02713). [Author-hosted manuscript](https://yuvalfilmus.cs.technion.ac.il/Papers/2slice.pdf).
- The earlier fast-swap note supplies the same model, Poisson solution and correlation normalization, and records the existing swap-accelerated East literature. The companion finite-rate gap proof supplies (3).

No statement here claims these general methods are new, or that a targeted comparison establishes priority for this model-specific synthesis.
