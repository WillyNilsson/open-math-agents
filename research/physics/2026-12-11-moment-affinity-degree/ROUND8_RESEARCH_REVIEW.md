# Fourth moments, thermal Krylov coefficients, and arbitrary faithful states

Research direction: Willy Nilsson. Mathematical analysis, source review, and formalization: ChatGPT. Review date: 11 December 2026.

## 1. Review of the thermal fourth-moment statements

I independently reviewed `MomentAveraging.lean`, `FourthMomentMatrixBridge.lean`, `FourthMomentSpectral.lean`, and `FourthMomentMatrix.lean`. Their mathematical scope and normalization are consistent. The same symmetrized Gibbs spectral weights are used for every moment; the matrix bridge uses actual nested commutators and the normalized matrix exponential. The factors of two in the weights and in `abs(beta)/2` are correct.

For a finite Hermitian Hamiltonian, any real inverse temperature, and any complex probe, set

\[
\rho=e^{-\beta H}/\operatorname{Tr}e^{-\beta H},\qquad
\mathcal R_\rho(B)=\tfrac12\operatorname{Tr}\rho(B^\dagger B+BB^\dagger),
\]

\[
R=\mathcal R_\rho(D),\quad
V=\mathcal R_\rho([H,D]),\quad
W=\mathcal R_\rho([H,[H,D]]),\quad
Q=\operatorname{Tr}(\sqrt\rho D^\dagger\sqrt\rho D).
\]

Then `Q` is real, and the deficit is

\[
I=R-Q=\tfrac12\|[\sqrt\rho,D]\|_{\rm HS}^2.
\]

For `V>0`, the main bound is

\[
I\ge \frac{V^2}{W}
\left[1-\operatorname{sech}\left(\frac{|\beta|}{2}\sqrt{W/V}\right)\right].
\tag{1}
\]

No energy bandwidth is assumed. The second commutator is squared through the positive symmetrized response; it must not be replaced by an unsquared nested-commutator expectation. The feasibility inequality is `V^2 <= R*W`, and `V>0` implies `R,W>0`.

For `V=0`, faithfulness of the Gibbs density gives `[H,D]=0`, hence `W=I=0`. Explain this branch separately in ordinary mathematical prose. The unconditional Lean statements use total real division, so their zero branch evaluates to zero without an undefined expression. At `beta=0`, `I=0` for every probe.

The paired overlap envelope combines (1) with the earlier lower bound `Q >= R*sech((abs(beta)/2)*sqrt(V/R))`. The upper endpoint for `Q` is attained for every feasible positive triple `(R,V,W)`. The older lower endpoint is sharp when only `R,V` are prescribed; do not claim it is attained for every prescribed fourth moment.

The completed formal matrix module also supplies a Hermitian sharpness witness: take `Omega=sqrt(W/V)`, `r=V^2/(R*W)`, `H=diag(-Omega/2,Omega/2)`, and

\[
D=\sqrt R\begin{pmatrix}\sqrt{1-r}&\sqrt r\\
\sqrt r&-\sqrt{1-r}\end{pmatrix}.
\]

Its unscaled matrix is a Hermitian unitary, with diagonal intensities `1-r` and off-diagonal intensities `r`. The previously formalized mixed unitary has the same intensities. The exported declaration `ThermalMatrix.every_feasible_fourthMoment_attained` now verifies this Hermitian realization for every feasible positive triple.

## 2. A precise two-Lanczos-coefficient corollary

Parker, Cao, Avdoshkin, Scaffidi, and Altman define the standard and Wightman thermal inner products in Eqs. (59)-(60) of [1]. Their Eq. (61) gives the sech spectral filter. Appendix A applies at finite temperature and records `mu_2=b_1^2` and `mu_4=b_1^4+b_1^2*b_2^2`. These ingredients are prior work; the following is an algebraic interpretation of our fourth-moment bound.

Use the **standard symmetrized thermal inner product**

\[
(A,B)_S=\tfrac12\operatorname{Tr}\rho(A^\dagger B+BA^\dagger),
\qquad \mathcal L A=[H,A].
\]

For a Hermitian probe `D` with `R=(D,D)_S>0`, start Lanczos with

\[
O_0=D/\sqrt R,\qquad O_{-1}=0,\qquad b_0=0.
\]

The Liouvillian is self-adjoint in this inner product. The spectral weights of a Hermitian probe are symmetric under the energy-gap sign change. Consequently all odd moments vanish, and all Lanczos diagonal coefficients vanish wherever the recurrence is defined. No centering of `D` is required for this parity statement.

The normalized spectral moments are

\[
\mu_2=V/R=b_1^2,\qquad
\mu_4=W/R=b_1^4+b_1^2b_2^2.
\]

For `b_1>0`, this converts (1) into

\[
\boxed{\frac IR\ge
\frac{b_1^2}{b_1^2+b_2^2}
\left[1-\operatorname{sech}\left(
\frac{|\beta|}{2}\sqrt{b_1^2+b_2^2}\right)\right].}
\tag{2}
\]

If the Krylov recurrence terminates after `O_1`, set `b_2=0`; then the spectral measure is supported at the two opposite nonzero frequencies, and (2) is exact. If `b_1=0`, then `[H,D]=0`, the recurrence terminates at the initial vector, and `I=0`; do not form the displayed fraction in this branch. If `R=0`, faithfulness gives `D=0`.

Centering is optional but must be applied consistently. Replacing `D` by `D-Tr(rho D)*I` leaves `V,W,I` unchanged and replaces `R` by the thermal variance. The normalized Lanczos coefficients then change. Equation (2) applies with the coefficients and `R` of the same selected probe. It does not concern the coefficients computed in the Wightman inner product.

The Hermitian two-level witness in Section 1 shows written sharpness of (2) for arbitrary `b_1>0,b_2>=0`: choose `Omega^2=b_1^2+b_2^2` and `r=b_1^2/(b_1^2+b_2^2)`. For positive `b_2`, its spectral measure has support `{0,-Omega,+Omega}`, so the Krylov construction terminates after three vectors. No chaotic-growth hypothesis is used.

## 3. Faithful-state affinity: interpretation and standard foundations

Let `rho,sigma` be positive-definite density matrices on the same finite-dimensional Hilbert space. Use natural logarithms and define

\[
X=\log\rho,\quad Y=\log\sigma,\quad L=X-Y,
\quad M=\tfrac12\operatorname{Tr}[(\rho+\sigma)L^2],
\quad \mathcal A=\operatorname{Tr}(\sqrt\rho\sqrt\sigma).
\]

The lower bounds are

\[
\mathcal A\ge \operatorname{sech}(\sqrt M/2)
\ge\operatorname{sech}(\|L\|_{\rm op}/2).
\tag{3}
\]

`A` is the quantum affinity, also the Petz order-one-half overlap. It is not in general the Uhlmann root fidelity `||sqrt(rho)*sqrt(sigma)||_1`, although the latter is at least the affinity. Likewise, `M` is an **uncentered**, symmetrized second moment. With relative-entropy variance `V_rel`,

\[
M=\tfrac12\bigl[V_{\rm rel}(\rho\|\sigma)+D(\rho\|\sigma)^2
+V_{\rm rel}(\sigma\|\rho)+D(\sigma\|\rho)^2\bigr].
\]

For spectral decompositions with positive eigenvalues `p_i,q_j`, let

\[
P_{ij}=p_i|\langle i|j\rangle|^2,\qquad
Q_{ij}=q_j|\langle i|j\rangle|^2,\qquad
z_{ij}=\log p_i-\log q_j,\qquad
w_{ij}=(P_{ij}+Q_{ij})/2.
\]

These are the established Nussbaum-Szkoła distributions. Their first two log-likelihood moments are identified with the quantum moments in Tomamichel-Hayashi, Section V-A, Eq. (16) [4]. The general standard quantum `f`-divergence transfer is Theorem 3.8 of Androulakis-John [5]. In this notation,

\[
\sum w_{ij}=1,\qquad M=\sum w_{ij}z_{ij}^2,
\qquad\mathcal A=\sum w_{ij}\operatorname{sech}(z_{ij}/2).
\]

Equation (3) is therefore a scalar convexity/Jensen consequence followed by `M<=||L||^2`. The spectral reduction and transfer method should be credited to that literature.

The log-squared quantity is itself a symmetric classical `f`-divergence under this reduction, for

\[
f(t)=\tfrac12(t+1)(\log t)^2,
\qquad
f''(t)=\frac{(t-1)\log t+t+1}{t^2}>0.
\]

Sharp comparison of `f`-divergences is a well-developed general subject; see [6]. The specific expression in (3) was not located verbatim in this bounded search. That is not a priority determination.

## 4. A complete written fourth-moment theorem for state pairs

The state-pair envelope and its ordered fourth-moment matrix bridge below are now Lean verified in `faithful_states/FaithfulFourth.lean`. The qubit realization and complete attainable-range characterization remain written results.

Define the ordered polynomial

\[
T=X^2-2XY+Y^2,
\qquad
N=\tfrac12\operatorname{Re}\operatorname{Tr}
\left(\rho TT^\dagger+\sigma T^\dagger T\right).
\tag{4}
\]

Then `N>=M^2`. If `M>0`,

\[
\boxed{
\operatorname{sech}(\sqrt M/2)\le\mathcal A
\le 1-\frac{M^2}{N}
\left[1-\operatorname{sech}\left(\tfrac12\sqrt{N/M}\right)\right].}
\tag{5}
\]

If `M=0`, then `rho=sigma`, `N=0`, and `A=1`.

### Block proof

On the direct sum of two copies of the original Hilbert space, take

\[
\mathbb H=\begin{pmatrix}-X&0\\0&-Y\end{pmatrix},
\quad\mathbb U=\begin{pmatrix}0&I\\I&0\end{pmatrix},
\quad\varrho=\frac12\begin{pmatrix}\rho&0\\0&\sigma\end{pmatrix}.
\]

At inverse temperature one, `varrho` is exactly the normalized Gibbs density of `H`, because `Tr(exp X)=Tr(exp Y)=1`. Direct multiplication gives

\[
[\mathbb H,\mathbb U]=
\begin{pmatrix}0&-L\\L&0\end{pmatrix},
\qquad
[\mathbb H,[\mathbb H,\mathbb U]]=
\begin{pmatrix}0&T\\T^\dagger&0\end{pmatrix}.
\]

The unitary response, regularized overlap, second moment, and fourth moment of this block problem are respectively `1,A,M,N`. Apply the thermal moment feasibility and fourth-moment envelope to obtain (5). The same first commutator has operator norm `||L||`, giving the norm version of (3).

### Spectral check and the noncommutativity issue

Because

\[
\langle i|T|j\rangle=(\log p_i-\log q_j)^2\langle i|j\rangle,
\]

formula (4) is precisely

\[
N=\sum_{ij}w_{ij}z_{ij}^4.
\]

In general it is **not** `Tr[(rho+sigma)*(log(rho)-log(sigma))^4]/2`. The first-two-log-moment matching in [4] does not justify such a fourth-power substitution for noncommuting states.

### Sharp qubit realization for every feasible positive `(M,N)`

Every `M>0,N>=M^2` is realized by faithful qubit states, and the upper bound in (5) is attained. Put

\[
\Omega=\sqrt{N/M},\qquad r=M^2/N\in(0,1],
\qquad p_\pm=\frac{e^{\pm\Omega/2}}{2\cosh(\Omega/2)}.
\]

Choose

\[
\rho=\begin{pmatrix}p_+&0\\0&p_-\end{pmatrix},
\qquad
U_r=\begin{pmatrix}\sqrt{1-r}&i\sqrt r\\i\sqrt r&\sqrt{1-r}\end{pmatrix},
\qquad \sigma=U_r\rho U_r^\dagger.
\tag{6}
\]

Both states are positive definite for all permitted parameters. Their Nussbaum-Szkoła log-gap measure has weight `1-r` at zero and weights `r/2` at each of `+Omega,-Omega`. Consequently,

\[
M_{\rm actual}=r\Omega^2=M,\qquad
N_{\rm actual}=r\Omega^4=N,\qquad
\mathcal A=1-r+r\operatorname{sech}(\Omega/2).
\]

This is the right endpoint of (5). The states are noncommuting for `0<r<1` and commute at `r=1`, where they are the reversed binary pair. Thus fixed-(M,N) sharpness already holds within qubit pairs, without an extra common-mass state.

As a concrete check on the incorrect fourth-power substitution, in this family `L^2=M*I`, so the naive fourth-power expression equals `M^2`, whereas the correct `N=r*Omega^4` is larger when `0<r<1`. For `Omega=1,r=1/2`, these are respectively `1/4` and `1/2`.

An alternative fully commuting realization is available when `r<1`:

\[
\rho=\operatorname{diag}(1-r,rp_+,rp_-),\qquad
\sigma=\operatorname{diag}(1-r,rp_-,rp_+).
\]

It has the same moments and affinity. At `r=1`, remove the common zero component and use the two-state pair to retain faithfulness. The qubit construction (6) avoids this dimension change.

The lower endpoint of (5) is sharp as a function of `M` alone, via `r=1`. For a prescribed `N>M^2`, it generally is not attained. The upper endpoint is attained for every feasible positive pair `(M,N)` by (6).

## 5. Literature positioning and safe wording

The search used both search engines, exact-kernel queries, and primary sources around thermal skew information, fourth commutator moments, thermal spectral measures, Nussbaum-Szkoła distributions, and sharp `f`-divergence comparisons. It did not establish priority for (1), (3), or (5).

- The standard/Wightman sech identity and low-order Lanczos moment identities are explicit in [1]. They are not new ingredients.
- The exact two-level Wigner-Yanase formula `I=(Omega_x^2/v^2)*(1-sech(beta*v))` appears in the 2024 supplemental material of García-Pintos et al., Eq. (A34) [2]. The elementary two-level sech dependence is therefore established prior work.
- Huo's December 2026 preprint [3] develops sharp thermal moment envelopes for quantum Fisher information using other kernels and static correlators. Its introduction explicitly places the Jensen and Chebyshev-Markov-Krein moment framework in classical theory. Inspection did not identify (1) verbatim. This is a relevant recent preprint, not a basis for a claim that the general method is new.
- The quantum-to-classical log-moment transfer is established in [4]-[5], and finite-support extremal comparisons for divergence constraints are a general prior framework [6]. General optimal moment inequalities are also treated in [7].
- Additional recent candidates surfaced: Kimura, *Hiai-Petz Skew Informations and Sharp Uncertainty Relations for a Single Observable*, arXiv:2609.13870; Yanagi, *Bounds on non-hermite Wigner-Yanase-Dyson skew information*, arXiv:2609.27426. Their accessible primary abstracts concern extremal state eigenvalues. Full PDFs were not accessible in this search, so they have not been comprehensively ruled out as prior work.

Suggested wording:

> We give an explicit sharp fourth-moment envelope for thermal Wigner-Yanase deficit, derive its application to arbitrary faithful-state affinity through a block Gibbs construction, and provide a Lean verification of the stated finite-dimensional results. The spectral and moment methods have classical and quantum-information precedents. We have not established priority for the resulting closed-form inequalities.

Only describe a state-pair or sharpness statement as Lean verified when its corresponding proof and axiom audit have completed. The written qubit realization and Lanczos interpretation in this note are independent mathematical arguments, not additional exported Lean theorems.

## Primary references

1. D. E. Parker, X. Cao, A. Avdoshkin, T. Scaffidi, E. Altman, *A Universal Operator Growth Hypothesis*, Phys. Rev. X **9**, 041017 (2019), Eqs. (55), (59)-(61), Appendix A. [Publisher and full paper](https://journals.aps.org/prx/abstract/10.1103/PhysRevX.9.041017).
2. L. P. García-Pintos et al., *Estimation of Hamiltonian Parameters from Thermal States*, Phys. Rev. Lett. **133**, 040802 (2024). [Publisher](https://journals.aps.org/prl/abstract/10.1103/PhysRevLett.133.040802); [author-hosted supplemental material, Eq. (A34)](https://hub.jqi.umd.edu/sites/default/files/2024-07/ThermalSupp.pdf).
3. S. Huo, *Thermal Envelopes for Quantum Fisher Information: Static-Correlator Bounds and Thermodynamic-Limit Witness Ceilings*, December 2026 preprint. [arXiv:2612.10986](https://arxiv.org/pdf/2612.10986).
4. M. Tomamichel and M. Hayashi, *A Hierarchy of Information Quantities for Finite Block Length Analysis of Quantum Tasks*, Section V-A, Eq. (16). [arXiv:1208.1478v3](https://arxiv.org/html/1208.1478v3).
5. G. Androulakis and T. C. John, *Quantum f-divergences via Nussbaum-Szkoła Distributions and Applications to f-divergence Inequalities*, Theorem 3.8. [arXiv:2308.02929](https://arxiv.org/pdf/2308.02929). Its quantity called quantum total variation is a standard f-divergence and is explicitly distinguished from trace distance; do not conflate those conventions.
6. A. Guntuboyina, S. Saha, G. Schiebinger, *Sharp Inequalities for f-divergences*, IEEE Trans. Information Theory **60** (2014), 104-121. [arXiv:1302.0336](https://arxiv.org/abs/1302.0336).
7. D. Bertsimas and I. Popescu, *Optimal Inequalities in Probability Theory: A Convex Optimization Approach*, SIAM J. Optimization **15** (2005), 780-804. [DOI:10.1137/S1052623401399903](https://epubs.siam.org/doi/10.1137/S1052623401399903).
