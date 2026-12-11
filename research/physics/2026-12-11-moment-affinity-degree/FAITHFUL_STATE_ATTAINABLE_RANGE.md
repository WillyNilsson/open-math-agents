# Exact attainable affinity range at fixed second and fourth log-gap moments

**Written mathematical result only.** Strict convexity, state-pair extremizer constructions and the complete moment-realization range are written results here. The underlying state-pair envelope and fourth-moment bridge are separately Lean verified in `faithful_states/FaithfulFourth.lean`. The formal status of exported statements must be read from the separate verification receipts.

Research direction: Willy Nilsson. Mathematical derivation and independent checks: ChatGPT. Date: 11 December 2026.

## Definitions and theorem

Let `rho,sigma` be positive-definite density matrices on the same finite-dimensional Hilbert space, with natural logarithms. Write

\[
X=\log\rho,\qquad Y=\log\sigma,\qquad L=X-Y,
\qquad T=X^2-2XY+Y^2,
\]

\[
M=\tfrac12\operatorname{Tr}[(\rho+\sigma)L^2],
\qquad
N=\tfrac12\operatorname{Re}\operatorname{Tr}
(\rho TT^\dagger+\sigma T^\dagger T),
\qquad
\mathcal A=\operatorname{Tr}(\sqrt\rho\sqrt\sigma).
\]

Allowing arbitrary finite dimension, the feasible moment pairs are `(0,0)` and all `M>0,N>=M^2`.

- If `M=N=0`, the only affinity is `A=1`.
- If `M>0,N=M^2`, the only affinity is `A=sech(sqrt(M)/2)`.
- If `M>0,N>M^2`, the exact attainable affinity range is

\[
\boxed{\left(
\operatorname{sech}(\sqrt M/2),\quad
1-\frac{M^2}{N}
\left[1-\operatorname{sech}\left(\frac12\sqrt{N/M}\right)\right]
\right].}
\tag{1}
\]

The lower endpoint is an unattained infimum, and the upper endpoint is attained by faithful qubit states. The statement concerns the union over finite dimensions; it makes no assertion about the exact range at each fixed dimension.

## 1. Spectral reduction and the envelope

For spectral decompositions of `rho,sigma`, let `p_i,q_j>0` be their eigenvalues, let `c_ij` be the squared overlaps of their orthonormal eigenvectors, and define

\[
w_{ij}=\frac{p_i+q_j}{2}c_{ij},\qquad
z_{ij}=\log p_i-\log q_j,\qquad y_{ij}=z_{ij}^2.
\]

These are normalized nonnegative weights. Direct spectral expansion gives

\[
M=\sum w_{ij}y_{ij},\qquad
N=\sum w_{ij}y_{ij}^2,\qquad
\mathcal A=\sum w_{ij}f(y_{ij}),
\quad f(y)=\operatorname{sech}(\sqrt y/2).
\tag{2}
\]

For the fourth-moment identity, use

\[
\langle i|T|j\rangle=(\log p_i-\log q_j)^2\langle i|j\rangle.
\]

The moment inequality `N>=M^2` is Cauchy-Schwarz for these normalized weights. The lower overlap bound follows by Jensen for `f`. Convexity of

\[
h(y)=\frac{1-f(y)}y,\qquad h(0)=\frac18,
\]

and Jensen under the size-biased weights `w_ij*y_ij/M` give, for `M>0`,

\[
1-\mathcal A\ge M h(N/M)
=\frac{M^2}{N}\left[1-f(N/M)\right].
\tag{3}
\]

This gives both endpoints displayed in (1). The thermal block proof in the companion research review is an independent way to obtain the same envelope.

## 2. Strictness of the lower endpoint

For the unscaled function `F(u)=sech(sqrt(u))`, the second derivative on `u>0` is

\[
F''(u)=\frac{G(\sqrt u)}{4(\sqrt u)^3\cosh^3(\sqrt u)},
\qquad
G(x)=x\sinh^2x-x+\sinh x\cosh x.
\]

The exact derivative is

\[
G'(x)=3\sinh^2x+2x\sinh x\cosh x.
\tag{4}
\]

The coefficient in (4) is **three**, not four. Since `G(0)=0` and `G'(x)>0` for `x>0`, `F''(u)>0` for `u>0`. Thus `f(y)=F(y/4)` is strictly convex in the positive interior. It is continuous at zero with `f(0)=1`; convexity extends to the closed half-line. Equality in a convexity inequality involving zero and a positive point would force linearity on that segment, contradicting strict convexity in its positive interior. Therefore `f` is strictly convex on the full nonnegative half-line.

Equality in Jensen in (2) requires the squared log gap to be constant on the positive-weight support. This is equivalent to `N=M^2`. Hence the lower bound is never attained if `N>M^2`.

If `N=M^2`, the same observation shows `A=f(M)` for every realizing pair. A reversed binary pair realizes this singleton. If `M=0`, every active gap is zero, so `N=0`; equivalently, positivity of the density matrices and the definition of `M` give `L=0`, hence `rho=sigma` and `A=1`.

## 3. An approximating sequence with the moments exactly fixed

Fix `M>0,N>M^2` and put `delta=N-M^2>0`. For any real number

\[
b>M+\frac{\delta}{M},
\]

define

\[
t=b-M>\delta/M,\qquad
a=M-\frac{\delta}{t}>0,
\qquad
p=\frac{t^2}{t^2+\delta},\qquad
q=\frac{\delta}{t^2+\delta}.
\]

Then `p,q>0`, `p+q=1`, and

\[
pa+qb=M,
\qquad
p(a-M)^2+q(b-M)^2=\delta.
\]

Consequently `pa^2+qb^2=M^2+delta=N`. The affinity associated with this two-point squared-gap law is

\[
\mathcal A_b=p f(a)+q f(b).
\tag{5}
\]

As `b` tends to infinity, `t` tends to infinity, `a` tends to `M`, `p` tends to one, and `q` tends to zero. Since `0<f<=1`,

\[
\mathcal A_b\longrightarrow f(M).
\]

Every finite member of this sequence has the moments exactly equal to the prescribed `M,N`.

### Faithful realization of each member

For `u>0`, write

\[
s_u^\pm=\frac{e^{\pm\sqrt u/2}}{2\cosh(\sqrt u/2)}.
\]

Take the commuting four-state pair

\[
\rho_b=\operatorname{diag}(p s_a^+,p s_a^-,q s_b^+,q s_b^-),
\qquad
\sigma_b=\operatorname{diag}(p s_a^-,p s_a^+,q s_b^-,q s_b^+).
\tag{6}
\]

Every eigenvalue is strictly positive and the traces are one. The common weights `p` and `q` cancel in the corresponding log ratios. The log gaps are `+sqrt(a),-sqrt(a),+sqrt(b),-sqrt(b)` with symmetrized weights `p/2,p/2,q/2,q/2`. Thus the actual matrix quantities are exactly `M,N` and (5). This proves the claimed lower infimum within faithful finite-dimensional states.

## 4. Attainment of the upper endpoint

Set

\[
\Omega=\sqrt{N/M},\qquad r=M^2/N\in(0,1],
\qquad s^\pm=\frac{e^{\pm\Omega/2}}{2\cosh(\Omega/2)}.
\]

The faithful qubit states

\[
\rho_*=\operatorname{diag}(s^+,s^-),\qquad
\sigma_*=U_r\rho_*U_r^\dagger,
\quad
U_r=\begin{pmatrix}\sqrt{1-r}&i\sqrt r\\i\sqrt r&\sqrt{1-r}\end{pmatrix}
\tag{7}
\]

have a squared-gap law with weight `1-r` at zero and weight `r` at `Omega^2`. They therefore satisfy

\[
M=r\Omega^2,\qquad N=r\Omega^4,
\qquad
\mathcal A_*=1-r+r\operatorname{sech}(\Omega/2).
\]

This is the upper endpoint of (1). When `N>M^2`, `0<r<1`, and these states are noncommuting. When `N=M^2`, `r=1`, and (7) is the reversed binary pair.

## 5. Every intermediate affinity is attained

If two state pairs `(rho_1,sigma_1)` and `(rho_2,sigma_2)` have the same moment pair `(M,N)`, then, for `0<lambda<1`, the common-weight direct sums

\[
\rho=\lambda\rho_1\oplus(1-\lambda)\rho_2,
\qquad
\sigma=\lambda\sigma_1\oplus(1-\lambda)\sigma_2
\tag{8}
\]

are faithful density matrices. In each block, the logarithmic shift by the common weight cancels from the log gap. Thus `M,N` are preserved, while affinity is the linear interpolation

\[
\mathcal A=\lambda\mathcal A_1+(1-\lambda)\mathcal A_2.
\]

For any proposed affinity strictly between `f(M)` and the upper endpoint `U`, choose a finite `b` so large that `A_b` is below it. Mix the pair (6) with the upper-extremizing pair (7), with the unique mixing weight giving the proposed affinity. Both weights are strictly between zero and one. The endpoint `U` is supplied directly by (7). No smaller value is possible by Jensen, and equality at the lower endpoint is excluded by Section 2. This completes the exact-range proof.

## Interpretation and priority

The extra fourth moment improves the attainable upper bound on affinity, while it does not improve the lower bound when arbitrary finite dimension is allowed: it converts that lower value from an attainable minimum to an unattained infimum if `N>M^2`. In terms of Hellinger deficit `1-A`, the endpoint roles reverse.

The spectral distributions and transfer of standard quantum divergences are established Nussbaum-Szkoła/Petz machinery. Sharp finite-support moment and divergence optimization also has extensive prior literature. The companion research review lists the primary sources inspected. This complete explicit range has been derived here, but its literature priority remains unestablished.
