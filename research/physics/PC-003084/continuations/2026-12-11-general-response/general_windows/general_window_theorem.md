# Exponential windows extracted from a general smooth rate profile

**11 December 2026.** This note gives a scalar theorem and its proof. The finite derivative estimates, conversion to relative error, absolute-time factorization, and bounded-calibration implication are verified in `TangentWindow.lean`. The explicit rounded sequence and the full asymptotic extraction theorem below are proved in prose, not yet in Lean. A physical model must separately establish the stated profile and uniform remainder. No new Physics Commons solution or priority claim is made by this note.

## The general mechanism

A positive response can have a curved logarithm and nevertheless approximate a pure exponential with vanishing relative error over intervals whose absolute lengths diverge. The relevant requirement is that its curvature becomes small sufficiently fast on the selected time scale. If the response also has an adjustable separation or chain-length parameter, its absolute-time exponential prefactor can be calibrated to inverse system size.

This is the mechanism behind both the already formalized engineered-chain example and the proposed homogeneous-chain example. It is an application of ordinary Taylor estimates. The value here is an explicit statement of all the simultaneous requirements, including the polynomial prefactor, integer rounding, uniformity, and the difference between absolute and relative window lengths.

## Theorem: extraction with a polynomial prefactor

Let \(\tau>0\), and let \(f\) be twice continuously differentiable on an open neighborhood of \(\tau\). Let \(b\) be locally Lipschitz there. Assume

\[
 f(\tau)<0,\qquad \lambda=f'(\tau)>0.
\]

Fix any real number \(p\), and set

\[
 J=\lambda\tau-f(\tau)>0.
\]

For all sufficiently large integers \(N\), define

\[
 d_N=\left\lfloor\frac{\log N-p\log\log N}{J}\right\rfloor,
 \qquad w_N=d_N^a,\quad 0<a<\tfrac12,
 \qquad t_N=\tau d_N.
\]

Finite small sizes may use any positive integer fallback. Suppose that a positive response \(C_N\) satisfies

\[
 \log C_N(t)
 =d_N f(t/d_N)+b(t/d_N)-p\log d_N+r_N(t)
 \tag{1}
\]

on \(|t-t_N|\le w_N\), with the **uniform** remainder condition

\[
 \eta_N:=\sup_{|t-t_N|\le w_N}|r_N(t)|\longrightarrow0.
 \tag{2}
\]

Then the explicitly defined prefactor

\[
 A_N=\exp(b(\tau))d_N^{-p}e^{-Jd_N}
 \tag{3}
\]

has all the following properties:

1. There are constants \(c_1,c_2>0\), independent of \(N\), such that \(c_1/N\le A_N\le c_2/N\) eventually.
2. The interval \([t_N-w_N,t_N+w_N]\) starts after every fixed time eventually, and its length \(2w_N\) tends to infinity.
3. Uniformly on the interval,
   \[
   C_N(t)=A_Ne^{\lambda t}(1+o(1)).
   \tag{4}
   \]
4. The maximum response on the interval tends to zero. More precisely,
   \[
   \frac{\log C_N(t)}{\log N}\longrightarrow-\gamma
   \quad\hbox{uniformly},\qquad
   \gamma=\frac{-f(\tau)}{\lambda\tau-f(\tau)}\in(0,1).
   \tag{5}
   \]

The model, temperature, and other fixed parameters may enter \(f,b,p\). The theorem only applies when those quantities remain fixed as \(N\) grows and the remainder is controlled as in (2). A sequence of pointwise asymptotic formulas does not supply (2).

## Proof

Write \(L_N=\log N\). Since \(\log L_N/L_N\to0\), integer rounding gives

\[
 \frac{d_N}{L_N}\longrightarrow\frac1J,
 \qquad d_N\longrightarrow\infty.
 \tag{6}
\]

The rounding error

\[
 q_N=L_N-p\log L_N-Jd_N
\]

lies in \([0,J)\). Equation (3) therefore implies the exact identity

\[
 NA_N=e^{b(\tau)}\left(\frac{L_N}{d_N}\right)^p e^{q_N}.
 \tag{7}
\]

The positive middle factor tends to \(J^p\) for every fixed real \(p\), and \(1\le e^{q_N}<e^J\). This proves the two-sided inverse-size bound. For example, sufficiently large \(N\) admits

\[
 \frac{e^{b(\tau)}J^p}{2N}
 \le A_N\le
 \frac{2e^{b(\tau)}J^p e^J}{N}.
\]

No convergence of \(NA_N\) is asserted: rounding can leave bounded oscillations.

Choose a compact interval inside the neighborhood of \(\tau\), and constants \(L,B\ge0\) so that

\[
 |f'(x)-f'(\tau)|\le L|x-\tau|,
 \qquad |b(x)-b(\tau)|\le B|x-\tau|
\]

there. The bounded second derivative of \(f\) gives the first inequality. Write \(t=\tau d_N+s\). Eventually \(|s|\le w_N\) implies \(t/d_N\) is in this compact interval, because \(w_N/d_N\to0\). The first-order Taylor estimate, even with its non-optimal constant, gives

\[
 \left|\log C_N(t)-\log A_N-\lambda t\right|
 \le L\frac{w_N^2}{d_N}
       +B\frac{w_N}{d_N}+\eta_N
 =:\delta_N\longrightarrow0.
 \tag{8}
\]

Here \(w_N^2/d_N=d_N^{2a-1}\to0\). Exponentiation yields the finite bound

\[
 \sup_{|t-t_N|\le w_N}
 \left|\frac{C_N(t)}{A_Ne^{\lambda t}}-1\right|
 \le e^{\delta_N}-1\longrightarrow0.
 \tag{9}
\]

Also \(w_N\to\infty\), while \(w_N/d_N\to0\), so \(t_N-w_N\to\infty\). Finally, using (8),

\[
 \log C_N(\tau d_N+s)
 =d_N f(\tau)-p\log d_N+b(\tau)+\lambda s+O(\delta_N).
\]

Division by \(\log N\), (6), and \(|s|\le w_N=o(d_N)\) prove (5) uniformly. Since \(f(\tau)<0\), this also proves uniform decay of the signal. The strict bounds on \(\gamma\) follow from \(J=-f(\tau)+\lambda\tau>-f(\tau)>0\). This completes the proof.

## What Lean checks here

`TangentWindow.lean` contains nine named theorems:

| Declaration | Verified content |
|---|---|
| `tangent_bound` | Derivative control on the complete segment implies a quadratic Taylor bound. |
| `scaled_tangent_bound` | Rescaling time produces a logarithmic error bounded by \(Lu^2/d\). |
| `log_profile_bound` | A locally controlled amplitude adds \(B|u|/d\). |
| `relative_error_of_log_error` | Positive quantities with logarithmic error \(\delta\) have relative error at most \(e^\delta-1\). |
| `exponential_profile_fit` | Finite exponential-profile approximation, including any real exponent \(p\). |
| `exponential_profile_uniform_fit` | One error bound holds for every point in the full window. |
| `absolute_time_factorization` | The centered exponential has prefactor (3) in absolute time. |
| `inverse_size_prefactor` | Bounded \(|Jd+p\log d-\log N|\) gives explicit inverse-size bounds. |
| `uniform_relative_limit` | Uniform logarithmic error tending to zero implies uniform relative error tending to zero. |

The Lean file does not yet verify (6) for the explicit floor/log-log sequence, the full theorem as one assembled statement, or a new Hamiltonian realization. These are separate from the finite analytic claims that compile. The formal hypotheses remain visible and are not replaced with the desired exponential approximation as an assumption.

## The two existing profiles

For the engineered transfer chain with coupling convention \(g\),

\[
 C_d(t)=4\sin(gt/d)^{2d},\quad
 f(x)=2\log\sin(gx),\quad b(x)=\log4,\quad p=0.
\]

At \(\tau=\pi/(4g)\), this gives \(\lambda=2g\), \(f(\tau)=-\log2\), and \(J=\log2+\pi/2\). Restricting lengths to positive odd integers changes the bounded rounding error but not the argument. The previously completed physical proof uses \(g=4\).

For the homogeneous-chain candidate, write \(x=t/d\) and

\[
 \alpha(x)=\operatorname{arcosh}\frac1{2gx},\qquad
 f(x)=2\bigl(\tanh\alpha(x)-\alpha(x)\bigr),\quad
 b(x)=\log\frac{16s_0^2}{\pi\tanh\alpha(x)},\quad p=1,
\]

in the region \(0<2gx<1\). At \(\tau=(2g\cosh\alpha)^{-1}\),

\[
 \lambda=4g\sinh\alpha,\quad J=2\alpha,\quad
 \gamma=1-\frac{\tanh\alpha}{\alpha}.
\]

This recovers exactly the earlier proposed \(-\log\log N\) correction and prefactor. The Bessel expansion behind this profile is classical; the finite thermal identity, boundary estimates, and uniform remainder are the additional physical obligations. The new scalar formalization does not discharge those obligations by itself.

## Window width and interpretation

The construction uses \(w_N\to\infty\) with \(w_N/\sqrt{d_N}\to0\). Consequently its length is a vanishing fraction of both \(d_N\) and the central time. It does not show exponential behavior over a fixed fraction of a logarithmic propagation time.

When \(f''(\tau)\ne0\), a matching restriction follows for this mechanism. Suppose \(w_N/d_N\to0\) and a uniform affine approximation to \(\log C_N\) has error tending to zero on the window. The second difference between its two endpoints and midpoint eliminates every affine function. Taylor's theorem gives

\[
 d_N\left[f(\tau+w_N/d_N)+f(\tau-w_N/d_N)-2f(\tau)\right]
 =\bigl(f''(\tau)+o(1)\bigr)\frac{w_N^2}{d_N}.
\]

The corresponding second difference of \(b\) tends to zero by continuity, and that of the uniform remainder is \(o(1)\). Thus a uniformly vanishing affine-fit error forces \(w_N^2/d_N\to0\). This necessity is a prose proof for the stated profile class. It is not a no-go theorem for arbitrary Hamiltonians, and it does not apply when the relevant curvature vanishes without further analysis.

An apparent positive time slope obtained this way is a local derivative of a curved rate profile. The distinction between transport-front growth and operator-size growth already appears in the literature. This theorem specifies a general way to satisfy a narrow quantitative window definition; it supplies no new diagnosis of interacting chaos.

## Sources and attribution

- The finite proofs use the mean-value and real-exponential results in [Mathlib](https://github.com/leanprover-community/mathlib4/tree/56a005855ea17e0b0958f73ec801ae140b0a1679), pinned to the same revision as the submitted package.
- [NIST DLMF §10.19](https://dlmf.nist.gov/10.19), especially 10.19.3, supplies the classical Bessel large-order profile. Its pointwise statement alone does not supply the uniform moving-window error.
- [Khemani, Huse and Nahum (2018)](https://arxiv.org/abs/1803.05902) study velocity-dependent rates in chaotic and integrable systems. Our fixed-separation local time slope is a different derivative from a rate along a moving ray.
- [Lucas (2019)](https://arxiv.org/abs/1809.07769) treats operator size at finite temperature and the distinction between individual response channels and collective growth.

ChatGPT developed the proofs, code and internal review. Willy Nilsson directed the project. Original code is Apache-2.0; original explanatory text is CC BY 4.0, consistent with the existing public package.
