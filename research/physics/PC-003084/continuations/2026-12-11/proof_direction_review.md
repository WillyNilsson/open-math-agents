# Next proof direction: a homogeneous connected chain and a precise limitation

**Status: exploratory research note, 11 December 2026 (Stockholm).** The frozen PC-3084 sources were read but not modified. The completed registered counterexample remains the only locally comparator-accepted result discussed here. The finite-fermion identities below have been derived algebraically and checked numerically; the proposed homogeneous-chain theorem and its asymptotic estimates have **not** been verified in Lean or independently reviewed. There is no novelty claim.

## Recommendation

The strongest clean next target is a **homogeneous open XX chain with every nearest-neighbor bond equal to a fixed positive constant**. Use local Pauli-Z probes in the bulk, separated by order `log N`. This removes inert sites, engineered bond weights, small connecting bonds, and a subextensive energy scale at once. The Hamiltonian is the restriction of one fixed translation-invariant bulk interaction; only the selected probe separation and observation window depend on size.

The proposed result is stronger than adding a small perturbation to the proved construction, but it remains an integrable transport example. It would demonstrate that the registered numerical window can arise from an ordinary ballistic front, and does not diagnose chaotic or extensive scrambling. A complementary elementary bound below makes that limitation quantitative at every time.

## 1. Which apparent upgrades are mostly cosmetic?

| Modification | What it establishes | What it leaves unchanged |
|---|---|---|
| Tile the system with independent engineered blocks | Every site can have nontrivial local dynamics; the energy norm can be extensive | The chosen correlator factors exactly; no interblock information propagation. This is a straightforward tensor-product extension. |
| Join blocks by positive bonds that tend sufficiently rapidly to zero with N | The interaction graph is connected at every finite N | On the observation window the dynamics can remain asymptotically disconnected. Graph connectivity alone does not establish robust participation. |
| Add the manuscript's `J Q²/N` interaction | Nonzero all-pair interactions and an extensive energy scale | The block charges remain conserved. Its mean-field charge modulation was already analyzed in the manuscript; formalizing it is useful coverage, not a new conceptual resolution. |
| Uniform open XX chain, fixed bond g | All sites lie in one connected chain with bonds bounded below independently of N | Still free-fermion/integrable; this is the clean proposed next theorem, not an interacting-chaos theorem. |

The ordinary perturbation argument does not prove fixed-strength robustness. For `H'=H+δH`, unit-norm A and B give

\[
\|[A_{H'}(t),B]-[A_H(t),B]\|\le4|t|\|\delta H\|.
\]

If the signal is `C≈N^{-γ}` at logarithmic times, an error estimate of this form is relatively small in the commutator only when `||δH|| log N=o(N^{-γ/2})`. With `δH=ε_N V_N`, `||V_N||=O(N)`, this method requires a vanishing ε_N. This is a limitation of that perturbation proof, **not** a no-go theorem for genuinely interacting models. Gibbs-state control is an additional requirement.

Also, “every pair has a coupling bounded below independently of N” is generally incompatible with the local-bound premise. For the canonical ZZ model,

\[
H=\sum_{i<j}J_{ij}Z_iZ_j,
\qquad \|[H,X_i]\|=2\sum_{j\ne i}|J_{ij}|.
\]

A uniform positive lower bound on all these pair coefficients forces this norm to grow with N. Fixed bonds on a bounded-degree connected graph are the meaningful nonvanishing-coupling requirement here.

## 2. Proposed homogeneous-chain theorem

Fix `g>0`, a finite positive temperature `T`, and any prescribed apparent rate `λ>0`. Put

\[
\alpha=\operatorname{arsinh}(\lambda/(4g)),\qquad \beta=1/T.
\]

On N qubits use the open chain

\[
H_N=g\sum_{r=1}^{N-1}(c_r^\dagger c_{r+1}+c_{r+1}^\dagger c_r)
    =-\frac g2\sum_{r=1}^{N-1}(X_rX_{r+1}+Y_rY_{r+1}),
\]

where the spin sign matches the Jordan–Wigner convention in the frozen code. All bonds have magnitude g. Every site participates. A product of Bell states on disjoint adjacent pairs has energy expectation `g floor(N/2)`; cross-pair bond expectations vanish. Consequently

\[
g\lfloor N/2\rfloor\le\|H_N\|\le g(N-1),
\qquad \|[H_N,O_i]\|\le4g\|O_i\|.
\]

Thus the energy norm is genuinely extensive and the all-probe local bound stays uniform. The already formalized, looser bounds `2gN` and `8g` would also suffice.

Eventually choose

\[
d_N=\left\lfloor\frac{\log N-\log\log N}{2\alpha}\right\rfloor,
\qquad i_N=\lfloor N/3\rfloor,\quad j_N=i_N+d_N,
\]

with any valid adjacent-probe fallback for finitely many small sizes. Let `A=Z_i`, `B=Z_j`. Define

\[
t_N=\frac{d_N}{2g\cosh\alpha},\qquad
\Delta_N=\frac{d_N^{1/4}}{4g}.
\]

The derivation below yields the candidate uniform asymptotic formula

\[
C_N(t)=a_N e^{\lambda t}(1+o(1)),\qquad
a_N=\frac{16s_0^2}{\pi d_N\tanh\alpha}\,e^{-2\alpha d_N},
\quad |t-t_N|\le\Delta_N,
\tag{1}
\]

where

\[
s_0=\frac1{2\pi}\int_{-\pi}^{\pi}\frac{dk}{2\cosh(\beta g\cos k)}>0.
\]

Here `a_N=Θ(N^{-1})`, the window duration diverges, and its maximum signal tends to zero. Choosing `λ>2πT` would therefore establish the same registered numerical counterexample with a fixed, homogeneous, connected Hamiltonian. For example, `g=T=1`, `α=arsinh 2`, gives `λ=8`.

The Hamiltonian family itself does not depend on λ or T. The probe separation depends on λ; the thermal prefactor depends on T. Probe locations may vary with N in the registered formulation. Merely renaming these probes as sites 1 and 2 would not remove that geometric dependence.

## 3. Exact finite-temperature identity: constants and positivity

Let h be any finite Hermitian one-particle matrix, `H=dΓ(h)`, and `ρ=e^{-βH}/Tr(e^{-βH})`. Set

\[
F=(1+e^{\beta h})^{-1},\qquad S=(2\cosh(\beta h/2))^{-1}.
\]

For every one-particle matrix K, direct calculation in the occupation basis of h gives

\[
\operatorname{Tr}(\rho^{1/2}d\Gamma(K)^\dagger\rho^{1/2}d\Gamma(K))
=|\operatorname{tr}(FK)|^2+\operatorname{tr}(SK^\dagger SK).
\tag{2}
\]

To check (2), diagonalize h. For `E_ab=c_a†c_b`, the regularized inner product is

\[
\langle E_{ab},E_{cd}\rangle_\rho
=\delta_{ab}\delta_{cd}f_af_c+\delta_{ac}\delta_{bd}s_as_b,
\qquad s_a^2=f_a(1-f_a).
\]

Summing against the entries of K proves (2); the diagonal case gives `f_a²+s_a²=f_a`. This is a finite-dimensional calculation, not an infinite-temperature approximation.

Write `u=e^{iht}e_i`, `e=e_j`, and `z=⟨u,e⟩=(e^{-iht})_{ij}`. The density-probe commutator is

\[
D=[Z_i(t),Z_j]=4d\Gamma(K),\qquad
K=z|u\rangle\langle e|-\bar z|e\rangle\langle u|.
\]

With `q=⟨e,Fu⟩`, `v=⟨e,Su⟩`, equation (2) expands exactly to

\[
C_N(t)=16\left[4(\operatorname{Im}(zq))^2+
2|z|^2S_{ii}S_{jj}-2\operatorname{Re}(z^2v^2)\right].
\tag{3}
\]

The identity `⟨u,Su⟩=S_ii` uses `[S,h]=0`. In particular,

\[
\left|\frac{C_N(t)}{|z|^2}-32S_{ii}S_{jj}\right|
\le64|q|^2+32|v|^2\quad(z\ne0).
\tag{4}
\]

For the uniform chain `||h||≤2g`, positivity also gives the finite-size lower bound

\[
C_N(t)\ge\frac8{\cosh^2(\beta g)}|z|^2(1-|z|^2).
\]

This follows from `S≥(2cosh(βg))^{-1}I` and `tr(K†K)=2|z|²(1-|z|²)`. Thus a hidden thermal cancellation cannot destroy the leading channel. At infinite temperature (3) reduces to the useful normalization check `C=8|z|²(1-|z|²)`.

## 4. Bulk limit and finite-chain relative errors

On the infinite uniform chain,

\[
z_\infty(t)=(-i)^d J_d(2gt).
\]

The weighted kernels q and v are Fourier integrals with smooth amplitudes `f(2g cos k)` and `s(2g cos k)`. Throughout the proposed windows,

\[
2g|t|/d\le q_*<1.
\]

The derivative of the Fourier phase is then bounded below in magnitude by `d(1-q_*)`. Periodic integration by parts gives `q,v=O(d^{-1})`, uniformly in the window; further integrations give any fixed inverse power. Consequently (4) gives

\[
C_N(t)=32s_0^2|z_N(t)|^2(1+o(1)).
\tag{5}
\]

Finite open boundaries do not spoil the relative approximation. With site labels `1,…,N`, `L=N+1`, and `k_r(t)=(-i)^rJ_r(2gt)`, the exact image formula is

\[
z_N(i,j;t)=\sum_{m\in\mathbb Z}
\bigl(k_{i-j+2mL}(t)-k_{i+j+2mL}(t)\bigr).
\]

For bulk probes every non-main image has order at least `cN`. The power series bounds

\[
|J_r(2gt)|\le\frac{(g|t|)^r}{r!}
\exp\!\left(\frac{g^2t^2}{r+1}\right).
\]

At `t=O(log N)` this makes the image error smaller than every inverse power of N. The main Debye amplitude is only a fixed inverse power of N, up to logarithmic factors; hence this is a **relative** negligible error, not merely an absolute approximation to a small quantity.

For the thermal kernels, f and s are analytic in a complex momentum strip. One may choose any

\[
0<\kappa<\operatorname{arsinh}(\pi/(2\beta g)).
\]

Their image terms are bounded by `O(exp(−κ cN+2g|t|sinh κ))`. The diagonal thermal entries converge to s0 with exponentially small boundary errors. These estimates apply at each fixed positive T; no uniform zero-temperature claim is made.

## 5. Debye expansion, the logarithmic correction, and the window limit

The classical Debye asymptotic is

\[
J_d(d\operatorname{sech}\alpha)
=\frac{e^{-d(\alpha-\tanh\alpha)}}{\sqrt{2\pi d\tanh\alpha}}
\bigl(1+O(d^{-1})\bigr).
\]

It is uniform when α stays in a compact subset of `(0,∞)`; see DLMF §10.19.3 and the uniform expansions in §10.20. A direct route is to shift the integral contour by `iα`, obtaining

\[
\frac{e^{d(\tanh\alpha-\alpha)}}{2\pi}
\int_{-\pi}^{\pi}e^{d\tanh\alpha(\cos x-1)}
e^{id(x-\sin x)}\,dx,
\]

then apply the uniform Gaussian saddle estimate. This also supplies a route for proving the needed uniformity instead of using a pointwise asymptotic incorrectly.

At `t_N=d/(2g cosh α)`, the leading logarithm has derivative

\[
\lambda=4g\sinh\alpha,\qquad \lambda t_N=2d\tanh\alpha.
\]

Combining this with (5) gives (1), with uniform logarithmic error `O((1+g|s|+g²s²)/d)` for `s=t−t_N`, plus the vanishing thermal and boundary corrections.

The `−log log N` in d_N is essential: the Bessel prefactor is `1/d`, so rounding merely `log N/(2α)` would give `a_N=Θ(1/(N log N))`, which fails the registered inverse-size condition. With the corrected rounding,

\[
Na_N=\frac{16s_0^2}{\pi\tanh\alpha}\frac{\log N}{d_N}
\exp\bigl(\log N-\log\log N-2\alpha d_N\bigr)
\]

is bounded above and below by positive constants. Also

\[
\sup_{|t-t_N|\le\Delta_N}C_N(t)
=N^{-\gamma+o(1)},\qquad
\gamma=1-\frac{\tanh\alpha}{\alpha}>0.
\]

There is a sharp limitation within this mechanism. The leading log curvature is

\[
\frac{d^2}{dt^2}\log J_d(2gt)^2\Big|_{t_N}
=-\frac{8g^2\cosh^3\alpha}{d\sinh\alpha}+O(d^{-2}).
\]

It is uniformly negative of order `g²/d` near the fixed ray. The midpoint concavity inequality implies that a uniform affine-log approximation with error tending to zero requires

\[
g^2\Delta_N^2/d_N\longrightarrow0.
\]

Thus `Δ=o(sqrt(log N))/g` is the appropriate scale. A window occupying a fixed fraction of `log N` is **not** established and is excluded for this fixed-ray profile. This is not a no-go for arbitrary Hamiltonians.

## 6. A stronger reason this is not extensive scrambling

For any number-conserving quadratic fermion Hamiltonian, let `p_ij=|U_ij(t)|²`. A two-mode CAR reduction gives

\[
\|[Z_i(t),Z_j]\|^2=16p_{ij}(1-p_{ij}).
\]

Indeed, decompose the evolved annihilator into its component along `c_j` and one orthogonal fermion mode. The commutator acts only on these two modes; its nonzero eigenvalue magnitudes are `4sqrt(p(1-p))`. The degenerate cases p=0,1 give zero directly.

For every density matrix ρ, Schatten Hölder then gives

\[
\sum_j\operatorname{Tr}(\rho^{1/2}D_{ij}^\dagger\rho^{1/2}D_{ij})
\le16\sum_jp_{ij}(1-p_{ij})\le16.
\tag{6}
\]

Hence the average over the **selected density-probe family** `B_j=Z_j`, with source `A=Z_i`, is at most `16/N` at **every time**, not only in the short window. This statement does not bound an average over arbitrary local spin probes: transverse spin operators carry Jordan–Wigner strings and require separate analysis. A looser `64/N` version for the same density-probe family follows immediately from the operator triangle inequality and CAR, without the two-mode spectral calculation. This is an attractive, smaller standalone Lean target. It sharply separates arbitrarily large apparent selected-pair rates from widespread density-probe response in this model.

## 7. Numerical diagnostics and remaining proof work

`uniform_xx_checks.py` and its JSON output record 60 direct finite-Fock checks for `N=2,…,6`, three inverse temperatures, two times, and both real and complex hopping. The maximum literal-Gibbs error in (2)–(3) is `5.9952e−15`; the operator identity error is `3.4015e−14`. These are diagnostics, not proofs.

At `g=T=1`, `α=arsinh 2`, the computed values are `s0=0.4042706467`, `32s0²=5.2299121856`, and `γ=0.3804341841`. The bulk thermal coefficient differs from its limit by about `6.72e−5` at d=8 and `1.42e−8` at d=16. Values at larger d reach the floating-point floor and must not be interpreted as exact equality.

High-precision image checks at `(N,d)=(16,3),(32,5),(64,9)` give relative finite/infinite amplitude errors approximately `1.93e−11`, `8.48e−23`, `1.87e−48`. For the width `d^(1/4)/4`, sampled Bessel relative-fit errors at d=20,80,320,1280 are `0.314,0.160,0.0800,0.0399`, consistent with the predicted inverse-square-root error scale. A sampled finite list does not certify uniform asymptotics.

Suggested order of further work:

1. Formalize the exact finite thermal quadratic identity (2) and the all-target bound (6). Existing complex-time second-quantized evolution and CAR proofs can support a direct Gibbs/KMS derivation; no spectral Fock-space basis construction is necessarily required.
2. Package the homogeneous-chain image bounds, weighted-kernel decay, and a uniform Debye/Laplace estimate, then combine them with a scalar-window assembly adapted to the `log log N` correction.
3. Only after that, investigate a fixed nonzero local interaction such as `ε Σ Z_r Z_{r+1}`. Establishing a suitable rate function and relative asymptotics for this genuinely interacting family is new research; neither the present formulas nor a small-norm perturbation bound proves it.

## Primary references and prior-art caution

- [NIST DLMF §10.19.3](https://dlmf.nist.gov/10.19.E3), Debye large-order expansion; [§10.20](https://dlmf.nist.gov/10.20), uniform expansions and derivatives.
- [I. Klich, *A note on the Full Counting Statistics of paired fermions*](https://arxiv.org/abs/1403.7824), finite fermionic trace formulas. Equation (2) above is derived here explicitly; this reference is background, not a claim that it states this precise regularized identity.
- [V. Khemani, D. Huse, A. Nahum, *Velocity-dependent Lyapunov exponents in many-body quantum, semiclassical, and classical chaos*](https://arxiv.org/abs/1803.05902), prior analysis of spatial OTOC fronts in both chaotic and integrable systems. The fixed-distance time slope used in (1) is not their growth rate along a moving ray.
- [J. Riddell, E. S. Sørensen, *Out of Time Ordered Correlators and Entanglement Growth in the Random Field XX Spin Chain*](https://arxiv.org/abs/1810.00038), prior open-chain Jordan–Wigner OTOC calculations and early-time distance dependence.
- [A. Lucas, *Operator size at finite temperature and Planckian bounds on quantum dynamics*](https://arxiv.org/abs/1809.07769), Phys. Rev. Lett. **122**, 216601 (2019). Section 4 explicitly discusses free-fermion OTOCs near a propagation cone whose individual terms need not satisfy the chaos bound, while their summed operator-size measure is constrained. It also distinguishes integrable transport from growth of operator size and discusses the role of integrability breaking. The individual-versus-collective distinction is therefore established prior art; equation (6) is a concrete density-probe bound in the present normalization, not a discovery of that distinction.
- [C.-J. Lin, O. I. Motrunich, *Out-of-time-ordered correlators in quantum Ising chain*](https://arxiv.org/abs/1801.01636), Phys. Rev. B **97**, 144304 (2018). For spin operators local in the Jordan–Wigner fermions, they find a shell-shaped OTOC with no late-time scrambling signature; they do not identify a parametrically large Lyapunov-growth window around the wavefront in their cases. Their results also distinguish spin probes that are nonlocal in the fermions, reinforcing the scope restriction after (6).

The proposed window does not assert a broad wavefront growth regime of the kind not found by Lin and Motrunich. It lies ahead of the ballistic cone at a fixed outside-cone ray, with separation proportional to `log N` and a window that diverges in absolute duration but occupies a vanishing fraction of that separation: `Δ=o(sqrt(log N))/g`. The fixed-distance time slope is produced by a local exponential approximation to a curved large-deviation profile.

The possible task-specific advance is a rigorous, preferably formalized realization of the **joint** requirements `d_N=Θ(log N)`, `a_N=Θ(1/N)`, vanishing relative fit error, and a divergent but relatively narrow observation interval in one fixed homogeneous model, together with the explicit density-probe average bound. Its priority would require a dedicated comparison of regularizations and limiting procedures. Exponential-looking free-fermion fronts, their Bessel structure, and the distinction between individual OTOCs and collective operator growth are established prior art. A result about stable interacting chaos, or a revision of the MSS theorem under its own assumptions, has not been obtained.
