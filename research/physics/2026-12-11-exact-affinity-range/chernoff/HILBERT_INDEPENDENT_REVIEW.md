# Independent review of the proposed Hilbert–Chernoff inequality

**Later literature update (11 December 2026):** The final priority search identified an exact scalar predecessor in Furuta (2004), Theorem 1(ii)/Remark 1 and Theorem 3(ii). The earlier description of generalized Kantorovich work below as adjacent is superseded by [PRIOR_ART.md](PRIOR_ART.md) and [PRIORITY_SEARCH.md](PRIORITY_SEARCH.md). This historical mathematical review is otherwise retained.

**Review date:** 11 December 2026. **Reviewer:** the independent formal-distance agent. **Status:** written mathematical review passes; no mathematical blocker identified. This is not a Lean certificate, a peer-review decision, or a priority determination.

## 1. Assessment

The proposed argument proves the inequality stated as a conjecture by Reeb, Kastoryano, and Wolf in the remark following Proposition 20 of their 2011 paper, after the standard hypotheses and endpoint cases are stated explicitly. Its matrix comparison has the correct direction. The hyperbolic chord identity, minimization, second derivative, and final factor of four all check out.

The cleanest presentation needs only Lieb's joint concavity theorem, a binary preparation of the two states, weighted arithmetic–geometric mean, and a one-variable strict-convexity calculation. The maximal-divergence formalism is a valid alternative but unnecessary for the proof.

**Defensible claim:** a complete written proof of the inequality that appears as the 2011 conjecture, with explicit sharpness, based on the standard Lieb theorem. **Not established by this review:** that this is the first proof, that the conjecture remains open in the current literature, or that the full quantum proof is presently formalized in Lean.

## 2. Exact target and conventions

For density matrices on a finite-dimensional complex Hilbert space, write

\[
Q_s(\rho,\sigma)=\operatorname{Tr}(\rho^s\sigma^{1-s}),\qquad
Q(\rho,\sigma)=\min_{0\le s\le1}Q_s(\rho,\sigma).
\]

The conjecture in the remark after Proposition 20, printed page 24 of [RKW11], is equivalent to

\[
Q(\rho,\sigma)\ge\operatorname{sech}\!\left(\frac{h(\rho,\sigma)}4\right).
\tag{1}
\]

Here the Hilbert distance is the one for the positive-semidefinite cone. For faithful states, put

\[
T=\sigma^{-1/2}\rho\sigma^{-1/2},\quad
a=\lambda_{\min}(T),\quad b=\lambda_{\max}(T).
\]

Then \(a\sigma\le\rho\le b\sigma\), and Proposition 1 of [RKW11] gives \(h=\log(b/a)\). There is no missing factor of two. Inequality (1) is equivalent to the paper's displayed \(\sqrt{1-Q^2}\le\tanh(h/4)\), because \(0\le Q\le1\).

## 3. Quantum reduction: direction verified independently

### A binary construction sufficient for the whole argument

Assume first that \(\rho\ne\sigma\) are faithful. Trace normalization and the extremal definitions imply \(0<a<1<b\). Define

\[
q_a=\frac{b-1}{b-a},\qquad q_b=\frac{1-a}{b-a},\qquad
p_a=aq_a,\qquad p_b=bq_b,
\]

and

\[
\tau_a=\frac{b\sigma-\rho}{b-1},\qquad
\tau_b=\frac{\rho-a\sigma}{1-a}.
\]

Both \(\tau_a,\tau_b\) are positive-semidefinite matrices of trace one. They may be singular, which is allowed. Both \(p=(p_a,p_b)\) and \(q=(q_a,q_b)\) are positive probability vectors, and direct multiplication gives

\[
q_a\tau_a+q_b\tau_b=\sigma,\qquad
p_a\tau_a+p_b\tau_b=\rho.
\tag{2}
\]

Lieb's joint concavity says that \((A,B)\mapsto\operatorname{Tr}(A^sB^{1-s})\) is jointly concave for \(0<s<1\); it applies to positive semidefinite matrices, including the possibly singular prepared states [Lieb73, Corollary 1.1]. Homogeneity and (2) therefore imply

\[
\begin{aligned}
Q_s(\rho,\sigma)
&\ge q_a Q_s(a\tau_a,\tau_a)+q_b Q_s(b\tau_b,\tau_b)\\
&=q_a a^s+q_b b^s\\
&=\frac{(b-1)a^s+(1-a)b^s}{b-a}.
\end{aligned}
\tag{3}
\]

Equivalently, (2) defines a classical-to-quantum preparation channel. Its application increases the Petz overlap, rather than decreasing it. The fixed-exponent concavity and resulting channel monotonicity are also discussed in [ACM+07]. This avoids any possible confusion between overlap monotonicity and the opposite direction for Rényi divergence.

### The proposed spectral construction also works

For an eigenbasis \(u_i\) of \(T\), define

\[
q_i=\langle u_i,\sigma u_i\rangle,\quad p_i=q_it_i,\quad
\tau_i=\frac{\sigma^{1/2}|u_i\rangle\langle u_i|\sigma^{1/2}}{q_i}.
\]

All \(q_i>0\), and the same preparation identities hold. Hence

\[
Q_s(\rho,\sigma)\ge\sum_i q_i t_i^s.
\]

The concave chord inequality for \(t^s\), averaged using \(\sum q_i=\sum q_it_i=1\), yields (3). This reverse-preparation method is prior mathematics; see [Matsumoto13] and the explicit construction in [LBR25]. It should not be presented as a newly discovered quantum comparison.

## 4. Scalar argument: every algebraic step checks

Set

\[
x=\frac{\log b-\log a}{2}>0,\qquad
c=\frac{\log a+\log b}{2},
\]

so that \(a=e^{c-x}\), \(b=e^{c+x}\), and \(h=2x\). Expanding the numerator in (3) gives exactly

\[
C_s(c,x)=
\frac{e^{sc}\sinh((1-s)x)+e^{-(1-s)c}\sinh(sx)}{\sinh x}.
\tag{4}
\]

Trace normalization implies \(-x<c<x\), but no constrained minimization is needed. Let \(A=\sinh((1-s)x)>0\), \(B=\sinh(sx)>0\). Weighted AM–GM with weights \(1-s,s\) gives

\[
Ae^{sc}+Be^{-(1-s)c}
\ge
\left(\frac{A}{1-s}\right)^{1-s}
\left(\frac{B}{s}\right)^s.
\tag{5}
\]

The exponential factors cancel because \((1-s)sc-s(1-s)c=0\). Thus the proposed unconstrained minimum is correct. Its equality value is

\[
c_* = \log\frac{(1-s)B}{sA}.
\]

For the universal lower bound one does not need to show that \(c_*\) is feasible; (5) holds for every real \(c\).

Now define, for \(t>0\),

\[
g_x(t)=t\log\frac{\sinh(tx)}t.
\]

Writing \(u=tx\), direct differentiation gives

\[
g_x''(t)=
\frac{2u\sinh u\cosh u-\sinh^2u-u^2}{t\sinh^2u}.
\tag{6}
\]

The numerator \(N(u)\) has \(N(0)=0\) and

\[
N'(u)=4u\sinh^2u>0\qquad (u>0).
\]

Consequently \(g_x\) is strictly convex on \((0,\infty)\). Midpoint Jensen, used at the two arguments \(s\) and \(1-s\) with equal weights, gives

\[
g_x(s)+g_x(1-s)\ge2g_x(1/2)
=\log\bigl(2\sinh(x/2)\bigr).
\tag{7}
\]

Exponentiating (7) and substituting in (4)–(5) proves

\[
Q_s(\rho,\sigma)\ge
\frac{2\sinh(x/2)}{\sinh x}
=\frac1{\cosh(x/2)}
=\operatorname{sech}(h/4).
\tag{8}
\]

The midpoint Jensen weights in (7) should be written explicitly. The quantities \(s,1-s\) are the arguments of \(g_x\), not its Jensen weights.

## 5. Endpoints, support, and exact sharpness

For faithful states, \(Q_0=Q_1=1\), so the exponent endpoints satisfy (8) directly. If \(h=0\), normalization forces \(\rho=\sigma\), and \(Q_s=1\). This case must be separated before dividing by \(\sinh x\).

The finite-dimensional result extends to arbitrary density matrices. If their supports coincide, restrict to their common support and apply the faithful proof there. The traces and finite Hilbert distance are unchanged. If their supports differ, [RKW11, Proposition 1] gives \(h=+\infty\), and the conjecture is the trivial inequality \(\sqrt{1-Q^2}\le1\). This support discussion completes the scope of the original conjecture; it should not be replaced by an unsupported inverse on the full singular space.

For any prescribed finite \(h\ge0\), let \(z=h/4\) and take the faithful commuting qubit states

\[
\rho_z=\frac{\operatorname{diag}(e^z,e^{-z})}{2\cosh z},\qquad
\sigma_z=\frac{\operatorname{diag}(e^{-z},e^z)}{2\cosh z}.
\]

Their relative spectrum is \(\{e^{-2z},e^{2z}\}\), their Hilbert distance is \(4z\), and

\[
Q_s(\rho_z,\sigma_z)
=\frac{\cosh((2s-1)z)}{\cosh z}.
\]

Its minimum is \(\operatorname{sech}z\), attained at \(s=1/2\). Hence the bound is sharp as a function of Hilbert distance in dimension two.

For \(h>0\), equality in the universal bound forces \(s=1/2\) by strict convexity in (7), and then \(c=0\) by equality in (5). In the spectral proof, strict concavity of \(t^s\) also forces the relative spectrum to consist only of the two endpoints. A complete classification of all quantum equality cases additionally needs equality in the quantum comparison. This review does not assert that classification; the explicit commuting family already proves optimality.

## 6. Literature check and publication language

Primary sources were checked for the exact conjecture, the Hilbert-distance convention, joint concavity, overlap monotonicity, and the reverse-preparation construction. Searches combined the authors' names, “Chernoff”, “Hilbert/projective metric”, “conjecture”, “cosh/sech”, “Rényi”, and “bounded likelihood ratio”. The exact conjecture was found in the 2011 paper. The retrieved later sources did not identify a proof or counterexample of that exact statement.

That search result is limited evidence. It does not show that the conjecture has remained open for fifteen years, rule out an equivalent result under different terminology, or establish newness of this proof. In particular, classical divergence bounds with bounded likelihood ratios and generalized Kantorovich constants are adjacent prior literature, and the quantum reduction is standard.

Recommended wording: **“We give a proof of the inequality stated as a conjecture in the remark after Proposition 20 of Reeb–Kastoryano–Wolf (2011). Priority has not been established.”** Avoid “first proof”, “long-standing open conjecture solved”, or implying that existing Lean receipts certify this new argument.

## 7. Independent diagnostic checks

`check_derivation.py` checks the two derivative identities symbolically and performs 6,000 fixed-exponent comparisons on 600 independently generated faithful noncommuting state pairs in dimensions 2 through 7. It also checks the binary preparation identities and the hyperbolic chord formula. The deterministic seed is recorded in `diagnostic_results.json`. All diagnostics passed within floating-point tolerance.

These computations are corroboration only. The proof is the analytic argument above. No `sorry`, axiom audit, or Lean compilation result is claimed for this review.

## Primary references inspected

- **[RKW11]** David Reeb, Michael J. Kastoryano, Michael M. Wolf, *Hilbert's projective metric in quantum information theory*, J. Math. Phys. 52, 082201 (2011), DOI [10.1063/1.3615729](https://doi.org/10.1063/1.3615729), [arXiv:1102.5170v2](https://arxiv.org/abs/1102.5170). Relevant locations: Proposition 1, printed page 5; Proposition 20 and following conjecture, printed page 24.
- **[Lieb73]** Elliott H. Lieb, *Convex trace functions and the Wigner–Yanase–Dyson conjecture*, Advances in Mathematics 11 (1973), 267–288, DOI [10.1016/0001-8708(73)90011-X](https://doi.org/10.1016/0001-8708(73)90011-X). [Primary archival text](https://www.numdam.org/item/RCP25_1973__19__A4_0.pdf), Corollary 1.1.
- **[ACM+07]** Koenraad M. R. Audenaert et al., *Discriminating States: The Quantum Chernoff Bound*, Phys. Rev. Lett. 98, 160501 (2007), DOI [10.1103/PhysRevLett.98.160501](https://doi.org/10.1103/PhysRevLett.98.160501), [arXiv:quant-ph/0610027](https://arxiv.org/abs/quant-ph/0610027). The manuscript's joint-concavity and CPT-monotonicity discussion verifies the orientation used here.
- **[Matsumoto13]** Keiji Matsumoto, *A new quantum version of f-divergence*, [arXiv:1311.4722](https://arxiv.org/abs/1311.4722). Lemma 3.1 gives maximality through reverse tests. The manuscript was later published as a 2018 book chapter.
- **[LBR25]** Dimitri Lanier, Julien Béguinot, Olivier Rioul, *From Classical to Quantum: Explicit Classical Distributions Achieving Maximal Quantum f-Divergence*, [arXiv:2501.14340v1](https://arxiv.org/html/2501.14340v1). Theorem 1 and equations (7)–(8) give the relative-matrix eigenvalues and weights used in the spectral preparation. This source is relevant to prior provenance; the proof above relies directly on Lieb's theorem.
