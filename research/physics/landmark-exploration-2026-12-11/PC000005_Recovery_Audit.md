# PC-000005: global information recovery versus local thermality

This is an exploratory mathematical audit for the [Physics Commons black-hole information problem](https://openrsi.foundation/openrsi-physics/#commons/p/PC-5). It derives a useful general obstruction and checks an explicit counterexample to a stronger inference that does not follow. It does not construct an evaporating black hole or settle that problem. The ideas belong to established quantum information theory; no priority or novelty claim is made.

## A sharp operational obstruction

Let the unknown input live in a finite-dimensional Hilbert space `A` of dimension `d ≥ 2`. Let `N` be a completely positive, trace-preserving map from inputs to all collected radiation `R`, and let `D` be a completely positive, trace-preserving decoder from `R` back to `A`. For any density matrix `τ` on `R`, define the replacement channel

\[
\mathcal R_\tau(X)=\operatorname{Tr}(X)\tau.
\]

It is crucial that `τ` is independent of the encoded input. The code space should therefore hold fixed the macroscopic charges and other parameters on which the proposed thermal state depends.

Use the diamond norm, which tests the channel even when its input is entangled with an arbitrary reference. Define errors in the usual half-norm convention:

\[
\varepsilon=\frac12\|\mathcal N-\mathcal R_\tau\|_\diamond,
\qquad
\delta=\frac12\|\mathcal D\mathcal N-\mathrm{id}_A\|_\diamond.
\]

Then

\[
\boxed{\varepsilon+\delta\ge 1-d^{-2}.}
\]

This applies to every such channel and decoder, independently of Hamiltonians, interaction locality, radiation dimension or a proposed microscopic mechanism. The physical application still requires that the channel and its error bound genuinely describe the process in question.

### Proof

Since a quantum channel is contractive in diamond norm under post-composition, the triangle inequality gives

\[
\begin{aligned}
\|\mathrm{id}_A-\mathcal D\mathcal R_\tau\|_\diamond
&\le\|\mathrm{id}_A-\mathcal D\mathcal N\|_\diamond
  +\|\mathcal D(\mathcal N-\mathcal R_\tau)\|_\diamond\\
&\le2\delta+2\varepsilon.
\end{aligned}
\]

Write `σ = D(τ)`. Then `D Rτ = Rσ`. Introduce a reference `A'` of dimension `d` and the maximally entangled vector

\[
|\Phi_d\rangle=d^{-1/2}\sum_{j=1}^d|j\rangle_{A'}|j\rangle_A.
\]

The identity channel leaves its rank-one density matrix `Φd` unchanged; the replacement channel produces `I/d ⊗ σ`. Their probabilities for the projector `Φd` are respectively `1` and

\[
\langle\Phi_d|(I/d\otimes\sigma)|\Phi_d\rangle
=\operatorname{Tr}(\sigma)/d^2=1/d^2.
\]

Trace distance is at least the difference of the probabilities of any measurement event. Consequently

\[
\frac12\|\mathrm{id}_A-\mathcal R_\sigma\|_\diamond
\ge\frac12\|\Phi_d-I/d\otimes\sigma\|_1
\ge1-d^{-2}.
\]

Combining the inequalities proves the claim. In particular, if global input-independence is exact, no decoder has error smaller than `1−d⁻²` in this convention.

### Sharpness

The completely depolarizing replacement channel `R_(I/d)` is the uniform average of the `d²` discrete Weyl unitary conjugations. Separating the identity term and using the triangle inequality gives

\[
\|\mathrm{id}-\mathcal R_{I/d}\|_\diamond\le2(1-d^{-2}).
\]

The maximally entangled test above gives the reverse inequality. For

\[
\mathcal N_p=p\,\mathrm{id}+(1-p)\mathcal R_{I/d},\quad 0\le p\le1,
\qquad \mathcal D=\mathrm{id},
\]

we have `ε = p(1−d⁻²)` and `δ = (1−p)(1−d⁻²)`. Equality therefore occurs along the entire interpolation. A universal improvement of the constant would need additional assumptions.

This written derivation is a basic consequence of channel distinguishability. The broader setting is developed in [Braunstein–Pati's no-hiding result](https://arxiv.org/abs/gr-qc/0603046) and [Kretschmann–Schlingemann–Werner's information-disturbance theorem](https://arxiv.org/abs/quant-ph/0605009). Those are prior results, not claims of this exploration.

## Why local thermality does not supply the hypothesis

The global replacement-channel assumption above is much stronger than saying that each small radiation subsystem has an input-independent reduced state. Here is an explicit known construction, due to [Cleve, Gottesman and Lo](https://arxiv.org/abs/quant-ph/9901025). Arithmetic in the labels is modulo three:

\[
V|s\rangle=\frac1{\sqrt3}\sum_{r=0}^{2}|r,r+s,r+2s\rangle.
\]

The encoded basis vectors are orthonormal. Every single-share marginal of `VρV†` is `I/3` for every trace-one input matrix `ρ`. Apply the basis permutation

\[
U_{01}|a,b\rangle=|b-a,2b-a\rangle
\]

to the first two shares. For any input vector `|ψ⟩`,

\[
(U_{01}\otimes I)V|\psi\rangle
=|\psi\rangle\otimes\frac1{\sqrt3}\sum_{z=0}^{2}|z,z\rangle.
\]

Discarding the final two factors recovers the unknown input exactly. This is compatible with every individual share being perfectly mixed: the relevant recoverable information is present in joint degrees of freedom.

The companion Lean proof checks the encoding normalization, all three marginal identities for arbitrary complex matrices, and this explicit recovery from shares 0 and 1. This is the exact finite-dimensional assumption test performed here. It contains no claim that the code arises from black-hole dynamics. The paper establishes the broader any-two recovery property; that additional symmetry is not a theorem asserted by the companion file.

## What an actual next theorem must establish

An operational formulation should specify the full channel and a common decoder on an entire code space, with an error bound valid also for entangled inputs. A calculation for one chosen input, or an entropy curve by itself, does not identify that channel: both a unitary channel and a channel that replaces every input by a fixed pure state output zero entropy on all pure inputs, while only one preserves an arbitrary unknown state. This observation does not invalidate a gravitational entropy calculation; it says what additional inference needs justification.

The [Almheiri–Hartman–Maldacena–Shaghoulian–Tajdini review](https://arxiv.org/abs/2006.06872) explains progress in calculating fine-grained radiation entropy and reconstructing information, while distinguishing this from a complete microscopic derivation. A worthwhile continuation should target the missing bridge: derive an operational recovery or obstruction bound from a controlled gravitational model, with the input space, observables, factorization or algebraic replacement, and regulator limits stated explicitly.

For this exploration, the conclusion is narrower and concrete. Local thermal marginals cannot be upgraded to global channel erasure without an additional argument. If global erasure is instead established on a `d`-dimensional code, the displayed sharp bound quantifies exactly how far perfect reconstruction must fail. A physically derived hypothesis connecting those alternatives would be substantive progress; the finite-dimensional audit alone is not a landmark solution.
