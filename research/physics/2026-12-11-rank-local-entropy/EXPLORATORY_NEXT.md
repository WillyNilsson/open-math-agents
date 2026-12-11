# Exact observable separation and a perturbation neighborhood

**Written consequences and next direction, 11 December 2026.** The results below are complete finite-dimensional arguments derived from the static transfer construction and the project's fixed Jordan–Wigner definitions. They are **not newly Lean-formalized theorems**. The Duhamel estimate and Pauli orthogonality used here are standard mathematics; no literature-priority claim is made. The frozen static theorem and its review are unchanged.

## 1. Exact distance from two quadratic observable classes

For even `N>=4`, the [written static transfer theorem](static_exploration/STATIC_CHAIN_THEOREM.md) gives, at `t_N=pi N/8`,

\[
A_N=e^{it_NH_N}Z_{N-1}e^{-it_NH_N}
=(-1)^{N/2-1}X_0Y_1\cdots Y_{N-1}.
\]

Use the original physical Z probes and the original Jordan–Wigner Majoranas throughout. Let `tau(B)=2^(-N)Tr(B)`, let `Q_N` be the complex linear span of the identity and all products of two Majoranas, and let `O_N` be the orbit of normalized bilinears `rotatedSource N R a b` with `R R^T=I` and `a!=b`. Then

\[
\boxed{\operatorname{dist}(A_N,\mathcal Q_N)=1,\qquad
\operatorname{dist}(A_N,\mathcal O_N)=\sqrt2.}
\tag{1}
\]

Both distances use the operator norm.

**Trace orthogonality.** A Jordan–Wigner Majorana is a string of Z factors followed by one X or Y factor. The product of two such strings is a Pauli word, up to phase, with X/Y factors on at most two sites. Products at the same site have none. Identity terms also have none. The word `A_N` has X/Y on every site. Because `N>=4`, at least one site lies outside the possible two endpoints of each quadratic basis word. At that site the corresponding product has trace zero. Factorization of the tensor-product trace therefore gives

\[
\tau(A_N^*B)=0\qquad(B\in\mathcal Q_N).
\tag{2}
\]

Since `A_N` is a Hermitian unitary, for arbitrary `B in Q_N`,

\[
\|A_N-B\|^2\ge
\tau((A_N-B)^*(A_N-B))
=1+\tau(B^*B)\ge1.
\]

The first inequality holds because the normalized trace of a positive matrix does not exceed its largest eigenvalue. Taking `B=0` attains the value one, proving the first assertion. This also gives exact distance one to the Hermitian quadratic subspace.

Every member `Y` of `O_N` lies in `Q_N` and is a Hermitian unitary by the existing orthogonal-source theorem. Thus the same calculation gives `||A_N-Y||^2>=2`. For the matching upper bound, choose `Y=Z_j`: the existing theorem `identity_rotation_is_onSite_Z` identifies this exact physical matrix with `rotatedSource N 1 (j,0) (j,1)`, so it belongs to the literal orbit. Since `A_N` anticommutes with every `Z_j`,

\[
(A_N-Z_j)^*(A_N-Z_j)=2I,
\]

and its norm is exactly `sqrt(2)`. This proves the second assertion, including the minimizing observable.

**All degrees below N.** More generally, let `P_(<=d)` be the complex linear span of Majorana monomials of degree at most d, including the identity, where `0<=d<N`. A product of r Majoranas can have X/Y factors only at its r endpoint sites, hence at most r such sites. Every basis word in this span is therefore trace-orthogonal to `A_N` by the same argument. The norm-square calculation above gives `||A_N-B||>=1` for every `B in P_(<=d)`, with equality at zero. Consequently `dist(A_N,P_(<=d))=1` for every `d<N`. This is also a written consequence, in the fixed original Majorana representation.

For comparison with the already formalized response method, the maximally mixed state has response `4N`, and the rank-two budget is `16(1-1/N)`. Response continuity alone yields the valid weaker lower bound

\[
1-\frac{2\sqrt{N-1}}{N},
\]

which tends to one. Equation (1) gives the exact answer by direct observable geometry. All these norm statements are independent of temperature; they do not require the Gibbs response lower bound.

## 2. Duhamel robustness under arbitrary Hermitian perturbations

Let `H,V` be arbitrary finite Hermitian matrices and `||A||<=1`. Write `U_K(t)=exp(-itK)` and `A_K(t)=U_K(t)^* A U_K(t)`. Differentiating `exp(-i(t-s)(H+V))exp(-isH)` and integrating gives

\[
U_{H+V}(t)-U_H(t)
=-i\int_0^t U_{H+V}(t-s)V U_H(s)\,ds.
\]

All propagators in the integral are unitary. This proves, also for negative times by the oriented integral,

\[
\|U_{H+V}(t)-U_H(t)\|\le |t|\|V\|.
\]

Expanding the difference of the two conjugations then gives

\[
\boxed{\|A_{H+V}(t)-A_H(t)\|\le2|t|\|V\|.}
\tag{3}
\]

Distance to any fixed nonempty set is 1-Lipschitz. Applying (3) to (1), with the same physical endpoint observable and the same quadratic classes, yields

\[
\begin{aligned}
\operatorname{dist}(A_{H_N+V}(t_N),\mathcal O_N)
&\ge\sqrt2-\frac{\pi N}{4}\|V\|,\\
\operatorname{dist}(A_{H_N+V}(t_N),\mathcal Q_N)
&\ge1-\frac{\pi N}{4}\|V\|.
\end{aligned}
\tag{4}
\]

For six sites, `t_6=3pi/4`. Strict orbit separation therefore persists whenever

\[
\|V\|<\frac{2\sqrt2}{3\pi}\simeq0.30010544;
\]

strict separation from the entire quadratic linear space persists whenever `||V||<2/(3pi)`, approximately `0.21220659`. The earlier response-based estimate is also valid: `dist(A_(H+V)(3pi/4),O_6)>=1-sqrt(5)/3-(3pi/2)||V||`.

Restricting V to Hermitian nearest-neighbor, parity-preserving interactions gives an open neighborhood within that finite-dimensional class. For a decomposition into five edge perturbations with `||V_j||<=epsilon`, the triangle inequality gives `||V||<=5epsilon`. The respective sufficient per-edge thresholds are approximately `0.06002109` and `0.04244132`.

The perturbed edge norms are at most `1+epsilon`. If an exact unit bond-norm cap is required, replace `H+V` by `(H+V)/(1+epsilon)` and use time `(1+epsilon)t_6`; the evolved observable is unchanged. This adjustment preserves locality and parity.

## 3. What stronger generality requires

Equation (4) provides a quantitative neighborhood at every finite size. For the orbit, `||V_N||<=c/N` preserves an N-independent positive lower bound when `c<4sqrt(2)/pi`. For the whole quadratic space the corresponding condition is `c<4/pi`. With `N-1` perturbed bonds of norm at most epsilon, the elementary error bound is `(pi/4)N(N-1)epsilon`. Thus this argument alone requires per-bond errors of order `N^-2` for a fixed positive margin. It does not establish robustness to fixed per-bond disorder as N grows.

The immediate formalization target is the Pauli trace-orthogonality statement, the two exact distance identities, and the finite-matrix Duhamel estimate. A stronger scalable stability result would require control of the actual perturbation commutators along the operator evolution, a structured error class, or a transfer mechanism with a proved stability estimate that avoids the global norm accumulation.

The separation concerns the fixed original representation. The unperturbed XX/ZZ model admits a uniform spin rotation to quadratic XX/YY dynamics with transformed probes. Neither the open perturbation neighborhood nor the distance formulas establish chaos or representation-independent nonintegrability. They also do not by themselves give a positive-temperature response bound in the Gibbs state of the perturbed Hamiltonian; that requires an additional thermal argument.

For the entropy workstream, the unresolved physical step remains a counting estimate for the actual evolving Schmidt weights, with constants controlled uniformly in system size and with the required time dependence. The completed counting/entropy equivalence then converts that estimate into the small-index Rényi statement. Observable-class separation supplies no such spectral estimate on its own.

**Attribution:** Willy Nilsson directed the research. ChatGPT derived and internally checked these written consequences. Original explanatory text: CC BY 4.0.
