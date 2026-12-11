# Static nearest-neighbor transfer with an extensive thermal response

**Written mathematical completion, 11 December 2026.** This note gives a family of actual, time-independent, nearest-neighbor, two-body spin Hamiltonians. At an explicit time proportional to the chain length, one on-site density becomes a full-support Pauli string. Its collective regularized response in the Gibbs state of that same Hamiltonian has a positive, temperature-dependent lower bound proportional to the chain length. The comparison with the formal quadratic-orbit budget is therefore quantitative.

The theorem for arbitrary even length is written mathematics. The finite matrix diagnostics are separate evidence and do not prove the universal statement. The construction uses the established engineered perfect-transfer coupling profile of Christandl et al. [1]. No literature-priority, chaotic-dynamics, or optimal-time claim is made.

## 1. Statement

Let N≥2 be even, label sites0,…,N−1, and set

\[
G_j=\begin{cases}X_jX_{j+1},&j\text{ even},\\Z_jZ_{j+1},&j\text{ odd},\end{cases}
\qquad
 g_j=\frac2N\sqrt{(j+1)(N-1-j)},\qquad
 H_N=\sum_{j=0}^{N-2}g_jG_j.
\tag{1}
\]

Identity factors on other sites are implicit. Every term is Hermitian and supported on two adjacent sites. Since `(j+1)+(N−1−j)=N`, the arithmetic-geometric mean inequality gives `0<g_j≤1`. At most two terms meet a site, so the sum of incident interaction norms is at most2, uniformly in N. Every term preserves `Z_0…Z_(N−1)`.

The couplings are engineered and depend on N. In particular, the endpoint coupling tends to zero as N grows; no positive size-independent lower bound on every coupling is claimed.

Define

\[
t_N=\frac{\pi N}{8},\qquad
 A_N=e^{it_NH_N}Z_{N-1}e^{-it_NH_N}.
\]

Then

\[
\boxed{A_N=(-1)^{N/2-1}X_0Y_1\cdots Y_{N-1}.}
\tag{2}
\]

For every real inverse temperature β, let

\[
\rho_{N,\beta}=\frac{e^{-\beta H_N}}{\operatorname{Tr}e^{-\beta H_N}},\qquad
 S_{N,\beta}(A)=\sum_{j=0}^{N-1}\operatorname{Re}\operatorname{Tr}
 (\sqrt\rho[A,Z_j]^\dagger\sqrt\rho[A,Z_j]).
\]

The actual thermal response satisfies

\[
\boxed{8+4(N-2)\operatorname{sech}(2|\beta|)
 \le S_{N,\beta}(A_N)\le4N.}
\tag{3}
\]

At β=0, it is exactly4N. Thus at every fixed finite temperature, the lower bound is extensive in N. The evolution time is linear in N; this is consistent with finite-speed propagation.

## 2. Exact closed operator chain

Set `P_0=Z_(N−1)` and recursively

\[
P_{r+1}=iG_{N-2-r}P_r,\qquad0\le r\le N-2.
\tag{4}
\]

The Pauli multiplication rules give the following explicit formulas, where factors to the left of the displayed support are identities:

\[
P_r=(-1)^{\lfloor r/2\rfloor}
\begin{cases}
 Z_{N-1-r}Y_{N-r}\cdots Y_{N-1},&r\text{ even},\\
 X_{N-1-r}Y_{N-r}\cdots Y_{N-1},&r\text{ odd}.
\end{cases}
\tag{5}
\]

Each `P_r` is a Hermitian unitary. A generator `G_j` commutes with `P_r` except when `j=N−2−r` or `j=N−1−r`, whenever those indices lie in the chain. For the forward generator, (4) gives `iG_(N−2−r)P_r=P_(r+1)`. For the backward generator, `P_r=iG_(N−1−r)P_(r−1)` and `G_j²=I` give `iG_(N−1−r)P_r=−P_(r−1)`. These assertions can also be read directly from (5): all overlaps outside the moving endpoint produce zero or two local anticommutations.

The symmetry `g_j=g_(N−2−j)` therefore gives

\[
i[H_N,P_r]=2g_rP_{r+1}-2g_{r-1}P_{r-1},
\tag{6}
\]

with terms outside0,…,N−1 omitted. Hence the span of these N actual operators is invariant under the Heisenberg generator.

Put `m=N−1`, `θ=4t/N`, and

\[
c_r(t)=\sqrt{\binom mr}(\sin\theta)^r(\cos\theta)^{m-r}.
\tag{7}
\]

Direct differentiation, using

\[
\sqrt{r(m-r+1)}\sqrt{\binom m{r-1}}=r\sqrt{\binom mr},
\quad
\sqrt{(r+1)(m-r)}\sqrt{\binom m{r+1}}=(m-r)\sqrt{\binom mr},
\]

gives `c'_r=2g_(r−1)c_(r−1)−2g_r c_(r+1)`, including both endpoints. No division by sine or cosine is needed: differentiate the powers directly, so the identities also hold at their zeros. Also `c_0(0)=1` and all other initial coefficients vanish. By uniqueness of the finite-dimensional linear ODE,

\[
e^{itH_N}Z_{N-1}e^{-itH_N}=\sum_{r=0}^{N-1}c_r(t)P_r.
\tag{8}
\]

At `t=t_N`, θ=π/2; only `r=N−1` survives. Formula(5) gives(2). This is the familiar perfect-transfer spin representation, realized here in a closed Pauli-operator subspace rather than a single-excitation state space [1].

## 3. Thermal lower bound in the same Hamiltonian

The final Pauli string A anticommutes with every target Z_j, so `[A,Z_j]=2AZ_j`. Let `U_j=AZ_j`. It is unitary, even though it is anti-Hermitian. By the previously proved sharp finite-matrix Gibbs inequality [2],

\[
\operatorname{Re}\operatorname{Tr}(\sqrt\rho U_j^\dagger\sqrt\rho U_j)
\ge\operatorname{sech}\left(\frac{|\beta|}{2}\|[H_N,U_j]\|\right).
\tag{9}
\]

A anticommutes with `G_0` and commutes with every other term. A target `Z_j` anticommutes with exactly the even-edge XX generator on its pair `(2q,2q+1)`, and commutes with the ZZ terms. Therefore `U_0` and `U_1` commute with H_N. Their affinities are exactly1, since they commute with the matrix exponential and its positive square root.

For either site in pair q≥1, U_j anticommutes with `G_0` and `G_(2q)` and commutes with all remaining terms. Thus

\[
\|[H_N,U_j]\|\le2(g_0+g_{2q})\le4.
\tag{10}
\]

Multiplying the two exact affinities and the remaining N−2 lower bounds by4 proves(3). The upper bound follows from unitary affinity≤1, or from the all-state operator-norm bound for each commutator.

Keeping the individual couplings gives the stronger pair-resolved estimate

\[
S_{N,\beta}(A_N)\ge
8+8\sum_{q=1}^{N/2-1}\operatorname{sech}(|\beta|(g_0+g_{2q})).
\tag{11}
\]

The uniform bound(3) suffices for the family-level conclusions.

## 4. Separation from the quadratic density orbit

The completed Lean rank theorem [3] proves, for every density matrix and every orthogonally rotated normalized Majorana bilinear Y,

\[
S_{N,\beta}(Y)\le16(1-1/N).
\tag{12}
\]

Let `L_N(β)=8+4(N−2)sech(2|β|)`. The previously formalized continuity theorem [4] then gives

\[
\boxed{
\|A_N-Y\|\ge
\frac{\sqrt{L_N(\beta)}-4\sqrt{1-1/N}}{2\sqrt N}.
}
\tag{13}
\]

When the right-hand side is positive, it supplies a robust exclusion of the whole specified orbit. This does not concern arbitrary linear combinations of quadratic observables.

For every fixed finite β, (3) eventually exceeds(12). A simple sufficient size condition is the even integer `N≥2+2cosh(2|β|)`, because then `L_N≥16>16(1−1/N)`. Moreover the lower bound in(13) tends to `sqrt(sech(2|β|))>0` as even N tends to infinity.

At every temperature T≥2 (β=1/T), there is strict separation for all even N≥4. Indeed `cosh(1)<2`, so `L_N>2N+4`. The difference between `2N+4` and `16(1−1/N)` is `2(N−2)(N−4)/N≥0`.

For N=6, T=2, (3) gives `S≥8+16sech(1)≈18.368868`, against the bound `40/3≈13.333333`. The finite numerical calculation gives approximately21.846304 for the actual response; that numerical value is a diagnostic rather than an exact certificate.

## 5. Verification and interpretation

`verify_static.py` checks the Pauli closure using exact integer phases for N=2,4,6,8. It separately constructs the full2^N matrices, diagonalizes the actual Hamiltonian, compares the full evolution to(8) at four times, and evaluates the actual Gibbs response at six inverse temperatures. Every assertion passed. The largest observed transfer Frobenius error was below2e−13. These small errors concern floating-point diagnostics; the universal statement follows from the written argument.

This family is explicitly engineered and analytically solvable on the relevant operator subspace. The result establishes an extensive response and a quantitative separation from the standard fermionic density-bilinear orbit under a static spatially local Hamiltonian. It does not establish chaos or distinguish the model from every possible alternative free-particle representation. A change of fermionic variables can change which observables count as local densities or low-degree operators.

## Sources and attribution

1. M. Christandl, N. Datta, A. Ekert and A. J. Landahl, *Perfect state transfer in quantum spin networks*, Phys. Rev. Lett.92,187902(2004), [arXiv:quant-ph/0309131v2](https://arxiv.org/abs/quant-ph/0309131v2), engineered-chain spin representation. The preprint was read; the perfect-transfer mechanism and square-root coupling profile are established prior work.
2. [Completed Gibbs matrix theorem](../../PC-003084/continuations/2026-12-11-formal-completions/thermal_matrix/README.md).
3. [Completed arbitrary-rank response bound](../sharp_rank/README.md).
4. [Completed response continuity theorem](../../PC-003084/continuations/2026-12-11-formal-completions/rank_formal/STABILITY.md).

Willy Nilsson directed the research. ChatGPT performed the derivation, implementation and internal checks. Original text: CC BY4.0; code: Apache-2.0. External acceptance and literature priority are not claimed.
