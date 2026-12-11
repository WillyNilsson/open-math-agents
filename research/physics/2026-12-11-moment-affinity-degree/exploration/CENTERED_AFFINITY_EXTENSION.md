# Centered logarithmic affinity and sharp Gibbs perturbation bounds

**11 December 2026. Status: complete written finite-dimensional theorem, with an independent internal review and separate numerical diagnostics. This extension is not a Lean theorem in this round.**

The faithful-state formal package proves an affinity lower bound from the second logarithmic moment and its operator-norm consequence. A weighted version of the same literal two-block construction gives a stronger bound that removes irrelevant scalar shifts. This note gives the full reduction, a self-contained proof of the required unitary thermal inequality, sharp commuting examples, and the precise trace-distance convention.

## 1. Statement for arbitrary faithful states

Let rho and sigma be positive-definite complex matrices on the same nonzero finite-dimensional Hilbert space, with trace one. They need not commute. All logarithms and square roots below are the canonical Hermitian logarithms and positive square roots. Define

\[
L=\log\rho-\log\sigma,\qquad
\mathcal A(\rho,\sigma)=\operatorname{Tr}(\sqrt\rho\sqrt\sigma).
\]

The affinity is real and lies in `(0,1]`: cyclicity expresses it as the trace of a positive matrix, and Hilbert–Schmidt Cauchy–Schwarz bounds it by one. It is not, in general, the Uhlmann root fidelity.

For **every real scalar** c,

\[
\boxed{\mathcal A(\rho,\sigma)\ \ge\
\frac{\cosh(c/2)}{\cosh(\|L-cI\|_{\rm op}/2)}.}
\tag{1}
\]

In particular, let a and b be the largest and smallest eigenvalues of L, and let `osc(L)=a-b`. Choose `c=(a+b)/2`; then `||L-cI||=(a-b)/2`, so

\[
\boxed{\mathcal A(\rho,\sigma)\ \ge\
\frac{\cosh((a+b)/4)}{\cosh((a-b)/4)}
\ \ge\ \operatorname{sech}(\operatorname{osc}(L)/4).}
\tag{2}
\]

The ratio bound is sharp for every possible strict pair `a>0>b`, as shown below. The uncentered choice `c=0` recovers the earlier norm bound `sech(||L||/2)`. Equation (2) also dominates that norm-only bound. The second-moment lower bound can provide additional information; no dominance over that moment bound is asserted.

## 2. A self-contained unitary thermal lemma

For any Hermitian finite matrix H, set `tau=exp(-H)/Tr(exp(-H))`. For any unitary U, the needed lemma is

\[
\operatorname{Tr}(\sqrt\tau\,U\sqrt\tau\,U^*)
\ge \operatorname{sech}(\|[H,U]\|_{\rm op}/2).
\tag{3}
\]

Here inverse temperature is one; any inverse temperature can be absorbed into H. This is the norm consequence of the actual Gibbs-unitary theorem already formalized in the earlier thermal-matrix package. The following spectral argument proves the statement independently on paper.

Diagonalize H, with eigenvalues `h_j` and Gibbs probabilities `p_j`. Put

\[
w_{jk}=\frac{p_j+p_k}{2}|U_{jk}|^2,\qquad x_{jk}=(h_j-h_k)^2.
\]

Unitarity gives `sum w_jk=1`, and the Gibbs ratio identity gives

\[
\operatorname{Tr}(\sqrt\tau U\sqrt\tau U^*)
=\sum_{jk}w_{jk} f(x_{jk}),\qquad
f(x)=\operatorname{sech}(\sqrt x/2).
\]

The function f is decreasing and convex on `[0,infinity)`. For completeness, if `t=sqrt(x)/2>0`,

\[
f''(x)=\frac{\operatorname{sech}t}{64t^3}
\bigl[\tanh t-t+2t\tanh^2t\bigr]\ge0.
\]

The bracket vanishes at zero and its derivative is `tanh(t)^2+4t tanh(t) sech(t)^2>=0`. Continuity at zero follows from `f(x)=1-x/8+5x^2/384+O(x^3)`. Finally, with `C=[H,U]`,

\[
\sum_{jk}w_{jk}x_{jk}
=\tfrac12\operatorname{Tr}\bigl(\tau(C^*C+CC^*)\bigr)
\le\|C\|_{\rm op}^2.
\]

Jensen's inequality and monotonicity of f prove (3). Every weight here is obtained from the actual matrices; no moment-matching assumption or shared eigenbasis of the two states is used.

## 3. Literal weighted block reduction

On the direct sum of two copies of the original Hilbert space, define

\[
H_c=\begin{pmatrix}-\log\rho+cI/2&0\\0&-\log\sigma-cI/2\end{pmatrix},
\qquad
U=\begin{pmatrix}0&I\\I&0\end{pmatrix}.
\]

The swap is a Hermitian unitary. Direct functional calculus and trace-one normalization give

\[
Z_c=\operatorname{Tr}(e^{-H_c})=2\cosh(c/2),
\qquad
\sqrt{\tau_c}=\frac1{\sqrt{Z_c}}
\begin{pmatrix}e^{-c/4}\sqrt\rho&0\\0&e^{c/4}\sqrt\sigma\end{pmatrix}.
\]

Thus the regularized swap overlap is exactly

\[
\operatorname{Tr}(\sqrt{\tau_c}U\sqrt{\tau_c}U^*)
=\frac{2\mathcal A(\rho,\sigma)}{Z_c}
=\frac{\mathcal A(\rho,\sigma)}{\cosh(c/2)}.
\tag{4}
\]

The actual commutator is

\[
[H_c,U]=\operatorname{diag}(-(L-cI),L-cI)U,
\quad
\|[H_c,U]\|_{\rm op}=\|L-cI\|_{\rm op}.
\tag{5}
\]

Apply (3) to these explicit matrices and multiply by the positive `cosh(c/2)`. This proves (1), hence (2), for arbitrary noncommuting faithful states. The proof does not use Golden–Thompson or an operator-monotonicity assertion for the exponential.

## 4. Sharpness with prescribed logarithmic endpoints

Fix any real `a>0>b`. Define two binary probability vectors by

\[
q_1=\frac{1-e^b}{e^a-e^b},\qquad
q_2=\frac{e^a-1}{e^a-e^b},\qquad
p_1=e^a q_1,\quad p_2=e^b q_2.
\]

All four probabilities are strictly positive, and each vector sums to one. The diagonal states `rho=diag(p_1,p_2)` and `sigma=diag(q_1,q_2)` satisfy `L=diag(a,b)`. Setting `u=e^(a/2)` and `v=e^(b/2)` gives

\[
\mathcal A=u q_1+v q_2
=\frac{1+uv}{u+v}
=\frac{\cosh((a+b)/4)}{\cosh((a-b)/4)}.
\tag{6}
\]

Therefore the full ratio in (2), including its center dependence, is optimal given only these logarithmic endpoints. For distinct normalized faithful states the endpoints necessarily satisfy `a>0>b`: the ratio bound and `A<=1` first force `b<=0<=a`, and equality at either zero endpoint forces `A=1`, hence `rho=sigma` by Hilbert–Schmidt Cauchy–Schwarz. If the states coincide, `a=b=0` and all displayed bounds equal one.

## 5. Gibbs perturbations and trace distance

Let H and K be arbitrary Hermitian matrices of the same finite dimension. For any real inverse temperature beta, use their actual normalized Gibbs states

\[
\rho_{H,\beta}=\frac{e^{-\beta H}}{Z_H},\qquad
\rho_{K,\beta}=\frac{e^{-\beta K}}{Z_K}.
\]

They are faithful, and their logarithmic difference is exactly

\[
L=-\beta(H-K)+(\log Z_K-\log Z_H)I.
\]

Consequently `osc(L)=|beta| osc(H-K)`. The scalar partition-function term drops out of the spectral width, yielding the dimension-independent bound

\[
\boxed{\mathcal A(\rho_{H,\beta},\rho_{K,\beta})
\ge\operatorname{sech}\!\left(\frac{|\beta|\operatorname{osc}(H-K)}4\right).}
\tag{7}
\]

Define the **root** fidelity and trace distance by

\[
F(\rho,\sigma)=\|\sqrt\rho\sqrt\sigma\|_1,
\qquad D(\rho,\sigma)=\tfrac12\|\rho-\sigma\|_1.
\]

The trace-norm inequality gives `F>=A`. The upper Fuchs–van de Graaf inequality [1] is `D<=sqrt(1-F^2)`, with these conventions. Therefore (7) implies

\[
\boxed{D(\rho_{H,\beta},\rho_{K,\beta})
\le\tanh\!\left(\frac{|\beta|\operatorname{osc}(H-K)}4\right).}
\tag{8}
\]

Both constants are sharp. For any `delta>=0`, take

\[
H=\operatorname{diag}(-\delta/4,\delta/4),\qquad K=-H.
\]

Then `osc(H-K)=delta`; the two binary Gibbs probabilities are swapped, with `x=beta delta/4`. Direct calculation gives `A=F=sech(x)` and `D=|tanh(x)|`, attaining both (7) and (8).

For a perturbation `K=H+E`, the bounds depend on `osc(E)`, hence are invariant under adding a scalar multiple of the identity to E. Since `osc(E)<=2||E||`, they imply `A>=sech(|beta| ||E||/2)` and `D<=tanh(|beta| ||E||/2)`. These are global state estimates. They do not replace the spectral width of a sum of local perturbations by a size-independent bound on each term; locality alone does not provide that inference. The structured chain perturbation theorem and its endpoint-cancellation obstruction in the companion note address a different, dynamical question.

## 6. Status, diagnostics, and literature boundary

The root research agent independently checked the weighted-block normalization, the centered commutator, the exact binary ratio, and the Gibbs specialization. That internal review is not external refereeing. `verify_centered_affinity.py` separately checks noncommuting finite matrices, literal weighted-block identities, Gibbs bounds, and binary equalities with a fixed seed; `centered_affinity_diagnostics.json` records its outcome. Numerical checks do not prove any universal statement above.

The earlier formal Gibbs-unitary theorem supports (3), and the faithful-state package separately formalizes the unweighted reduction and its second/fourth-moment interval. **The weighted reduction, the optimized endpoint expression, and (7)–(8) remain written results in this round.** Their status must not be conflated with the 10-declaration formal Clifford-tail theorem or the faithful-state audit.

Primary sources inspected for this extension:

1. C. A. Fuchs and J. van de Graaf, *Cryptographic Distinguishability Measures for Quantum-Mechanical States*, IEEE Transactions on Information Theory 45 (1999), 1216–1227, [arXiv:quant-ph/9712042](https://arxiv.org/pdf/quant-ph/9712042). Theorem 1, equation (46), gives the half-trace-distance/root-fidelity inequality used in (8).
2. D. Poulin and P. Wocjan, *Sampling from the thermal quantum Gibbs state and evaluating partition functions with a quantum computer*, Physical Review Letters 103, 220502 (2009), [arXiv:0905.2199](https://arxiv.org/pdf/0905.2199). Appendix C establishes a Gibbs root-fidelity perturbation bound from a Hamiltonian operator-norm error, using Golden–Thompson and partition estimates. It is relevant prior work for the problem, rather than a source for the sharp centered formulas above.

A bounded search of primary literature did not establish the priority of the exact `cosh(center)/cosh(width)` affinity formula or the sharp spectral-width Gibbs bounds. They may be related to existing quantum Kantorovich or perturbation inequalities. **No novelty claim is made.** The contribution recorded here is the explicit derivation and connection to the verified two-block thermal method, with exact sharpness and conventions.

**Attribution:** Willy Nilsson directed the research. ChatGPT performed the derivation, implementation, literature comparison, and internal checks.
