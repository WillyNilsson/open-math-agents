# Reusable Majorana and Taylor-window lemmas

**Status:** written proofs; not Lean-checked. This note supplements `FINITE_N_STABILITY.md` and `UNIFORM_CHAIN_THEOREM.md`. It does not assert a new publication or priority claim.

## 1. Scalar squared commutators from a Majorana subspace

Let the Hilbert space be finite-dimensional and nonzero. Let Γ₁,…,Γ_d be Hermitian matrices satisfying the canonical Majorana relations

\[
\Gamma_a\Gamma_b+\Gamma_b\Gamma_a=2\delta_{ab}I.
\tag{M1}
\]

For x∈ℝ^d write M(x)=∑_a x_aΓ_a. Then

\[
M(x)^\dagger=M(x),\qquad M(x)^2=\|x\|_2^2 I,
\qquad \|M(x)\|=\|x\|_2.
\tag{M2}
\]

Let H be Hermitian, and assume its commutator preserves this real Majorana subspace: for a real d×d matrix L,

\[
i[H,M(x)]=M(Lx)\quad\text{for all }x\in\mathbb R^d.
\tag{M3}
\]

Set Λ=‖L‖_{2→2}. The derivation rule applied to (M1) implies L^T=−L. Thus the Heisenberg evolution of A=M(x₀) is

\[
A(t)=M(x(t)),\qquad x(t)=e^{tL}x_0,\qquad
\|x(t)\|_2=\|x_0\|_2.
\tag{M4}
\]

For the conventional quadratic Hamiltonian

\[
H=h_0 I+\frac i4\sum_{a,b}h_{ab}\Gamma_a\Gamma_b,
\qquad h_0\in\mathbb R,\quad h\in\mathbb R^{d\times d},\quad h^T=-h,
\]

(M3) holds with L=−h in this column-coefficient convention, so Λ=‖h‖_{2→2}. More generally one may use any invariant Majorana subspace; the displayed quadratic form need not include every Majorana in the system. The initial probe A must be a real Majorana combination as stated; an arbitrary many-body probe is not covered merely because H is quadratic.

### The condition on the probe B

Let B be a **Hermitian unitary**, fixed in time, such that each Γ_a either commutes or anticommutes with B. Let S be the set of anticommuting indices, Π_S the corresponding orthogonal coordinate projection, and

\[
v(t)=\Pi_Sx(t),\qquad p(t)=\|v(t)\|_2^2.
\]

Then the following identities are exact for every real time:

\[
D(t):=[A(t),B]=2M(v(t))B,
\qquad D(t)^\dagger D(t)=4p(t)I.
\tag{M5}
\]

**Proof.** The commuting coordinates make no contribution to [A(t),B]. Every anticommuting coordinate contributes 2x_aΓ_aB. Also BM(v)=−M(v)B, and (M2) gives the second identity. ∎

If p(t)>0, define

\[
q(t)=v(t)/\sqrt{p(t)},\qquad U(t)=iM(q(t))B.
\tag{M6}
\]

Then U(t) is a Hermitian unitary and

\[
D(t)=-2i\sqrt{p(t)}U(t),\qquad
\|[H,U(t)]\|\le\Lambda+J_B,
\quad J_B:=\|[H,B]\|.
\tag{M7}
\]

The energy bound follows by the Leibniz rule, (M3), ‖q(t)‖₂=1, and ‖M(q(t))‖=‖B‖=1. It is independent of the small amplitude p(t): normalization does not introduce a spurious 1/√p loss.

For any two times s,t at which the tail is nonzero,

\[
\boxed{\|U(t)-U(s)\|=\|q(t)-q(s)\|_2.}
\tag{M8}
\]

This follows from (M2) and invariance of operator norm under multiplication by the unitary B.

**Zero tails.** If p(t)=0, then D(t)=0 and its regularized correlator is zero for every state. No normalized U(t) or division by p(t) is needed or asserted at that time. A uniform relative approximation to a strictly positive reference signal must eventually use a window on which p(t)>0. If S is empty or x(t) has no component in S, the lemma correctly gives the identically zero commutator.

### Basis-independent version

It is enough that conjugation by B preserve the real Majorana subspace, even if it is not diagonal on the chosen Γ_a. If

\[
BM(x)B=M(Rx),
\]

then (M1) and B²=I imply R is an orthogonal involution, hence R^T=R. Replace Π_S by the orthogonal projection Π_-=(I−R)/2 onto its −1 eigenspace. The same proof gives (M5)–(M8). Orthogonally diagonalizing R recovers the commuting/anticommuting-coordinate version. A generic probe that does not preserve this subspace does not automatically satisfy the lemma.

## 2. Gibbs comparison and a quantitative Lipschitz factor

For any density matrix ρ and any matrix V, use the dagger convention throughout:

\[
G_\rho(V):=\operatorname{Tr}(\rho^{1/2}V^\dagger\rho^{1/2}V)
=\|\rho^{1/4}V\rho^{1/4}\|_2^2.
\tag{M9}
\]

For every unitary V, 0≤G_ρ(V)≤1. For arbitrary unitaries V,W,

\[
|G_\rho(V)-G_\rho(W)|\le2\|V-W\|.
\tag{M10}
\]

Indeed Schatten Hölder gives ‖ρ^{1/4}Rρ^{1/4}‖₂≤‖R‖. Apply the difference-of-squared-norms inequality, with both unitary images having Hilbert–Schmidt norm at most one.

If ρ=e^{−βH}/Z_H, β>0, the following inequality holds for every unitary V:

\[
G_\rho(V)\ge\exp[-\beta\|[H,V]\|/2].
\tag{M11}
\]

For completeness, write

\[
G_\rho(V)=\frac{\operatorname{Tr}e^{-\beta H/2}e^{-\beta V^\dagger HV/2}}{Z_H}
\ge\frac{\operatorname{Tr}e^{-\beta(H+V^\dagger HV)/2}}{Z_H}
\ge e^{-\beta\|V^\dagger HV-H\|/2}.
\]

The first inequality is Golden–Thompson. For the second, the Hermitian perturbation of H has norm at most ‖V†HV−H‖/2; eigenvalue monotonicity bounds the trace exponential. This is a trace comparison and does not assume operator monotonicity of the exponential. Finally ‖V†HV−H‖=‖[H,V]‖. The Hermitian-unitary energy-measure proof in the uniform-chain note gives the same result without Golden–Thompson.

Apply (M9)–(M11) to the normalized unitary (M6). At every positive-tail time,

\[
\boxed{C_{H,\beta}(t)=4p(t)G_\rho(U(t)),\qquad
e^{-\beta(\Lambda+J_B)/2}\le G_\rho(U(t))\le1.}
\tag{M12}
\]

In particular,

\[
4e^{-\beta(\Lambda+J_B)/2}p(t)
\le C_{H,\beta}(t)\le4p(t).
\tag{M13}
\]

The bounds extend to p(t)=0 by assigning both sides their zero values, without defining U there. At positive-tail times s,t, (M8) and (M10) give the relative factor estimate

\[
\boxed{\left|\frac{G_\rho(U(t))}{G_\rho(U(s))}-1\right|
\le2e^{\beta(\Lambda+J_B)/2}\|q(t)-q(s)\|_2.}
\tag{M14}
\]

Thus a slowly changing normalized tail transfers a relative scalar exponential fit for p(t) to the actual Gibbs correlator. Comparability alone in (M13) would not establish a relative 1+o(1) fit; the orientation estimate (M14) is the additional required step.

### Thermal and dynamical Hamiltonians may be separated

If dynamics is generated by H but the state is Gibbs for another Hermitian G, the same statement holds whenever

\[
\|[G,M(y)]\|\le\Lambda_G\|y\|_2\quad\text{for all real }y,
\qquad \|[G,B]\|\le J_{B,G}.
\]

Replace Λ+J_B by Λ_G+J_{B,G}. For a quadratic G preserving the same Majorana span, Λ_G is its one-particle generator norm. No small global distance between the two Gibbs states is required. Fixed-temperature, dimension-independent lower bounds require the displayed constants and β to stay bounded; they are not uniform as β→∞.

### Uniform-chain specialization

For Jordan–Wigner Majoranas on an open spin chain, B=X_m anticommutes with γ_{m,y} and with both Majoranas at every site j>m; it commutes with the other axes. In the zero-field uniform XX chain, evolution of X₁ occupies only one Majorana axis per site, alternating x and y. Choosing m even includes the occupied axis at m, so p(t)=∑_{j≥m}|U_{1j}(t)|² exactly.

The uniform path has Λ≤2J and ‖[H,X_m]‖≤2J, hence the factor in (M12) is bounded below by e^{−2βJ}. The Bessel-tail orientation bound in `UNIFORM_CHAIN_THEOREM.md` supplies the remaining o(1) in (M14). More general quadratic models retain (M5)–(M14), but their scalar tail and orientation asymptotics must be proved separately.

## 3. Review of the general Taylor-window lemma

### Precise statement

Fix **A>0 and g>0**, a phase τ>0, and a real C² function ℓ on an open neighborhood of τ. Suppose

\[
\ell(\tau)<0,\qquad \ell'(\tau)>0,
\qquad c=\tau\ell'(\tau)-\ell(\tau)>0.
\tag{T1}
\]

The last positivity follows from the preceding assumptions, but it is useful to record it explicitly. Let n_N be an eventually positive real or integer sequence with

\[
n_N=\frac{\log N}{c}+O(1).
\tag{T2}
\]

Let w_N≥0 eventually, w_N→∞, and w_N²/n_N→0. On the phase neighborhood define

\[
C_N(t)=A\exp\{n_N\ell(gt/n_N)\},\quad
t_N=\frac{n_N\tau}{g},\quad
\lambda=g\ell'(\tau),\quad
a_N=Ae^{-cn_N}.
\tag{T3}
\]

Then a_N=Θ(N^{-1}), λ>0, and on I_N=[t_N−w_N,t_N+w_N]:

\[
\sup_{I_N}\left|\frac{C_N(t)}{a_Ne^{\lambda t}}-1\right|\longrightarrow0,
\quad
\sup_{I_N}C_N(t)\longrightarrow0,
\quad
t_N-w_N\longrightarrow\infty,
\quad |I_N|=2w_N\longrightarrow\infty.
\tag{T4}
\]

All statements are asymptotic; the finite initial N may be defined arbitrarily subject to whatever non-asymptotic requirements the application imposes.

### Proof with explicit remainder

Choose a compact interval around τ contained in the C² neighborhood and let M be a finite bound on |ℓ''| there. Since n_N→∞ and w_N²/n_N→0, one has w_N/n_N→0. Thus the entire phase interval τ+g[−w_N,w_N]/n_N lies in that compact interval eventually.

The identity

\[
a_Ne^{\lambda t_N}=Ae^{n_N\ell(\tau)}
\]

and Taylor's theorem give, for |s|≤w_N,

\[
\left|\log\frac{C_N(t_N+s)}{a_Ne^{\lambda(t_N+s)}}\right|
\le\frac{Mg^2w_N^2}{2n_N}=:\epsilon_N\longrightarrow0.
\tag{T5}
\]

Consequently the uniform relative error is at most e^{ε_N}−1. If |n_N−log N/c|≤K eventually, the exact prefactor bounds are

\[
\frac{Ae^{-cK}}{N}\le a_N\le\frac{Ae^{cK}}{N}.
\tag{T6}
\]

Continuity and ℓ(τ)<0 imply ℓ(gt/n_N)≤ℓ(τ)/2<0 throughout the phase window eventually, so sup C_N≤Ae^{n_Nℓ(τ)/2}→0. Finally w_N/n_N→0 and τ/g>0 imply t_N−w_N∼n_Nτ/g→∞. ∎

**Assessment:** no additional substantive condition is missing once positivity/fixedness of A and g, eventual positivity of n_N, and the half-width convention are stated. Local C² regularity is enough; no analyticity, global profile hypothesis, or uniform-in-τ derivative estimate is needed. The phase τ is fixed before N→∞. If τ or g varies with N, the derivative and neighborhood bounds must be revisited rather than inferred from this statement.

### Polynomial prefactors and slowly varying multipliers

For

\[
C_N(t)=n_N^{-b}F_N(t)\exp\{n_N\ell(gt/n_N)\},
\]

where b is fixed, F_N(t) is real and positive on I_N eventually, the center factors satisfy 0<c_-≤F_N(t_N)≤c_+<∞, and

\[
\sup_{I_N}|F_N(t)/F_N(t_N)-1|\longrightarrow0,
\]

the corresponding normalization is

\[
n_N=\frac{\log N-b\log\log N}{c}+O(1),
\qquad
a_N=n_N^{-b}F_N(t_N)e^{-cn_N}=\Theta(N^{-1}).
\tag{T7}
\]

The same Taylor proof and multiplier bound establish the relative window and uniform smallness. This is the form needed for the uniform XX chain: b=1, g=2J, τ=v, ℓ(z)=−2[arcosh(1/z)−√(1−z²)], c=2arcosh(1/v), and the slowly varying multiplier contains both the Bessel prefactor and the actual Gibbs overlap. The original engineered sine-power example has b=0 and ℓ(x)=2log sin x.

