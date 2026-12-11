# A uniform XX chain with arbitrarily large selected-pair fitted rates

## Status and scope

This is a new written mathematical continuation of the checked PC-003084 counterexample. It is **not yet a Lean theorem and has not received independent external verification**. The argument below proves the stated conclusion using a standard uniform large-order Bessel expansion, with the finite-dimensional operator and thermal steps derived explicitly. An independent dense-matrix numerical audit supports the identities and estimates but is not their proof. No novelty or priority claim is made.

Unlike the earlier engineered short chain, the Hamiltonian here has **the same nonzero coupling on every nearest-neighbor bond**, acts on every qubit, has a connected interaction graph, and has extensive operator norm and energy width. The probes still select one pair whose separation grows like log N. The mechanism is the small tail ahead of a ballistic free-fermion front, not chaotic or system-wide fast scrambling.

## 1. Statement

Fix a coupling J>0 and inverse temperature β>0. For every N≥2 use the open, uniform XX Hamiltonian

\[
H_N=-\frac J2\sum_{j=1}^{N-1}(X_jX_{j+1}+Y_jY_{j+1}),
\qquad \rho_N=\frac{e^{-\beta H_N}}{\operatorname{Tr}e^{-\beta H_N}}.
\tag{1}
\]

For any fixed v∈(0,1), define

\[
r=\sqrt{1-v^2},\quad \alpha=\operatorname{arcosh}(1/v),\quad
\phi=\alpha-r>0,\quad \lambda=\frac{4Jr}{v}.
\tag{2}
\]

Choose an even integer m_N with

\[
m_N=\frac{\log N-\log\log N}{2\alpha}+O(1).
\tag{3}
\]

For a precise all-size choice, put R_N=(log N−loglog N)/(2α) and take

\[
m_N=\min\!\left\{2\lfloor N/2\rfloor,
\;2\max\{1,\lfloor R_N/2\rfloor\}\right\}.
\]

The first entry is the largest even integer at most N. This guarantees 2≤m_N≤N for every N≥2. Eventually the clamps are inactive, |m_N−R_N|<2, and m_N≤N−1. Let A_N=X_1 and B_N=X_{m_N}, and set

\[
t_N=\frac{v m_N}{2J},\qquad
\Delta_N=\frac{m_N^{1/4}}{2J},\qquad
C_N(t)=\operatorname{Tr}(\rho_N^{1/2}D_N(t)^\dagger\rho_N^{1/2}D_N(t)),
\quad D_N(t)=[A_N(t),B_N].
\tag{4}
\]

Then, with the **actual finite-temperature Gibbs state in (1)**, the prefactors

\[
a_N=C_N(t_N)e^{-\lambda t_N}
\tag{5}
\]

satisfy a_N=Θ(N^{-1}), and

\[
\sup_{|s|\le\Delta_N}
\left|\frac{C_N(t_N+s)}{a_Ne^{\lambda(t_N+s)}}-1\right|
=O_{v,\beta,J}(m_N^{-1/2})\longrightarrow0.
\tag{6}
\]

Center positivity is established for every sufficiently large N by the estimates below, which is all the asymptotic conditions need. If prefactors are required to be positive for every finite initial N as well, use (5) after that finite cutoff and set a_N=1/N before it. The interval length 2Δ_N tends to infinity, its left endpoint tends to infinity, and

\[
\sup_{|s|\le\Delta_N}C_N(t_N+s)\longrightarrow0.
\tag{7}
\]

More generally, any Δ_N→∞ with JΔ_N=o(√m_N) works. The constants in the asymptotic estimates depend on fixed v and β; no uniformity as v→0 or β→∞ is asserted.

The same Hamiltonian sequence (1), with J and β fixed, realizes **every prescribed positive fitted rate λ** by choosing v=4J/√(λ²+16J²) and the associated probe separations. In particular λ is unbounded while all local couplings remain fixed. A concrete choice J=β=1 and v=1/2 gives λ=4√3>2π.

### Microscopic hypotheses

Every term in (1) is two-local and has norm J. Consequently

\[
\|H_N\|\le J(N-1),\qquad
\sup_{i,\|O_i\|\le1}\|[H_N,O_i]\|\le4J.
\tag{8}
\]

The product states with all X eigenvalues equal and with alternating X eigenvalues have energy expectations −J(N−1)/2 and +J(N−1)/2. Therefore

\[
\operatorname{width}(H_N)\ge J(N-1),\qquad
\|H_N\|\ge J(N-1)/2.
\tag{9}
\]

All N sites participate in bonds of strength J, the graph is a single connected path, and the bulk interaction is independent of N. Thus neither spectators nor bonds tending to zero are used.

## 2. Exact finite-chain reduction to a normalized unitary

Let c_j=(∏_{k<j}Z_k)(X_j−iY_j)/2. With this convention, (1) is

\[
H_N=J\sum_{j=1}^{N-1}(c_j^\dagger c_{j+1}+c_{j+1}^\dagger c_j).
\]

Write K_N for the N×N path matrix with J on each adjacent off-diagonal entry. The canonical anticommutation relations give

\[
c_1(t)=\sum_j U_{1j}(t)c_j,\qquad U(t)=e^{-itK_N}.
\]

Because the graph is bipartite, U_{1j}=(-i)^{j-1}f_{N,j}(t), with f_{N,j}(t) real. Introduce the Hermitian Majoranas

\[
\gamma_{j,x}=(\prod_{k<j}Z_k)X_j,\qquad
\gamma_{j,y}=(\prod_{k<j}Z_k)Y_j.
\]

Only γ_{j,x} for odd j and γ_{j,y} for even j occur in X_1(t). Absorb the fixed sign (-i)^{j-1} into a choice Γ_j of signed Hermitian Majorana, so

\[
A_N(t)=\sum_{j=1}^N f_{N,j}(t)\Gamma_j,
\qquad \{\Gamma_j,\Gamma_k\}=2\delta_{jk}I.
\tag{10}
\]

If the target m is even, Γ_j commutes with X_m for j<m and anticommutes for every j≥m, including j=m. Therefore, exactly,

\[
D_N(t)=2L_N(t)X_m,\qquad
L_N(t)=\sum_{j=m}^N f_{N,j}(t)\Gamma_j,\qquad
L_N(t)^2=p_N(t)I,
\quad p_N(t)=\sum_{j=m}^N f_{N,j}(t)^2.
\tag{11}
\]

Whenever p_N(t)>0,

\[
P_N(t)=i\frac{L_N(t)X_m}{\sqrt{p_N(t)}}
\tag{12}
\]

is a Hermitian unitary and D_N(t)=−2i√p_N(t)P_N(t). Hence

\[
C_N(t)=4p_N(t)G_N(t),\qquad
G_N(t)=\operatorname{Tr}(\rho_N^{1/2}P_N(t)\rho_N^{1/2}P_N(t)).
\tag{13}
\]

No assertion that P_N(t) is a conserved parity is made. It generally is not conserved. The next step controls the genuine Gibbs factor without replacing it by one.

## 3. Thermal factor: a uniform lower bound and slow variation

### 3.1 General thermal-unitary estimate

For any finite-dimensional Hermitian H, β>0, its normalized Gibbs state ρ, and Hermitian unitary P, let κ=‖[H,P]‖. Then

\[
e^{-\beta\kappa/2}\le
G_\rho(P):=\operatorname{Tr}(\rho^{1/2}P\rho^{1/2}P)\le1.
\tag{14}
\]

An elementary proof uses an energy eigenbasis, with p_a=e^{-βE_a}/Z and

\[
w_{ab}=\frac{p_a+p_b}{2}|P_{ab}|^2.
\]

These are nonnegative weights of total mass one. Hermiticity makes |P_ab|² symmetric, and

\[
G_\rho(P)=\sum_{ab}w_{ab}\operatorname{sech}\!\left(\frac\beta2(E_a-E_b)\right),
\quad
\sum_{ab}w_{ab}(E_a-E_b)^2
=\operatorname{Tr}\rho[H,P]^\dagger[H,P]\le\kappa^2.
\]

Use sech x≥e^{−|x|}, Jensen's inequality for e^{−βx/2}, and Cauchy–Schwarz. The upper bound follows from Hilbert–Schmidt Cauchy–Schwarz. Alternatively, the lower bound follows from Golden–Thompson and trace-exponential monotonicity and extends to arbitrary unitaries.

For Hermitian unitaries P,Q, Schatten Hölder and the triangle inequality also give

\[
|G_\rho(P)-G_\rho(Q)|\le2\|P-Q\|.
\tag{15}
\]

Indeed the map T_ρ(R)=ρ^{1/4}Rρ^{1/4} has ‖T_ρ(R)‖₂≤‖R‖, and G_ρ(P)=‖T_ρ(P)‖₂².

### 3.2 Applying the estimate to the XX chain

For every real normalized Majorana combination M, the quadratic dynamics gives ‖[H_N,M]‖≤2J: the one-particle matrix has norm at most 2J, and the operator norm of a real Majorana combination is its coefficient ℓ² norm. Also, directly from the two incident bonds,

\[
\|[H_N,X_m]\|\le2J.
\]

Thus (12) gives ‖[H_N,P_N(t)]‖≤4J for every t with p_N(t)>0. Consequently

\[
e^{-2\beta J}\le G_N(t)\le1.
\tag{16}
\]

Let q_N(t) be the real coefficient vector of L_N(t)/√p_N(t), padded by zeros if desired. The Majorana relations imply the exact norm identity

\[
\|P_N(t)-P_N(t_0)\|=\|q_N(t)-q_N(t_0)\|_{\ell^2}.
\tag{17}
\]

Equations (15)–(17) show that uniform o(1) variation of the normalized tail vector gives G_N(t)/G_N(t_0)=1+o(1), with no thermodynamic-limit assumption on the Gibbs state and no requirement that G_N(t_0) converge.

## 4. Half-line propagator and its controlled finite-boundary error

For the half-line path, the sine transform or the method of images gives

\[
U_{1j}^{\infty}(t)=(-i)^{j-1}
\bigl(J_{j-1}(2Jt)+J_{j+1}(2Jt)\bigr)
=(-i)^{j-1}\frac{j}{Jt}J_j(2Jt).
\tag{18}
\]

The second equality is the Bessel recurrence. This can also be checked by the Schrödinger recurrence and the initial condition, so it fixes the phase and factor of two independently.

Let f_j(t)=jJ_j(2Jt)/(Jt). Poisson's integral representation gives, for integer j≥1 and t≥0,

\[
|f_j(t)|\le\frac{(Jt)^{j-1}}{(j-1)!}.
\tag{19}
\]

Cut the single bond (N,N+1) of the half-line operator. Duhamel's formula, applied to the initial vector at site 1, then gives the explicit coefficient-vector estimate

\[
\|f_N(t)\oplus0-f_\infty(t)\|_{\ell^2}
\le b_N(t):=\frac{(Jt)^N}{N!}+\frac{(Jt)^{N+1}}{(N+1)!}.
\tag{20}
\]

Here the notation f_N(t) denotes the complete finite-chain coefficient vector, not just its Nth component. To prove (20), the norm of the removed-bond operator on the half-line evolved vector is at most J(|f_N(s)|+|f_{N+1}(s)|); integrate (19). At t=O(log N), b_N(t) is smaller than every inverse power of N.

Projection onto j≥m does not increase this error. If p_∞(t)=∑_{j≥m}f_j(t)², then

\[
|\sqrt{p_N(t)}-\sqrt{p_\infty(t)}|\le b_N(t),
\quad
\|q_N(t)-q_\infty(t)\|_2\le\frac{2b_N(t)}{\sqrt{p_\infty(t)}}.
\tag{21}
\]

For the second inequality assume the finite tail is nonzero, which follows eventually from the first inequality and the polynomial lower scale established below. This is the precise place where an absolute finite-boundary error is divided by the small amplitude.

## 5. Uniform Bessel-tail asymptotics, including orientation

For z in a fixed compact subset of (0,1), put

\[
r(z)=\sqrt{1-z^2},\quad
\alpha(z)=\operatorname{arcosh}(1/z),\quad
\phi(z)=\alpha(z)-r(z),\quad d(z)=e^{-\alpha(z)}.
\]

The standard uniform large-order expansion gives

\[
J_m(mz)=\frac{e^{-m\phi(z)}}{\sqrt{2\pi m r(z)}}(1+O(m^{-1})).
\tag{22}
\]

This is the Debye expansion with z=sech α; uniformity on compact subsets follows from the uniform large-order expansion away from the turning point. Sources are NIST DLMF [§10.19(ii), Eq. 10.19.3](https://dlmf.nist.gov/10.19#E3) and [§10.20(i)](https://dlmf.nist.gov/10.20). The Bessel identities used in (18)–(19) are [§10.6, Eq. 10.6.1](https://dlmf.nist.gov/10.6#E1) and [§10.9, Eq. 10.9.4](https://dlmf.nist.gov/10.9#E4).

Define the half-line tail at t=mz/(2J). Uniformly for z in such a compact set,

\[
p_\infty(t)=\frac{A(z)}m e^{-2m\phi(z)}(1+O(m^{-1})),
\quad
A(z)=\frac{2}{\pi r(z)z^2(1-d(z)^2)},
\tag{23}
\]

and its normalized coefficient vector satisfies

\[
\left\|q_\infty(t)-w(z)\right\|_2=O(m^{-1}),
\qquad w(z)_k=\sqrt{1-d(z)^2}\,d(z)^k,\quad k=0,1,\ldots .
\tag{24}
\]

The fixed Majorana signs may be absorbed into w and do not affect any norm. The map z↦w(z) is Lipschitz on compact subsets of (0,1).

### Proof of the tail step, rather than an unjustified interchange of limits

Let x=mz and F_x(ν)=νφ(x/ν). Then

\[
F_x'(\nu)=\alpha(x/\nu),\qquad
F_x''(\nu)=\frac{1}{\nu r(x/\nu)}>0.
\tag{25}
\]

For 0≤k≤√m, apply (22) at orders m and m+k. Taylor's theorem in (25), including the explicit smooth prefactors in (22) and the factor j/(Jt), gives

\[
\frac{f_{m+k}(t)}{f_m(t)}
=d(z)^k\exp\!\left[O\!\left(\frac{(k+1)^2}{m}\right)\right].
\tag{26}
\]

On this range the relative difference from d(z)^k is bounded by C d(z)^k(k+1)²/m, since the exponent error is uniformly bounded. Its ℓ² norm is O(1/m).

For √m<k≤m, both scaled arguments x/(m+k) lie in one compact subset of (0,1), so (22) remains uniform. Convexity in (25) gives F_x(m+k)−F_x(m)≥α(z)k, and the prefactor ratio is bounded. Hence the ratio in (26), without its relative-error assertion, is at most C d(z)^k. This whole range has exponentially small ℓ² mass.

For j≥2m, use the factorial bound (19). The first term relative to f_m is at most a polynomial factor times

\[
\exp\{m[2+2\log(z/4)+\phi(z)]\}.
\]

The bracket is strictly negative for 0<z<1: its derivative is (2−r(z))/z>0 and its limiting value at z=1 is 2−2log4<0. Subsequent factorial-bound terms have ratio at most z/2<1. Thus the remaining tail is exponentially small, uniformly on the compact set. These three ranges prove summability, (23), and the ℓ² statement (24). No derivative of an uncontrolled asymptotic error is used.

## 6. Exponential fit and inverse-N normalization

On t=t_N+s with |s|≤Δ_N, put z=v+2Js/m. For large N, z lies in one fixed compact subset of (0,1). Since

\[
\phi'(v)=-r/v,\qquad \phi''(v)=1/(rv^2),
\]

(23) and Taylor's theorem give, uniformly,

\[
\log\frac{p_\infty(t_N+s)}{p_\infty(t_N)e^{\lambda s}}
=O_v\!\left(\frac{J^2\Delta_N^2}{m}+
\frac{J\Delta_N}{m}+\frac1m\right).
\tag{27}
\]

Equations (24) and the Lipschitz property of w give

\[
\sup_{|s|\le\Delta_N}\|q_\infty(t_N+s)-q_\infty(t_N)\|_2
=O_v\!\left(\frac{J\Delta_N}{m}+\frac1m\right).
\tag{28}
\]

The center scale in (23), with (3), is polynomial in N. More explicitly, writing η=φ/α∈(0,1),

\[
p_\infty(t_N)=\Theta_v\bigl(N^{-\eta}(\log N)^{\eta-1}\bigr).
\tag{29}
\]

Throughout the window its square root is at least N^{-η/2-o(1)}. Therefore (20)–(21) make the finite-boundary errors smaller than every inverse power of N relative to the signal. Equations (27)–(28) hold for the finite-chain p_N and q_N with an additional negligible error.

Finally, (15)–(17) imply

\[
\frac{G_N(t_N+s)}{G_N(t_N)}
=1+O_{v,\beta}\!\left(\frac{J\Delta_N}{m}+\frac1m\right)+o(N^{-K})
\tag{30}
\]

for every fixed K, where the implicit constant can include e^{2βJ}. Combining (13), (27), and (30) proves (6). At the center,

\[
C_N(t_N)e^{-\lambda t_N}
=\frac{4A(v)G_N(t_N)}{m}
e^{-2m(\phi+r)}(1+O(m^{-1}))
=\frac{4A(v)G_N(t_N)}{m}e^{-2\alpha m}(1+O(m^{-1})).
\tag{31}
\]

Since e^{−2αm}=Θ(log N/N), m=Θ(log N), and (16) bounds G_N(t_N) above and away from zero, (31) proves a_N=Θ(1/N). The −loglog N correction in (3) is essential for this normalization; using m≈log N/(2α) would leave an extra 1/log N factor.

Uniform smallness follows from (23): log p_N≤−2mφ+O(JΔ_N+log m), whose right-hand side tends to −∞ for Δ_N=o(m/J). The cutoff and diverging duration follow directly from (4). This completes the written proof.

## 7. What this resolves, and what it does not

This construction removes the need for zero-coupling spectators, vanishing added bonds, an O(log N)-sized Hamiltonian, and finely engineered edge weights. Merely requiring connectedness, extensive energy, a fixed positive density of active sites, bounded degree, or a size-independent local interaction rule does not remove this selected-pair example.

It retains integrability and a selected source-target distance of order log N. It does not show fast spreading across a positive fraction of the N-site system, nor an exponential fit over a fixed fraction of log N. The relevant window is a locally affine part of a curved large-deviation profile. This written theorem sharpens the diagnosis of the numerical definition; it does not contradict the MSS theorem with its additional assumptions. It remains distinct from a Lean proof or an external verification of this new extension.

Existing primary work already studies free-fermion fronts and velocity-dependent OTOC exponents; see [Khemani, Huse, Nahum, arXiv:1803.05902](https://arxiv.org/abs/1803.05902), [Lin and Motrunich, Phys. Rev. B 98, 134305](https://doi.org/10.1103/PhysRevB.98.134305), and [Riddell and Sørensen, arXiv:1810.00038](https://arxiv.org/abs/1810.00038). These references motivate a priority comparison; they are not being cited as proving the exact selected-pair, actual-Gibbs, inverse-N statement above.

## 8. Independent numerical checks

`numerical_audit.py` ran successfully. It checked the exact D†D=4pI identity, the normalized-unitary energy-commutator bound, and the actual thermal factor in 81 dense spin-matrix cases through N=8 and β∈{0.2,1,3}. The largest scalar-identity residual was 1.82×10^{-13}; the largest observed normalized energy commutator was 2.110J, below the proved bound 4J. Another 75 random-matrix cases checked the general thermal and perturbation inequalities, and 15 Bessel-tail cases checked the prefactor, orientation, and window rates.

At v=1/2, the leading tail approximation's relative error decreased from about 2.33% at m=16 to 0.157% at m=256; the maximum normalized-tail orientation change on the chosen window decreased from 0.0836 to 0.0105. The maximum log-fit error decreased from 1.32 to 0.329, consistent with the predicted O(m^{-1/2}) rate. These finite sizes are not already a high-precision asymptotic window. In particular, smaller v produces larger constants and slower practical convergence. The full output is `numerical_audit.json`.

