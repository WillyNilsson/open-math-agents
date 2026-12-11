# Thermal overlap audit and completed bandwidth extension

**Date:** 11 December 2026. **Project direction:** Willy Nilsson. **Mathematics, formalization, and this internal review:** ChatGPT.

## Assessment

The finite-dimensional thermal overlap theorem in the handoff is mathematically sound. An independent energy-basis derivation recovers the stated quantities, constants, and two-level equality example. Its scope is arbitrary finite Hermitian Hamiltonians and arbitrary complex probes. The unitary corollary uses the operator norm. Neither locality nor integrability is required.

The result belongs to a well-developed family of thermal correlation, skew-information, and moment inequalities. A focused literature search did not identify this exact hyperbolic-secant/second-moment statement in the inspected sources. That is insufficient to establish priority. In particular, spectral probability measures, Jensen arguments, sharp one-moment envelopes, and endpoint extremizers are established techniques. The safe description is **a proved and formally checked sharp finite-dimensional inequality, with literature novelty unestablished**.

The continuation completes an additional sharp upper envelope when energy gaps are bounded. The spectral result, arbitrary-matrix Gibbs formulation, and actual unitary equality family have now compiled in Lean 4.35.0. The integrated audit covers all 24 named declarations across three new modules. I independently reviewed the parent-authored matrix bridge and matrix equality module and found no mathematical or scope discrepancy.

## 1. Independent derivation of the earlier theorem

Let \(H=H^\dagger\) act on a finite nonzero-dimensional complex Hilbert space, let \(\beta\in\mathbb R\), and set

\[
\rho=\frac{e^{-\beta H}}{\operatorname{Tr}e^{-\beta H}},\qquad
K=\sqrt\rho,\qquad C=[H,D].
\]

For any complex matrix \(D\), define

\[
Q=\operatorname{Tr}(K D^\dagger K D),\quad
R=\frac12\operatorname{Tr}\rho(D^\dagger D+DD^\dagger),\quad
V=\frac12\operatorname{Tr}\rho(C^\dagger C+CC^\dagger).
\]

All three are real and nonnegative. For example,
\(Q=\|\rho^{1/4}D\rho^{1/4}\|_{\rm HS}^2\), so the explicit real-part operation in Lean is harmless. Because a finite Gibbs state is positive definite, \(R=0\) implies \(D=0\), and then \(Q=V=0\).

Choose an orthonormal energy basis, put \(p_i=e^{-\beta E_i}/Z\), \(d_{ij}=|D_{ij}|^2\), and

\[
w_{ij}=\frac{p_i+p_j}{2}d_{ij},\qquad
\Delta_{ij}=E_i-E_j.
\]

Direct trace expansion gives

\[
R=\sum_{ij}w_{ij},\quad
V=\sum_{ij}w_{ij}\Delta_{ij}^2,\quad
Q=\sum_{ij}w_{ij}\operatorname{sech}(\beta\Delta_{ij}/2).
\]

The last equality uses the exact scalar identity

\[
\sqrt{p_ip_j}=\frac{p_i+p_j}{2}\operatorname{sech}\!\left(\frac\beta2(E_i-E_j)\right).
\]

For \(R>0\), normalize \(w_{ij}\) to a probability distribution and apply Jensen to \(f(y)=\operatorname{sech}\sqrt y\) on \([0,\infty)\). This yields

\[
R\operatorname{sech}\!\left(\frac{|\beta|}{2}\sqrt{V/R}\right)\le Q\le R.
\]

The needed scalar convexity is valid. For \(x=\sqrt y>0\), the sign of the second derivative is the sign of

\[
x(2\tanh^2x-1)+\tanh x
=x\tanh^2x+\bigl(\tanh x-x\operatorname{sech}^2x\bigr)>0.
\]

The bracket vanishes at zero and has derivative \(2x\operatorname{sech}^2x\tanh x\ge0\). Continuity supplies the endpoint. The old formal package proves convexity independently rather than assuming it.

If \(D=U\) is unitary, \(R=1\) and \(V\le\|[H,U]\|^2\), since each positive matrix \(C^\dagger C\) and \(CC^\dagger\) is at most \(\|C\|^2I\). Hence

\[
Q\ge\operatorname{sech}\!\left(\frac{|\beta|}{2}\|[H,U]\|\right).
\]

For \(H=\operatorname{diag}(-\kappa/2,\kappa/2)\) and the swap \(U=X\), direct calculation gives \(R=1\), \(V=\kappa^2\), \(\|[H,U]\|=|\kappa|\), and \(Q=\operatorname{sech}(\beta\kappa/2)\). Thus the constant and functional dependence of the lower bounds cannot be uniformly improved with only their stated inputs.

## 2. Completed extension: a sharp upper envelope

Assume \(\Omega>0\) and \(|E_i-E_j|\le\Omega\). The same convex function lies below its chord between zero and \((\beta\Omega/2)^2\). Therefore

\[
\boxed{\quad
R\operatorname{sech}\!\left(\frac{|\beta|}{2}\sqrt{V/R}\right)
\le Q\le
R-\frac{1-\operatorname{sech}(\beta\Omega/2)}{\Omega^2}V
\quad}
\]

when \(R>0\). The upper bound also holds when \(R=0\), and both bounds cover \(\beta=0\) and negative \(\beta\). The denominator \(\Omega^2\) requires positive \(\Omega\); when all energy gaps vanish, \(V=0\) and \(Q=R\) directly. The bandwidth assumption is an additional physical input. The upper envelope does not follow from the commutator norm alone.

The one-term secant inequality used in the proof is

\[
\operatorname{sech}(a x)
\le1-\frac{1-\operatorname{sech}(a\Omega)}{\Omega^2}x^2,
\qquad x^2\le\Omega^2,
\]

valid for every real \(a\). Multiplying by the nonnegative weights and summing gives the upper envelope.

### Sharpness at every admissible normalized moment

For the two-level energy list \((-\Omega/2,\Omega/2)\), choose the transition intensities

\[
d_{ij}=\begin{cases}1-r&i=j,\\r&i\ne j,\end{cases}
\qquad0\le r\le1.
\]

Then the verified identities are

\[
R=1,\qquad V=r\Omega^2,\qquad
Q=1-r+r\operatorname{sech}(\beta\Omega/2).
\]

This attains the upper envelope for every \(V\in[0,\Omega^2]\). These intensities are realized by the actual two-by-two unitary

\[
U_r=\begin{pmatrix}\sqrt{1-r}&i\sqrt r\\i\sqrt r&\sqrt{1-r}\end{pmatrix}.
\]

The spectral identities and positivity are in `ThermalEnvelope.lean`. The parent integration additionally proves the displayed matrix's unitarity, its intensities, its actual Gibbs responses, and its equality statement in `ThermalEnvelopeSharpness.lean`. The lower envelope is attained by a pure swap at gap \(\sqrt V\), which lies within the allowed bandwidth \(\Omega\). Consequently the two envelopes are individually sharp over the class of all finite Hamiltonians with bandwidth **at most** \(\Omega\), at any normalized moment \(V\in[0,\Omega^2]\).

Equivalently, writing \(I_\rho(D)=\tfrac12\|[\sqrt\rho,D]\|_{\rm HS}^2=R-Q\), the envelope supplies sharp bounds on the generalized skew information:

\[
\frac{1-\operatorname{sech}(\beta\Omega/2)}{\Omega^2}V
\le I_\rho(D)\le
R\left[1-\operatorname{sech}\!\left(\frac{|\beta|}{2}\sqrt{V/R}\right)\right].
\]

## 3. Literature comparison

The following comparisons concern the precise mathematical inputs and targets, without asserting a priority claim.

| Source | Relation to the present result |
| --- | --- |
| Wigner and Yanase, 1963, [Information Contents of Distributions](https://pmc.ncbi.nlm.nih.gov/articles/PMC300031/) | For Hermitian \(D\), \(R-Q\) is the established Wigner–Yanase skew information. The quantity itself and its interpretation as noncommuting quantum uncertainty are not introduced by this project. |
| Falk and Bruch, 1969, [Susceptibility and Fluctuation](https://journals.aps.org/pr/abstract/10.1103/PhysRev.180.442); detailed derivation in Björnberg and Ueltschi, [Section 4.1](https://arxiv.org/pdf/2204.12896) | The classic inequality relates a symmetric thermal correlation, a Duhamel correlation, and an expected double commutator, using a spectral measure and Jensen. Our target is the midpoint correlation and our input is a symmetric squared energy-transfer moment. These are related quantities with different kernels. |
| Petz, 1986, [Quasi-entropies for finite quantum systems](https://math.bme.hu/~petz/pdf/32quasi.pdf) | The unitary overlap is a standard quantum affinity. In the Petz convention, the order-one-half Rényi divergence is \(-2\log\operatorname{Tr}(\sqrt\rho\sqrt\sigma)\). Quasi-entropies and functional-calculus comparisons substantially predate this work. |
| Huo, December 2026, [Thermal Envelopes for Quantum Fisher Information](https://arxiv.org/pdf/2612.10986) | A particularly close recent preprint uses the same symmetric thermal spectral weights and sharp moment/cutoff methods. Its principal targets are QFI with \(\tanh^2\) kernels and Duhamel/f-sum constraints. The abstract and Section 2 already preclude a claim that the general thermal spectral-envelope approach is new. |
| Fuchs and van de Graaf, [Theorem 1, Eq. 46](https://arxiv.org/pdf/quant-ph/9712042) | Their standard fidelity/trace-distance comparison converts the unitary affinity lower bound into an operational distinguishability upper bound. This conversion is a corollary using established results. |

To make the Falk–Bruch distinction explicit, write \(x=\beta\Delta/2\), let expectation be with respect to \(w/R\), and let \(B\) be the Duhamel correlation. For positive \(\beta\), the spectral kernels are

\[
\frac QR=\mathbb E[\operatorname{sech}x],\quad
\frac BR=\mathbb E\!\left[\frac{\tanh x}{x}\right],\quad
\frac{\beta b}{4R}=\mathbb E[x\tanh x],\quad
\frac{\beta^2V}{4R}=\mathbb E[x^2],
\]

where \(b=\operatorname{Tr}\rho[D^\dagger,[H,D]]\), and the ratio \(\tanh x/x\) has its continuous value one at zero. Thus citing Falk–Bruch alone does not identify an identical theorem. It does establish the relevant mathematical lineage. A stronger novelty determination would require a wider citation-chain search, including skew-information and matrix-mean inequalities under other terminology.

The search used both available search engines, with terms involving hyperbolic secants, Gibbs/thermal affinities, commutator norms, skew information, Falk–Bruch, Duhamel correlations, Petz quasi-entropies, and symmetrized divergence bounds. No exact matching theorem was located in the inspected primary sources. This is a bounded search record, not evidence that no earlier statement exists.

## 4. Useful operational corollary, with established provenance

For \(\sigma=U^\dagger\rho U\), the overlap is \(A=\operatorname{Tr}(\sqrt\rho\sqrt\sigma)\). Define root fidelity \(F_{\rm root}=\|\sqrt\rho\sqrt\sigma\|_1\), so \(F_{\rm root}\ge A\). Fuchs–van de Graaf gives

\[
\frac12\|\rho-\sigma\|_1
\le\sqrt{1-F_{\rm root}^2}
\le\sqrt{1-A^2}
\le\tanh\!\left(\frac{|\beta|}{2}\|[H,U]\|\right).
\]

The two-level swap attains equality. This has a direct measurement interpretation, but should not be advertised as an independently new distinguishability principle.

Indeed, there is another derivation from known relative-entropy inequalities. With \(T=\tfrac12\|\rho-\sigma\|_1\) and \(L=\log\rho-\log\sigma\), measurement monotonicity and the sharp classical Jeffreys bound imply

\[
4T\operatorname{artanh}T\le
D(\rho\|\sigma)+D(\sigma\|\rho)
=\operatorname{Tr}((\rho-\sigma)L)
\le2T\|L\|.
\]

For \(T>0\), division gives \(T\le\tanh(\|L\|/2)\); the zero case is immediate. The unitary Gibbs setting has \(\|L\|=|\beta|\|[H,U]\|\). The classical sharp bound, including normalization conventions, is [Sason, Proposition 4, Eq. 19](https://arxiv.org/html/1403.7164v7). The quantum step is an application of standard relative-entropy data processing to the optimal binary distinguishing measurement. This argument is included to delimit novelty, not as a Lean verification claim.

## 5. A broader mathematically proved next target

The Jensen argument extends beyond unitarily related Gibbs states. For arbitrary positive-definite density matrices \(\rho,\sigma\), put

\[
L=\log\rho-\log\sigma,\qquad
M=\tfrac12\operatorname{Tr}((\rho+\sigma)L^2).
\]

Then

\[
\boxed{\quad
\operatorname{Tr}(\sqrt\rho\sqrt\sigma)
\ge\operatorname{sech}(\sqrt M/2)
\ge\operatorname{sech}(\|L\|/2).
\quad}
\]

For an explicit proof, let \(p_i,|i\rangle\) and \(q_j,|j\rangle\) be the spectral data of the two states, define \(c_{ij}=|\langle i|j\rangle|^2\), and use the normalized weights \(w_{ij}=(p_i+q_j)c_{ij}/2\). Their total is one. The affinity is their average of \(\operatorname{sech}((\log p_i-\log q_j)/2)\). Their squared-log-gap moment equals \(M\): expand \(L^2\), use cyclicity of trace, and use that each state commutes with its own logarithm. Jensen gives the first inequality. Positivity and normalization give \(M\le\|L\|^2\), proving the second.

This is the standard Nussbaum–Szkoła spectral construction. Its first-two-moment matching is recorded in [Tomamichel and Hayashi, Section V-A, Eq. 16](https://arxiv.org/html/1208.1478v3). Applying the secant/Jensen function here is our derived extension; novelty is unestablished. The reverse binary pair \(\rho=\operatorname{diag}(p,1-p)\), \(\sigma=\operatorname{diag}(1-p,p)\) attains equality for every prescribed positive \(\|L\|\).

There is an even shorter reduction to the already formalized unitary thermal theorem. On the direct sum of two copies of the original Hilbert space, take

\[
\mathcal H=\begin{pmatrix}-\log\rho&0\\0&-\log\sigma\end{pmatrix},\qquad
\mathcal U=\begin{pmatrix}0&I\\I&0\end{pmatrix},\qquad\beta=1.
\]

The Gibbs state is \(\operatorname{diag}(\rho,\sigma)/2\). Its swap overlap is the original affinity, its symmetric energy moment is \(M\), and the swap commutator has norm \(\|L\|\). The earlier theorem therefore gives the result directly. This block reduction is a promising route to a short formalization because it avoids a new two-basis spectral theorem.

**Status:** this general two-state extension has complete mathematical derivations above. It is not in the Lean modules delivered in this continuation. It should be registered as proved on paper and awaiting formalization, separately from the completed thermal bandwidth theorem.

## 6. Strongest next thermal question: remove the global bandwidth

A global Hamiltonian bandwidth can grow with system size even when the probe is local. A more useful continuation is to replace that bandwidth by a fourth energy-transfer moment, determined by a double commutator. This direction already yields the following paper theorem.

Define \(C_2=[H,[H,D]]\),

\[
W=\tfrac12\operatorname{Tr}\rho(C_2^\dagger C_2+C_2C_2^\dagger),
\qquad I=R-Q.
\]

For \(V>0\), and consequently \(R,W>0\),

\[
\boxed{\quad
I\ge\frac{V^2}{W}
\left[1-\operatorname{sech}\!\left(\frac{|\beta|}{2}\sqrt{W/V}\right)\right].
\quad}
\]

This gives an upper bound on \(Q\) without any spectral cutoff. It is sharp for every feasible triple \((R,V,W)\), where feasibility requires \(V^2\le RW\). The existing Jensen upper bound on \(I\) remains available, but equality in that upper bound requires a constant nonzero squared gap when \(\beta\ne0\); it should not be claimed attained at every fixed fourth moment.

### Proof

In the energy basis, put \(y=\Delta^2\), \(c=|\beta|/2\), and \(g(y)=1-\operatorname{sech}(c\sqrt y)\). Then

\[
R=\sum w,\quad V=\sum wy,\quad W=\sum wy^2,\quad I=\sum wg(y).
\]

The function \(h(y)=g(y)/y\), continuously extended to zero, is convex. To see this, use the standard Brownian interval-exit identity: for the first exit time \(\tau\) of standard Brownian motion from \((-1,1)\),

\[
\mathbb E e^{-s\tau}=\operatorname{sech}\sqrt{2s}.
\]

This identity is recorded, with its source, in [De-la-Peña, Hernández-del-Valle, and Pacheco-González, ANZIAM J. 50 (2009), p. 447](https://doi.org/10.1017/S144618110900025X). Set \(T=c^2\tau/2\). Then

\[
h(y)=\mathbb E\left[\frac{1-e^{-Ty}}y\right]
=\mathbb E\int_0^T e^{-sy}\,ds.
\]

Each integrand is convex in \(y\), and integration preserves convexity. The value at zero is finite because \(\mathbb E\tau=1\). When \(c=0\), the function is identically zero.

The size-biased weights \(\nu=wy/V\) sum to one and have mean \(\sum\nu y=W/V\). Applying Jensen gives

\[
I=V\sum\nu h(y)\ge Vh(W/V)
=\frac{V^2}{W}\bigl[1-\operatorname{sech}(c\sqrt{W/V})\bigr].
\]

For equality, choose \(\Omega^2=W/V\), \(r=V^2/(RW)\), and \(D=\sqrt R\,U_r\) in the two-level system above. All positive size-biased weight is concentrated at \(y=\Omega^2\). The resulting moments are exactly \(R,V,W\). In the normalized case \(R=1\), the probe itself is unitary.

**Status and next action:** the proof above is complete on paper, using the cited classical Laplace-transform identity. It has not been formalized in Lean and has not undergone a separate priority search. The key formalization task is convexity of \((1-\operatorname{sech}\sqrt y)/y\), either by an elementary derivative proof or a positive integral/product representation. Once that lemma is formalized, the finite Jensen and matrix bridges should follow the same architecture as the completed envelope. This is the strongest next thermal direction because it replaces an extensive global parameter by actual probe-dependent commutator moments.

## 7. Formal deliverable, matrix review, and exact scope

`thermal_envelope/ThermalEnvelope.lean` imports the earlier `ThermalGibbs` module. Its principal declarations are:

- `ThermalOverlap.cosh_scaled_secant`;
- `ThermalOverlap.finite_spectral_bandwidth_upper`;
- `ThermalOverlap.gibbsOverlap_bandwidth_upper`;
- `ThermalOverlap.gibbsOverlap_bandwidth_bounds`;
- `ThermalOverlap.mixedTwoLevel_upper_saturates`.

The file also defines and evaluates the mixed two-level intensities. It contains 11 named declarations in total, including the definition and helper lemmas. Local compilation produced an empty log. The complete development axiom audit allows only `propext`, `Classical.choice`, and `Quot.sound`; every declaration passed. No `sorry`, `admit`, added axioms, or `native_decide` appear in the source. The integrated three-module audit, `envelope_verification.json`, reports 24 declarations, all audited, no source drift, no unexpected axioms, and empty compilation logs for all three new source modules.

I inspected `ThermalMatrixEnvelope.lean` and `ThermalEnvelopeSharpness.lean` in full. The former transports all three quantities through `matrix_spectral_responses`, then rewrites the exponential half-density as the canonical square root of the actual Gibbs density. The latter proves unitarity and squared-entry intensities of an actual two-level complex matrix before applying the spectral equalities. Its range assumptions \(0\le r\le1\) are exactly those needed for the square roots. The upper envelope assumes \(\Omega>0\); the equality identity allows any nonzero \(\Omega\), which is algebraically valid. The interval corollary correctly converts an enclosing energy interval into an absolute-gap bound. The trace-deficit corollary is an algebraic rearrangement of the paired inequalities. No mathematical error was found.

The integrated runner rebuilds all three new modules and records hashes of the existing verified scalar/matrix dependency objects. Its `fresh_build` field refers to those three new modules. The prior prerequisite packages retain their own source-build receipts and reproducibility runners; they were not recompiled by the three-module runner itself. A future full reproduction should run the prior thermal matrix verifier followed by the new envelope verifier, or use the combined CI sequence. This distinction is explicit in the audit evidence.
