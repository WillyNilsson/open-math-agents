# Finite-N stability of a small regularized commutator

## Status

The statements below are proved finite-dimensional inequalities. They are a written continuation, **not yet Lean-checked**. They separate the dynamical perturbation from the change in the Gibbs weight and explicitly keep track of the vanishing signal. The companion `UNIFORM_CHAIN_THEOREM.md` uses the more general normalized-unitary formulation to remove spectators and vanishing bonds entirely.

All norms without a subscript are operator norms; ‖·‖₂ is the Hilbert–Schmidt norm. Units have ℏ=k_B=1. A density matrix has trace one, and

\[
\mathcal C_\sigma(D)=\operatorname{Tr}(\sigma^{1/2}D^\dagger\sigma^{1/2}D)
=\|\sigma^{1/4}D\sigma^{1/4}\|_2^2.
\tag{1}
\]

## 1. The basic stability theorem

**Theorem 1.** Let σ be any density matrix, P any unitary, z≠0 a complex number, and D=zP+R. Set

\[
g=\mathcal C_\sigma(P),\qquad d=1-g,\qquad q=\|R\|/|z|.
\]

Then 0≤g≤1 and

\[
\left|\sqrt{\mathcal C_\sigma(D)}-|z|\sqrt g\right|\le\|R\|,
\tag{2}
\]

\[
\boxed{\left|\frac{\mathcal C_\sigma(D)}{|z|^2}-1\right|
\le d+2q+q^2.}
\tag{3}
\]

In particular, the dynamical operator error has to be small compared with **the amplitude |z|**, not with the squared signal |z|². The thermal factor d is a *relative* error; it is not divided by the small signal.

**Proof.** Schatten Hölder with exponents 4,∞,4 gives

\[
\|\sigma^{1/4}R\sigma^{1/4}\|_2
\le\|\sigma^{1/4}\|_4^2\|R\|=\|R\|.
\]

Apply the reverse triangle inequality to zσ^{1/4}Pσ^{1/4}+σ^{1/4}Rσ^{1/4}. Also

\[
|\mathcal C_\sigma(D)-|z|^2g|
\le2|z|\sqrt g\,\|R\|+\|R\|^2.
\]

The bound g≤1 follows from the same Hölder inequality or Hilbert–Schmidt Cauchy–Schwarz. Dividing and using √g≤1 proves (3). There is no commutativity assumption between σ and R. ∎

### Transfer of a whole exponential window

Suppose f_N(t)=a_Ne^{λt}>0 on I_N, the reference amplitudes satisfy

\[
\sup_{I_N}\left||z_N(t)|^2/f_N(t)-1\right|\le\epsilon_N,
\]

and the perturbed physical commutators are D'_N(t)=z_N(t)P_N+R_N(t), measured in any σ_N. Put

\[
q_N=\sup_{I_N}\frac{\|R_N(t)\|}{|z_N(t)|},\qquad
d_N=1-\mathcal C_{\sigma_N}(P_N).
\]

The explicit bound is

\[
\boxed{\sup_{I_N}\left|\mathcal C_{\sigma_N}(D'_N(t))/f_N(t)-1\right|
\le\epsilon_N+(1+\epsilon_N)(d_N+2q_N+q_N^2).}
\tag{4}
\]

Thus ε_N,d_N,q_N→0 preserve the same prefactor and fitted exponent. If sup_I f_N→0, uniform smallness follows as well. If the thermal factor stays bounded away from zero but does not approach one, it may instead be absorbed into the prefactor, provided its variation across the window tends to zero; see Theorem 4 below.

## 2. Gibbs changes near a conserved parity

**Theorem 2.** Let σ=e^{−βG}/Tr e^{−βG}, β>0, G Hermitian, and P a Hermitian unitary. Define

\[
\nu^2=\operatorname{Tr}\sigma [G,P]^\dagger[G,P].
\]

Then

\[
\boxed{0\le1-\mathcal C_\sigma(P)
\le\min\!\left\{1,\frac{\beta^2\nu^2}{8}\right\}
\le\min\!\left\{1,\frac{\beta^2\|[G,P]\|^2}{8}\right\}.}
\tag{5}
\]

If [G,P]=0, the factor is exactly one, regardless of how different σ is from a reference Gibbs state.

**Proof.** In an energy eigenbasis, let p_a=e^{−βE_a}/Z. Expanding the Hilbert–Schmidt norm gives

\[
1-\mathcal C_\sigma(P)
=\tfrac12\|[\sqrt\sigma,P]\|_2^2
=\tfrac12\sum_{a,b}(\sqrt{p_a}-\sqrt{p_b})^2|P_{ab}|^2.
\tag{6}
\]

For x,y>0 with x≠y, and with the continuous interpretation when x=y, the logarithmic mean obeys

\[
\left|\frac{\sqrt x-\sqrt y}{\log x-\log y}\right|^2
\le\frac{x+y}{8}.
\tag{7}
\]

For clarity, write the quotient as one half of ∫₀¹x^{(1-s)/2}y^{s/2}ds. Jensen followed by the weighted arithmetic–geometric mean inequality bounds its square by (1/4)∫₀¹x^{1-s}y^s ds≤(x+y)/8. Use log p_a−log p_b=−β(E_a−E_b) in (7). Hermiticity makes |P_ab|² symmetric, so the resulting weighted sum is exactly β²ν²/8. ∎

The defect in (6) is the Wigner–Yanase skew information of the parity. This terminology is established; no novelty is claimed for the underlying quantity. The finite estimate is proved here directly, so it does not depend on a perturbative Gibbs expansion.

### Consequence for changing the Hamiltonian

Suppose [H_0,P]=0 and the actual thermal Hamiltonian is G=H_0+E+F, where E is also the change in the dynamical Hamiltonian and F is an optional additional thermal change. Formula (5) depends on [E+F,P], not on ‖H_0‖, the dimension, or an extensive part of E+F that commutes with P.

In the usual equilibrium case F=0, let

\[
\delta(E)=\inf_{c\in\mathbb R}\|E-cI\|
=\tfrac12(\lambda_{\max}(E)-\lambda_{\min}(E)).
\]

Then ‖[E,P]‖≤2δ(E), and the thermal defect is at most β²δ(E)²/2. This centered norm correctly ignores physically irrelevant energy shifts.

No step uses the false general implication e^{−βδ}ρ_0≤ρ_1≤e^{βδ}ρ_0 for noncommuting Hamiltonians. Matrix exponentiation is not operator-monotone in that way. Direct thermal overlap control avoids that error entirely.

## 3. Dynamical Duhamel bounds

Let H_1=H_0+E and A_r(t)=e^{itH_r}Ae^{−itH_r}. For t≥0,

\[
A_1(t)-A_0(t)
=i\int_0^t e^{i(t-s)H_1}[E,A_0(s)]e^{-i(t-s)H_1}\,ds.
\tag{8}
\]

For a fixed B this gives the useful operator-specific estimate

\[
\begin{aligned}
\|[A_1(t),B]-[A_0(t),B]\|
&\le\int_0^t\|[[E,A_0(s)],B_1(s-t)]\|\,ds\\
&\le2\|B\|\int_0^t\|[E,A_0(s)]\|\,ds\\
&\le4t\,\delta(E)\,\|A\|\|B\|.
\end{aligned}
\tag{9}
\]

Here B_1(u)=e^{iuH_1}Be^{−iuH_1}. The first line is exact Duhamel followed only by a norm inequality; it can exploit locality or a special algebra even when ‖E‖ is extensive. The last line is a worst-case bound and should not be used to dismiss perturbations for which the first line is much smaller.

If the probes also change to A',B', both contractions, a convenient bound is

\[
\|[A'_1(t),B']-[A_0(t),B]\|
\le2\|A'-A\|+2\|B'-B\|+4t\delta(E).
\tag{10}
\]

The same statements hold with |t| and the reversed integration interval for negative times.

Combining (3), (5), and (9), if [A_0(t),B]=z(t)P, [H_0,P]=0, and A,B are contractions, yields the completely explicit finite-N estimate

\[
\boxed{
\left|\frac{C_{H_1,\beta}(t)}{|z(t)|^2}-1\right|
\le\frac{\beta^2\delta(E)^2}{2}
+\frac{8|t|\delta(E)}{|z(t)|}
+\frac{16t^2\delta(E)^2}{|z(t)|^2}.
}
\tag{11}
\]

The first term may be replaced by zero when [E,P]=0, or by the smaller actual-state variance in (5).

### Which perturbations are harmless without being small in global norm?

Adding an arbitrary bath Hamiltonian on the other tensor factor leaves [E,A_0(s)]=0 and [E,P]=0. Its norm can be Θ(N), and its Gibbs state can differ substantially from the original spectator state, while it causes no error in (9) or (5). To study a connected extension, include that entire bath in the reference H_0 and apply (9) only to the connecting interaction. This prevents a misleading O(N) penalty from the bath itself.

For a specially structured extensive interaction, such as a collective-charge coupling, the first line of (9) or a direct algebraic commutator expansion is needed. A global bound ‖E‖=Θ(N) provides no useful stability statement on its own. The earlier manuscript's Q²/N extension is of this structured type; it is not justified by substituting its norm into (11).

## 4. Explicit perturbation scales for the engineered phase window

Keep the fixed hopping scale g>0 and choose a fixed phase θ∈(0,π/4]. Let

\[
\lambda_\theta=2g\cot\theta,\quad
c_\theta=2(\theta\cot\theta-\log\sin\theta),\quad
n_N=\log N/c_\theta+O(1)
\]

with n_N positive odd. The unperturbed exact amplitude is

\[
|z_N(t)|=2\sin(gt/n_N)^{n_N}.
\]

Take t_N=n_Nθ/g and half-width Δ_N=n_N^a/g with any fixed 0<a<1/2. For sufficiently large N the whole phase interval lies in [θ/2,3θ/2]. Taylor's theorem then gives the explicit lower bound

\[
z_{\min,N}\ge
2\exp\!\left[n_N\log\sin\theta
-g\Delta_N\cot\theta
-\frac{g^2\Delta_N^2}{2n_N}\csc^2(\theta/2)\right].
\tag{12}
\]

Let M_N=t_N+Δ_N and δ_N=δ(E_N). A sufficient quantitative condition for preservation of the same relative window is

\[
\frac{4M_N\delta_N}{z_{\min,N}}\longrightarrow0,
\qquad \beta_N\|[E_N,P_N]\|\longrightarrow0.
\tag{13}
\]

At fixed temperature the second condition follows from the first. If the perturbation preserves P_N exactly, it is unnecessary even at temperatures varying with N.

Writing

\[
\eta_\theta=\frac{-2\log\sin\theta}{c_\theta}\in(0,1),
\]

the dynamical condition is explicitly implied by

\[
\delta_N\log N\,N^{\eta_\theta/2}
\exp\!\left[\cot\theta\,n_N^a+O_\theta(n_N^{2a-1})\right]\longrightarrow0.
\tag{14}
\]

Thus any polynomial norm bound δ_N≤N^{−η_θ/2−ε}, ε>0, suffices. For θ=π/4, η≈0.3062, so the threshold power is about 0.1531, plus an arbitrary positive margin. For each fixed θ, δ_N=N^{-1/2} suffices; this is not a uniform assertion for θ=θ_N→0.

The subpolynomial factor in (14) matters at the critical power. Merely writing δ_N=o(N^{−η_θ/2}) is not enough without controlling how quickly that little-o tends to zero: the left endpoint of the widening window has a smaller amplitude than its center by exp(−gΔ_Ncot θ).

### Why the amplitude rather than the correlator is the correct scale

A crude absolute estimate |C_1−C_0|≤O(tδ) would require δt=o(C_0). The exact norm-square argument improves this to δt=o(√C_0). It does not remove the need for a relative comparison: an error tending to zero absolutely can still swamp a signal tending to zero faster.

For a general reference f_N(t)≈N^{-1}e^{λt} and a window centered at κ log N with half-width Δ_N=o(log N), the criterion reads

\[
\delta_N\ll \frac{N^{-(1-\lambda\kappa)/2}e^{-\lambda\Delta_N/2}}{\log N}.
\tag{15}
\]

If δ_N=N^{-p}, a strict margin p>(1−λκ)/2 is sufficient. Equivalently, the reference amplitude must have grown beyond the perturbative error floor at times roughly greater than ((1−2p)/λ)log N, including the window-width and logarithmic corrections. This is a threshold of the *stability estimate*, not a theorem that every perturbation destroys earlier signals.

## 5. A more general theorem for moving normalized unitaries

The uniform-chain construction does not have a fixed conserved parity. It has D_N(t)=z_N(t)P_N(t), with a slowly varying Hermitian unitary P_N(t).

**Theorem 4.** Fix a density matrix σ and a reference time τ. Let D(t)=z(t)U(t), where U(t) is unitary. Suppose

\[
g_0=\mathcal C_\sigma(U(\tau))>0,\quad
\sup_{t\in I}\|U(t)-U(\tau)\|\le\omega,
\quad
\sup_{t\in I}\left|\log\frac{|z(t)|^2}{|z(\tau)|^2e^{\lambda(t-\tau)}}\right|\le\epsilon.
\]

Then

\[
\boxed{\sup_{t\in I}
\left|\frac{\mathcal C_\sigma(D(t))}
{\mathcal C_\sigma(D(\tau))e^{\lambda(t-\tau)}}-1\right|
\le (e^\epsilon-1)+\frac{2e^\epsilon\omega}{g_0}.}
\tag{16}
\]

**Proof.** The quadratic map U↦C_σ(U) is 2-Lipschitz in operator norm on unitaries by the same norm-square argument as Theorem 1. Divide by g_0, multiply by the scalar relative fit, and use e^{-ε}≤scalar ratio≤e^ε. ∎

For σ the Gibbs state of G, a useful lower bound is

\[
\mathcal C_\sigma(U)\ge e^{-\beta\|[G,U]\|/2}.
\tag{17}
\]

For Hermitian unitaries the energy-measure proof is given in the companion report. For arbitrary unitaries, Golden–Thompson gives

\[
\frac{\operatorname{Tr}e^{-\beta G/2}e^{-\beta U^\dagger G U/2}}{Z_G}
\ge\frac{\operatorname{Tr}e^{-\beta(G+U^\dagger GU)/2}}{Z_G}
\ge e^{-\beta\|U^\dagger GU-G\|/2},
\]

where the last step uses eigenvalue monotonicity of the trace exponential. This is a trace inequality, not a Loewner comparison between Gibbs matrices.

Theorem 4 therefore allows an arbitrary extensive thermal Hamiltonian G, or a substantial change of the Gibbs state, whenever the normalized commutator has a bounded energy commutator with G. It requires no limit of the thermal factor: its center value, bounded between two positive constants, is absorbed into a_N. This is the structural reason the uniform-chain example can be handled at every fixed positive temperature.

## 6. What connectivity and extensivity do, and do not, establish

One can attach a size-Θ(N) bath with ordinary O(1) interactions to the engineered O(log N) chain through one nonzero bond ε_N. The full graph is connected, almost every site participates in ordinary-strength dynamics, and the total Hamiltonian can have norm and spectral width Θ(N). If ε_N meets (14), the original selected-pair window survives in the actual Gibbs state. A ZZ connecting bond commutes with the control-block parity, making its thermal defect exactly zero.

This is a rigorous extension, but the connecting bond tends to zero and its effect on the selected subsystem vanishes on the observation times. Graph-theoretic connectedness alone does not demonstrate extensive operator spreading or remove an asymptotically decoupled sector. Similarly, adding an extensive commuting bath cures an energy-norm objection without showing that the selected response involves that energy scale.

If E_N contains L_N added terms, each of norm at most ε_N, the generic estimate only gives δ(E_N)≤L_Nε_N. Thus bounded-degree modifications on O(N) bonds require ε_N substantially smaller than N^{-1-η/2} by this worst-case argument; adding O(N²) arbitrary pair terms costs another power of N. Collective or local structure can improve this, but such an improvement must be proved rather than inferred from the number of nonzero entries.

The companion uniform XX chain is materially stronger: **all bonds have the same fixed positive strength, all sites participate, and the path is connected before any perturbation is added**. It shows that those microscopic conditions alone still do not repair a definition based on one chosen pair and an arbitrarily positioned diverging but sublogarithmic window. Conditions involving positive-density pair response, distances comparable to the system diameter, or sustained extensive operator spreading address a different and stronger requirement. The present arguments do not claim those stronger conditions are sufficient for an MSS-type bound.

## 7. Literature and verification notes

Schatten Hölder, Duhamel's formula, thermal-state stability, and Wigner–Yanase information are established tools. For a primary reference on locality and stability of Gibbs states under physically structured perturbations, see Capel, Moscolari, Teufel, and Wessel, [arXiv:2310.09182](https://arxiv.org/abs/2310.09182), [Commun. Math. Phys. 406, 43 (2025)](https://doi.org/10.1007/s00220-024-05198-x). Their locality results use additional correlation-decay hypotheses; none are silently assumed in the finite-dimensional inequalities above. For the standard skew-information framework, see Hansen, [Metric adjusted skew information](https://pmc.ncbi.nlm.nih.gov/articles/PMC2481311/) and Luo, [Phys. Rev. Lett. 91, 180403](https://doi.org/10.1103/PhysRevLett.91.180403).

`numerical_audit.py` independently checked (3), (5), and (17) on 75 random finite-matrix cases, including small amplitudes and noncommuting Gibbs states. All passed. These checks serve to catch factors, signs, or incorrect hypotheses; the proofs above, not the floating-point output, establish the general statements.

