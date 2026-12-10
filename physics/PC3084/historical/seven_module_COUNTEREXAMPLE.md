# PC-003084: a simpler counterexample to the registered quantitative scope

**Status:** written mathematical candidate, prepared after reading the official task package on 10 December 2026. This is not a completed Lean proof of `PC003084.thermalChaosCounterexample`, and it has no passing official checker verdict. The complete scalar window is checked in `ScalarWindow.lean`, using `TransferWindow.lean` and `TransferIndex.lean`; the conditional thermal trace cancellation is checked in `GibbsParity.lean`. Their build reports and the detailed coverage audit specify what has been formalized.

## Why the official formulation permits this simplification

The registered task defines extensivity by the upper bound `‖H_N‖ ≤ c_E N`. It does not impose a lower bound proportional to N. Its locality condition permits arbitrary supports of size at most a fixed k, with no spatial restriction. It does not require a nonzero coupling between every pair. Its early-scrambling hypothesis is the stated inverse-N exponential fit on a diverging positive-time window, with the signal tending uniformly to zero. It imposes no separate extensive operator-spreading or ergodicity requirement.

Consequently a short engineered transfer chain with spectator qubits satisfies the registered microscopic conditions. The mean-field complete-graph layer and the Gibbs charge-concentration estimates of the original manuscript are unnecessary for this registered version. The physical mechanism remains engineered transfer, with many spectator degrees of freedom. This limitation should be stated plainly in any submission and reviewed as a question about the scientific scope of the registered formulation.

## Construction and admissibility

Fix `T = 1`, `g = 4`, and let

\[
c=\log 2+\frac{\pi}{2},\qquad
n_N=2\left\lfloor\frac{\log N}{2c}\right\rfloor+1,\qquad m_N=n_N+1.
\]

Thus `n_N` is a positive odd integer and

\[
\left|n_N-\frac{\log N}{c}\right|\le 1.
\]

In particular `m_N = O(log N)` and `m_N ≤ N` for all sufficiently large N. Choose a fixed integer `N₀ ≥ 2` after which this holds. The finitely many cases `2 ≤ N < N₀` are defined instead by `H_N = 0`, with the first two Pauli-X probes. This finite modification has no effect on any eventual or asymptotic window condition.

For `N ≥ N₀`, take N qubits. On the first `m=m_N` sites define Jordan–Wigner operators

\[
c_\ell=\left(\prod_{r<\ell}Z_r\right)\frac{X_\ell-iY_\ell}{2},\qquad
w_\ell=\frac{g\sqrt{\ell(m-\ell)}}{m-1},
\]

and the Hamiltonian

\[
H_N=\sum_{\ell=1}^{m-1}w_\ell
 (c_\ell^\dagger c_{\ell+1}+c_{\ell+1}^\dagger c_\ell).
\]

The other `N-m` qubits are spectators. With this convention for `c_ℓ`, an edge term is `−w_ℓ(X_ℓX_{ℓ+1}+Y_ℓY_{ℓ+1})/2`. It is Hermitian, supported on two sites and has norm `w_ℓ`. Since `w_ℓ ≤ g`,

\[
\|H_N\|\le\sum_{\ell=1}^{m-1}w_\ell\le g(m-1)\le gN.
\]

Every norm-at-most-one operator `O_i` on one site intersects at most two edges, so

\[
\|[H_N,O_i]\|\le 2\sum_{\ell:\,i\text{ belongs to edge }\ell}\|h_\ell\|
\le 4g.
\]

This proves fixed locality `k=2`, the extensive upper bound with `c_E=g`, and the required uniform single-site commutator bound with `c_J=4g`. The small-N zero-Hamiltonian cases satisfy the same constants. All local dimensions equal 2. Choose `A_N=X_1` and `B_N=X_m`, which have norm one and act on distinct sites. The official `Family` allows the specified target site to depend on N; it could also be relabeled to a fixed target label by a permutation of the sites.

## Exact thermal correlator

The Jordan–Wigner operators satisfy the canonical anticommutation relations. The Heisenberg equation for this quadratic Hamiltonian closes on them:

\[
c_1(t)=\sum_{\ell=1}^m U_{1\ell}(t)c_\ell,
\qquad U(t)=e^{-itK},
\]

where K is the tridiagonal matrix with off-diagonal entries `w_ℓ`. For `n=m-1`, this matrix is `(2g/n)S_x` in the spin-`n/2` representation. The symmetric tensor subspace of n spin-halves gives an elementary derivation: evolving every spin-half by `exp[−i(gt/n)σ_x]` sends the all-up endpoint to the all-down endpoint with amplitude

\[
u(t)=U_{1m}(t)=(-i)^n\sin(gt/n)^n.
\]

Let `P=Z_1⋯Z_m`. Every `c_ℓ` with `ℓ<m` commutes with `X_m`, while

\[
[c_m,X_m]=-P,\qquad [c_m^\dagger,X_m]=P.
\]

Since `A_N=c_1+c_1^†` and n is odd, `\overline{u(t)}=-u(t)`. Therefore

\[
D_N(t)=[A_N(t),B_N]=-2u(t)P.
\]

The parity P is a Hermitian unitary and commutes with every hopping term, hence with `H_N` and its Gibbs state at every positive temperature. It follows directly, with no approximation to the Gibbs state, that

\[
\begin{aligned}
C_N(t)
&=\operatorname{Tr}\!\left(\rho_N^{1/2}D_N(t)^\dagger\rho_N^{1/2}D_N(t)\right)\\
&=4|u(t)|^2\operatorname{Tr}\rho_N
=4\sin(gt/n)^{2n}.
\end{aligned}
\]

Spectator factors cancel because the trace of the full density matrix is one. This identity holds at the fixed temperature `T=1` used below, and indeed at every positive temperature.

## Inverse-N exponential window

Set

\[
t_N=\frac{n_N\pi}{4g},\qquad
\Delta_N=\frac{n_N^{1/4}}{g},\qquad
a_N=4e^{-cn_N},\qquad \lambda=2g=8.
\]

The rounding bound gives, for every sufficiently large N,

\[
\frac{4e^{-c}}{N}\le a_N\le\frac{4e^c}{N}.
\]

The intervals are `[t_N−Δ_N,t_N+Δ_N]`. Their length is `2Δ_N→∞`, and their left endpoints tend to infinity because `n_N→∞` and `n_N^{1/4}=o(n_N)`. In particular they eventually lie above the fixed microscopic cutoff `t₀=1`.

For `t=t_N+s`, with `|s|≤Δ_N`, the angle is `π/4+gs/n_N` and its deviation from `π/4` is at most `n_N^{−3/4}`. For all sufficiently large N it belongs to `[π/6,π/3]`. On that interval the following explicit estimate holds:

\[
\left|\log\sin x-\log\sin(\pi/4)-(x-\pi/4)\right|
\le 4(x-\pi/4)^2.
\]

For completeness, `(log sin x)'=cot x`, `cot(π/4)=1`, and `cot'(x)=−1/sin²x`, whose absolute value is at most 4 on the interval. Apply the mean-value bound first to `cot`, then to the remainder after subtracting the tangent. The resulting remainder bound is valid on either side of the center.

Multiplying by `2n_N` yields a uniform logarithmic error bounded by

\[
\frac{8g^2s^2}{n_N}\le 8n_N^{-1/2}\longrightarrow0.
\]

Since `sin(π/4)^{2n_N}=2^{-n_N}` and `a_N exp(λt_N)=4·2^{-n_N}`, this proves the explicit relative bound

\[
\left|\frac{C_N(t_N+s)}{a_Ne^{\lambda(t_N+s)}}-1\right|
\le e^{8n_N^{-1/2}}-1\longrightarrow0
\]

uniformly for `|s|≤Δ_N`. This finite inequality and its general uniform-limit consequence are the parts addressed by `TransferWindow.lean`.

Finally, throughout the same interval,

\[
0\le C_N(t)\le
4\exp\!\left[-n_N\log2+2n_N^{1/4}+8n_N^{-1/2}\right]
\longrightarrow0.
\]

This establishes both uniform conditions in `HasEarlyScramblingWindow`, together with a positive fixed exponent, the inverse-N prefactors and the diverging positive-time windows. At `T=1`, the exponent is `8>2π`, using `π<4`.

## Relation to the official target and remaining formal work

The construction above supplies a written candidate for the entire registered counterexample alternative. It does not demonstrate extensive many-body scrambling, and it does not contradict the original MSS theorem under its factorization assumptions. Its relevance is that the registered hypotheses admit this engineered transfer window.

The scalar part is now assembled in `ScalarWindow.lean`: `PC3084.ScalarWindow.complete_scalar_window` proves all quantitative window conditions for the explicit function `4 sin(4t/n)^(2n)`. Its explicit choices use the odd logarithmic index, the inverse-N prefactor, a fixed positive microscopic cutoff, diverging duration, uniform relative approximation, and uniform smallness. `TransferIndex.lean` proves the rounding bound and its inverse-N and divergence consequences. `TransferWindow.lean` proves the finite relative error estimate and its uniform limit. `GibbsParity.lean` proves the finite-matrix trace reduction conditional on a conserved unitary parity and a scalar-times-parity commutator. These files compile under the official Lean 4.35.0/mathlib pins; the recorded axiom audit contains only `propext`, `Classical.choice`, and `Quot.sound`.

This does not close `PC003084.thermalChaosCounterexample`. A complete formal submission still needs to define the family in the official tensor-product basis; prove the operator embeddings, locality and norm bounds; establish the Jordan–Wigner evolution and spin-representation transition amplitude; identify the actual family correlator with the formalized scalar response, including the finite small-N patch; and apply the exact official checker to the resulting target proof. These bridges must be proved, not introduced as new axioms or bundled into an assumption equivalent to the target.

The original consolidated manuscript's complete-graph, energy-lower-bound and interacting-Gibbs construction is stronger in those microscopic respects. This supplement uses only the requirements actually present in the official registered formulation and is intended to make independent verification and future formalization smaller.
