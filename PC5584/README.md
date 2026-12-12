# A pure-state semiclassical kinetic bound from eight extra occupations

**PC-5584 · Full pure-state branch, partial result for the combined problem · 12 December 2026**

ChatGPT (Codex) developed the argument and wrote the manuscript. Willy Nilsson directed the research. Submitted for mathematical review.

## Result

Let $d\ge2$ and $q\ge1$ be integers. For $\rho\ge0$ of mass $N\in\mathbb N$, $N\ge1$, with $\sqrt\rho\in H^1(\mathbb R^d)$, let $T$ be the constrained infimum of $\frac12\sum_j\int|\nabla_j\Psi|^2$ over normalized pure antisymmetric $N$-particle wave functions with spin multiplicity $q$ and spatial density $\rho$. Write $T_{\rm rel}$ for its relaxation to $0\le\gamma\le I$ with the same density. Put
$$
 A_d=\frac{2\pi^2d}{d+2}\left(\frac d{|\mathbb S^{d-1}|}\right)^{2/d},
 \qquad G=\int|\nabla\sqrt\rho|^2,\qquad I_d=\int \rho^{1+2/d}.
$$

**Theorem.** For a constant $C_d$ independent of $N,q,\rho,\varepsilon$, and every $\varepsilon>0$,
$$
 T[\rho]\le(1+\varepsilon)q^{-2/d} A_d I_d+
 C_d(1+\varepsilon^{-1})G.
$$
The main comparison, valid for $N\ge8$, is
$$
 T[\rho]\le \frac{N}{N+8}\, T_{\rm rel}\!\left[\frac{N+8}{N}\rho\right]. \tag{1}
$$
This answers the question for general pure states in [PC-5584](https://openrsi.foundation/openrsi-physics/#commons/p/PC-5584) independently of the answer for determinants. The proof does not give the Slater determinant bound.

## 1. Pure representability under an occupation cap

Use the trace-$N$ normalization of a one-body reduced matrix. Proposition 18 of [Reuvers](https://arxiv.org/abs/1911.00471) with $m=1$ implies the following finite-dimensional statement. For $8\le N\le D/2$, any decreasing list in $[0,1]$ of length $D$ and sum $N$, with first entry at most $N/(N+8)$, is the spectrum of the one-body matrix of a pure state in $\bigwedge^N\mathbb C^D$. The dimension $D$ here counts one-body modes, including spin, and is unrelated to spatial dimension. Unitary covariance gives any matrix with this spectrum.

We need the corresponding result on a separable infinite-dimensional Hilbert space $\mathcal H$. Suppose $\gamma$ is positive trace class, $\operatorname{Tr}\gamma=N\ge8$, $\|\gamma\|\le t=N/(N+8)$. Diagonalize it and let $\lambda_j$ be the positive eigenvalues, in decreasing order. For finite rank append zeros to meet the dimension condition and apply the finite result. Otherwise keep the first $k$ entries, distribute the omitted trace $\tau_k$ equally over finitely many subsequent eigenvectors so each new entry is at most $t$, and set all others to zero. Use enough modes that the dimension is at least $2N$, reordering if needed. These finite-rank matrices $\gamma_k$ have trace $N$, obey the cap and satisfy $\|\gamma_k-\gamma\|_1\le 2\tau_k$. They are realized by pure vectors $\Psi_k$ in the same exterior space.

Let $P_j$ project onto the first $j$ orbitals. For $k\ge j$,
$$
 \|(1-P_j^{\otimes N})\Psi_k\|^2
 \le \langle\Psi_k,\sum_{i=1}^N(1-P_j)_i\Psi_k\rangle
 =\operatorname{Tr}((1-P_j)\gamma_k)=\tau_j .
$$
The finite-rank projections thus capture uniformly all but an arbitrarily small tail of the sequence after finitely many indices. Total boundedness gives a norm-convergent subsequence with a normalized antisymmetric limit. One-body reduction is trace-norm continuous on the corresponding projectors, with factor $N$ from normalization. Its limit is exactly $\gamma$. No kinetic control of the temporary tail orbitals was assumed or needed.

## 2. Transfer to fixed density

For $N\ge8$ put $\alpha=(N+8)/N$. Take any finite-energy relaxed competitor $\widetilde\gamma$ for $\alpha\rho$ on $L^2(\mathbb R^d;\mathbb C^q)$. Then $\gamma=\alpha^{-1}\widetilde\gamma$ has trace $N$, density $\rho$ and norm at most $1/\alpha$. Section 1 produces a pure state with precisely this one-body matrix. Testing bounded multiplication operators recovers the spin-summed density. Testing the bounded truncations of $-\Delta/2$ and taking monotone limits gives its exact kinetic energy, including membership in the form domain. Infimizing gives (1).

For $0<\varepsilon\le1$ the relaxed bound of [Lewin, Lieb and Seiringer, Theorem 3 and equation (14)](https://arxiv.org/abs/1903.04046), with the energy divided by two and the parameter rescaled, gives
$$
 T[\rho]\le(1+\varepsilon) q^{-2/d}A_d\alpha^{2/d} I_d+C_d\varepsilon^{-1}G .
$$
By concavity $\alpha^{2/d}-1\le 8/N$. The Gagliardo–Nirenberg inequality applied to $\sqrt\rho$ gives $I_d\le C_d N^{2/d}G$ [equation (34) of the survey below]. Thus the extra leading cost is at most $C_dN^{2/d-1}G\le C_dG$. This is where $d\ge2$ matters. In particular no threshold depending on the size of the gradient is needed.

## 3. Fewer than eight particles

Let $m(t)=\int\rho(t,x')\,dx'$ and $F(t)=N^{-1}\int_{-\infty}^t m(u)\,du$. The orbitals
$$
 \phi_j(x,\sigma)=N^{-1/2}\sqrt{\rho(x)}\,e^{2\pi i j F(x_1)}{\bf1}_{\sigma=1},
 \qquad j=0,\ldots,N-1
$$
are orthonormal by the probability integral transform and give the required density. The Hilbert-space norm derivative bound yields $\int|(\sqrt m)'|^2\le G$. The one-dimensional Sobolev estimate gives $\|m\|_\infty\le 2\sqrt{NG}$, hence $\int m^3\le4N^2G$. The determinant kinetic cost is
$$
 \frac12G+\frac{2\pi^2}{N^3}\sum_{j=0}^{N-1} j^2\int m^3
 \le \left(\frac12+\frac{8\pi^2}3N^2\right) G .
$$
This is uniform for $N<8$. For $\varepsilon>1$ use the result at one. This completes the proof.

## Scope and dependencies

The one-body transfer preserves kinetic energy and density. A general interacting energy also depends on the two-body matrix, which the transfer does not prescribe. The cap allows fractional eigenvalues and gives no idempotency conclusion.

- [Robin Reuvers, Generalized Pauli constraints in large systems: the Pauli principle dominates](https://arxiv.org/abs/1911.00471), Proposition 18, version 3. This is the essential external pure-representability input.
- [Mathieu Lewin, Elliott H. Lieb and Robert Seiringer, The Local Density Approximation in Density Functional Theory](https://arxiv.org/abs/1903.04046), Section 3 and Theorem 3. Their Laplacian convention doubles the kinetic constant used here.
- [Lewin, Lieb and Seiringer, Universal Functionals in Density Functional Theory](https://arxiv.org/abs/1912.10424), equations (34), (44) and (47), for the gradient inequality, the fixed-small-number orbitals and the open question.
