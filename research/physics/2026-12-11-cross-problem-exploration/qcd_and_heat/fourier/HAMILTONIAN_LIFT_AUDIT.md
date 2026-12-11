# Can an autonomous Hamiltonian lift complete the mechanical Fourier-law target?

11 December 2026. **Finding:** the canonical cotangent, ideal-clock, and independent-driver lifts examined here do not convert the Canestrari–Liverani–Olla result into a solution of PC-001134. The obstruction is a mismatch of dynamics, thermal energy, and equilibrium ensemble. It is not a theorem that every Hamiltonian conductor is impossible. The mathematical statements below are written proofs, with exact symbolic checks of representative constructions; there is no claimed Lean formalization of differential geometry.

## 1. Precise starting point

The latest primary version of Canestrari–Liverani–Olla (CLO), [arXiv:2310.13338v5](https://arxiv.org/html/2310.13338v5), dated 9 November 2026, studies a harmonic chain driven by a prescribed chaotic magnetic-like force. The force rotates each velocity without doing work. Equations (2.1)–(2.2) use an expanding circle map, sampled at intervals of length epsilon, with force amplitude epsilon^(-1/2). Theorem 2.7 takes epsilon_N ≤ N^(-alpha), alpha > 6, and proves convergence of expected empirical energy on diffusive time scales. The v5 normalization gives diffusivity D/(2 gamma); gamma includes one half of the equal-time field correlation. The authors distinguish this result from an autonomous Hamiltonian derivation.

PC-001134 requires autonomous Hamiltonian bulk dynamics, a finite positive thermal conductivity identified by equilibrium Green–Kubo correlations, and either the stated hydrodynamic or boundary-reservoir limit. Rewriting an ODE as Hamilton's equations is insufficient unless its equilibrium measure and transported energy are also the relevant Hamiltonian ones.

## 2. Cotangent lifts: the dynamical construction is valid

Let Q be a smooth manifold with vector field F. In canonical coordinates on T*Q, with base variable z and auxiliary momentum a, the standard cotangent Hamiltonian is

\[
K_0(z,a)=a\cdot F(z).
\]

Hamilton's equations are

\[
\dot z=F(z),\qquad \dot a=-(DF(z))^T a.
\]

Thus a=0 is invariant and reproduces the original dynamics exactly. This is established cotangent-lift geometry, not a new construction; see Tran–Leok [TL24]. For any fixed z with F(z) nonzero, K_0 tends to minus infinity along a suitable momentum ray. The canonical integral over its full momentum fibre diverges for every positive temperature. At F(z)=0 the integrand is constant along the fibre, which also has infinite volume. Hence the ordinary canonical partition function of this pure lift is not finite.

### A necessary correction: stabilization can fix normalizability

It would be false to conclude that every Hamiltonian embedding lacks a Gibbs measure. On the flat compact torus Q=T^d, take a smooth bounded F and m>0:

\[
K_m(z,a)=a\cdot F(z)+\frac{|a|^2}{2m}.
\]

The zero section is still invariant and still gives dot z=F. Completing the square gives

\[
K_m=\frac{|a+mF(z)|^2}{2m}-\frac m2|F(z)|^2.
\]

It is bounded below, and at temperature T>0 its partition function is

\[
Z_{m,T}=(2\pi mT)^{d/2}
\int_{T^d}\exp\!\left(\frac{m|F(z)|^2}{2T}\right)dz<\infty.
\]

This example removes the simple divergence objection. It does not remove the thermal obstruction below.

## 3. Central geometric obstruction: energy is constant on the embedded dynamics

**Lemma (invariant isotropic submanifold).** Let (M,omega) be a symplectic manifold, H a differentiable Hamiltonian, and L a connected smooth isotropic submanifold. If its Hamiltonian vector field X_H is tangent to L, then H restricted to L is constant.

**Proof.** For every v tangent to L,
\(dH(v)=\omega(X_H,v)=0\), since both vectors are tangent to the isotropic submanifold. Hence the differential of H restricted to L vanishes. Connectedness implies constancy. The opposite sign convention for Hamiltonian vector fields gives the same conclusion.

The cotangent zero section is Lagrangian and therefore isotropic. Both K_0 and K_m vanish on it. If the original conductor has a nonconstant conserved thermal energy E(z), this embedded energy cannot equal the lifted Hamiltonian on the full zero section. Adding E(z) to the lift does not fix that: on a=0, Hamilton's equation becomes dot a=−dE(z), so the section ceases to be invariant wherever dE is nonzero.

Moreover, in dimension d>0 the zero section has Liouville measure zero in the 2d-dimensional cotangent space. Every normalizable positive-temperature canonical Gibbs measure with density proportional to exp(−H/T) is absolutely continuous with respect to Liouville measure and therefore assigns it probability zero. Local Gibbs states with smooth densities have the same issue. Choosing an ensemble supported on the section is a singular preparation; identifying it with the original conductor's Gibbs state requires a different, justified thermal theory.

Measure zero alone does not disqualify every physical preparation: ordinary microcanonical ensembles are themselves supported on an energy shell. For d>1, however, the zero section is also lower-dimensional inside a regular (2d−1)-dimensional shell, so it has zero regular microcanonical surface measure there. Critical energy shells and independently justified constrained ensembles require separate treatment. The energy-identification obstruction is not replaced by a blanket rejection of singular ensembles.

**Scope.** This lemma does not apply to a general symplectic invariant submanifold, on which the restricted Hamiltonian can vary. It does not exclude other Hamiltonian models, different constraints with a valid reduced phase space, or approximate effective dynamics. It blocks the claim that the familiar invariant-zero-section construction already transfers the Fourier-law theorem and its equilibrium Green–Kubo interpretation.

## 4. Quantitative thermal obstruction for the stabilized lift

The stabilized example admits a stronger exact test. Condition its canonical Gibbs law on z. Completing the square shows

\[
a\mid z\sim\mathcal N(-mF(z),mT I),\qquad
\dot z=F(z)+a/m\mid z\sim\mathcal N(0,(T/m)I).
\]

The canonical conditional mean drift is zero, rather than F(z), for every mass and temperature. Lowering temperature or increasing m concentrates dot z near zero. The fact that the desired ODE holds on a=0 does not make it the typical thermal drift.

For a finite-width statement, fix a point with |F(z)|>delta>0 and put r=|F(z)|−delta. For any sigma>0, the centred Gaussian density with covariance sigma^2 I is at most
\((2\pi\sigma^2)^{-d/2}\exp[-r^2/(2\sigma^2)]\) throughout the ball B(F(z),delta). Optimizing this expression over sigma^2 gives the maximum at sigma^2=r^2/d. If v_d is the volume of the Euclidean unit d-ball, then, uniformly over m,T>0,

\[
\boxed{\Pr\bigl(|\dot z-F(z)|\le\delta\mid z\bigr)
\le\min\!\left\{1,
v_d\delta^d\left[\frac{d}{2\pi e(|F(z)|-\delta)^2}\right]^{d/2}\right\}.}
\]

For d=1 and delta=|F|/10, the displayed upper bound is \(2/[9\sqrt{2\pi e}]\), about 0.0538, independently of mass tuning. This excludes a concentration near the desired nonzero drift even in a thin tube around the section, for this lift.

A general related identity holds whenever a canonical momentum integral is normalizable and its boundary term vanishes:

\[
\mathbb E[\partial_aH\mid z]
=-\frac{T}{Z(z)}\int\partial_a e^{-H(z,a)/T}\,da=0.
\]

The Gaussian concentration estimate is specific to K_m; the mean identity by itself is not a universal concentration bound because rare large velocities can compensate a biased typical velocity. These thermal calculations were developed jointly in this internal exploration; no novelty claim is made.

## 5. Exact one-way coupling on a product phase space forces decoupling

**Lemma.** Let (S,omega_S) and (C,omega_C) be connected symplectic manifolds, with their direct-product symplectic form. Let H(s,c) be C^2. Suppose the entire C-component of X_H is independent of s, for every point of the product. Then there are functions H_S and H_C such that

\[
H(s,c)=H_S(s)+H_C(c).
\]

Consequently the S-component is independent of c as well.

**Proof.** Nondegeneracy of omega_C identifies the C-component of X_H with d_cH. Thus d_cH(s,c) does not depend on s. Fix s_0 and c_0. The function H(s,c)−H(s_0,c) has zero differential in c and is constant on connected C. Evaluating at c_0 gives
\(H(s,c)=H(s,c_0)-H(s_0,c_0)+H(s_0,c)\), the desired split. Equivalently, all mixed Hessian blocks vanish.

**Assumptions matter.** The conclusion concerns autonomy of all driver coordinates and their conjugate momenta on the full product, with nondegenerate product symplectic form. It does not follow if only one clock coordinate is autonomous, if one restricts to a constraint surface, if the Poisson structure is degenerate or has cross terms, or if one takes an approximation that discards backreaction. Those exceptions change the mathematical problem and require their own thermal analysis.

## 6. The ideal clock evades the split lemma but lacks a Gibbs ensemble

For a genuinely time-dependent Hamiltonian H_s(s,theta), an auxiliary canonical pair (theta,I) gives the familiar autonomous extension

\[
K=I+H_s(s,\theta),\quad
\dot\theta=1,\quad \dot I=-\partial_\theta H_s.
\]

The clock coordinate is autonomous, but its conjugate momentum receives backreaction, so Section 5 is not contradicted. On the full momentum line I in R, the canonical partition function diverges because it contains an integral of exp(−I/T). More generally any smooth canonical Hamiltonian with dot theta=omega≠0 globally must be affine in I with that nonzero slope, and has the same obstruction.

Replacing I by a positive quadratic clock energy makes dot theta depend on I. Once the conductor exerts backreaction on I, it changes the clock trajectory; the prescribed external driver is no longer reproduced exactly. Restricting I to a half-line or imposing a momentum wall also needs an invariant domain and new boundary dynamics. Compactifying I cannot preserve a globally smooth Hamiltonian with derivative ∂_I K=1, because the integral of a derivative around a circle is zero.

The literal CLO driver is a noninvertible expanding map, not a smooth autonomous ODE. Its direct identification with a Hamiltonian time map already fails invertibility. An invertible extension or replacement by an Anosov flow may address that dynamical issue; it does not by itself address Sections 3–6 or prove the required conductivity limit.

## 7. A further exact bracket check for a changing magnetic field

Suppose one tries to use mechanical momenta p_1,p_2 with magnetic bracket \(\{p_1,p_2\}=b(\theta)\), adds a canonical clock \(\{\theta,I\}=1\), and sets all cross brackets with I and the mechanical variables to zero. Then the Jacobi identity for I,p_1,p_2 would require

\[
\{I,\{p_1,p_2\}\}+\{p_1,\{p_2,I\}\}
+\{p_2,\{I,p_1\}\}=-b'(\theta)=0.
\]

For a nonconstant field it fails. Thus this natural proposal is not even a Poisson system without extra terms. A correct extension must change the brackets or the force equations; energy preservation of the conductor's prescribed rotation alone does not supply a Hamiltonian realization. This is an algebraic check of the proposed lift, not a general obstruction to magnetic Hamiltonian systems.

## 8. The limit and Green–Kubo gaps remain after a lift

CLO's theorem is a diagonal large-system/fast-driver limit. It does not give a thermodynamic limit at a fixed positive microscopic epsilon. This is a genuine logical gap: the elementary remainder r_N(epsilon)=min(1,N^6 epsilon) tends to zero whenever epsilon_N≤N^(−alpha), alpha>6, but tends to one at every fixed epsilon>0. A new uniform estimate is needed to exchange these limits. Renaming epsilon_N as a coupling in a size-dependent Hamiltonian does not provide that estimate for a fixed microscopic conductor.

Convergence of expected empirical energy also does not imply a law of large numbers: random profiles e(t)+S g(t), with symmetric sign S and a nonzero bounded zero-integral g small enough to preserve nonnegativity, have mean e(t) while retaining order-one fluctuations. This example only explains the logical distinction; it is not asserted to obey the CLO equations or its initial-state class.

Finally, the current and equilibrium law of a lifted Hamiltonian include auxiliary energy and backreaction. CLO's conserved conductor energy and its limiting correlation constant cannot simply be renamed the canonical energy and Green–Kubo conductivity of that extension. A successful construction would have to prove those identifications and the appropriate limit order, or derive the boundary-reservoir law with reservoirs confined to the ends. None of the embeddings tested here supplies these missing results.

## 9. Literature status and independent exact checks

- **CLO:** [arXiv:2310.13338v5](https://arxiv.org/html/2310.13338v5); Inventiones Mathematicae 245, 1437–1504 (2026), [DOI](https://doi.org/10.1007/s00222-026-01429-1). Inspected the corrected primary version, particularly equations (2.1), (2.2), (2.5), and Theorem 2.7.
- **TL24:** Tran and Leok, [Geometric Methods for Adjoint Systems](https://link.springer.com/article/10.1007/s00332-023-09999-7), Journal of Nonlinear Science 34, 25 (2024). The cotangent/adjoint construction is established machinery.
- **SMAB26:** Shi, Moessner, Alert, Bukov, [Hamiltonian description of nonreciprocal interactions](https://arxiv.org/html/2505.05246v5), Nature Physics (2026), [DOI](https://doi.org/10.1038/s41567-026-03317-0). Section III explicitly distinguishes its generator from original energy and records the measure-zero constraint surface. Supplement S1.2.4 treats Lorentz-like-force embeddings. These results reinforce the scope distinction; they do not supply a Gibbs Fourier-law theorem for the embedded conductor.

`python3 check_lifts.py` uses SymPy for exact identities: an energy-preserving magnetic-like ODE and its lift, the loss of invariance when the original energy is added, all mixed cubic couplings in a canonical product, the Jacobi defect, and the Gaussian square completion/variance optimizer. Those finite symbolic checks do not replace the general proofs above. No equation from a frozen proof package was modified.

**Conclusion:** retain PC-001134 as unresolved. The tested cross-field shortcut is ruled out in its stated forms; a physically thermal, autonomous construction with nontrivial backreaction remains a separate research problem.
