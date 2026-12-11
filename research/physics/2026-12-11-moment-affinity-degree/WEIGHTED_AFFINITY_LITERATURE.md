# Weighted affinity and Gibbs oscillation: bounded literature check

Date: 11 December 2026.

Status: written mathematical comparison and primary-source search. This note does not assert a new Lean formalization or establish publication priority. The bounded search did not locate the exact noncommuting log-spectrum affinity inequality in a prior source. That is not evidence that the inequality is new.

## 1. Statement and an independent normalization check

For faithful finite-dimensional density matrices, write

\[
X=\log\rho,\quad Y=\log\sigma,\quad L=X-Y,\qquad
A(\rho,\sigma)=\operatorname{Tr}\sqrt\rho\sqrt\sigma.
\]

The proposed weighted estimate is

\[
A(\rho,\sigma)\ge
\cosh(c/2)\operatorname{sech}\bigl(\|L-cI\|/2\bigr)
\qquad(c\in\mathbb R).
\tag{1}
\]

It follows from the existing thermal unitary commutator-norm bound, with correct factors, by taking

\[
H_c=
\begin{pmatrix}
-X+(c/2)I&0\\0&-Y-(c/2)I
\end{pmatrix},
\qquad
U=\begin{pmatrix}0&I\\I&0\end{pmatrix}.
\]

At inverse temperature one, the partition function is \(2\cosh(c/2)\), the Gibbs density is
\(\operatorname{diag}(e^{-c/2}\rho,e^{c/2}\sigma)/(2\cosh(c/2))\),
its unitary regularized overlap is \(A/\cosh(c/2)\), and
\(\|[H_c,U]\|=\|L-cI\|\).
This is an independent algebraic check of the weighted construction, conditional on the already established thermal theorem.

Let \(m=\lambda_{\min}(L)\), \(M=\lambda_{\max}(L)\). Normalization implies \(m\le0\le M\). In (1), the maximizing shift is \(c=(M+m)/2\). Indeed, to its left the denominator is \(\cosh((M-c)/2)\), and to its right it is \(\cosh((c-m)/2)\); differentiating the logarithm of the ratio gives the required nonnegative and nonpositive derivatives. Thus

\[
A\ge
\frac{\cosh((M+m)/4)}{\cosh((M-m)/4)}
\ge \operatorname{sech}((M-m)/4).
\tag{2}
\]

## 2. Classical endpoint formula and exact sharpness

For classical distributions with likelihood ratio \(t=P/Q\in[a,b]\), where \(0<a<1<b\), the chord inequality for the concave square root and \(\mathbb E_Qt=1\) give

\[
\sum_i\sqrt{P_iQ_i}
\ge
\frac{\sqrt a(b-1)+\sqrt b(1-a)}{b-a}
=\frac{1+\sqrt{ab}}{\sqrt a+\sqrt b}.
\tag{3}
\]

Taking \(a=e^m,b=e^M\) makes (3) exactly the first expression in (2). Equality is realized by the faithful binary pair

\[
Q=\left(\frac{b-1}{b-a},\frac{1-a}{b-a}\right),\qquad
P=\left(\frac{a(b-1)}{b-a},\frac{b(1-a)}{b-a}\right).
\]

Its log-likelihood endpoints are exactly \(m,M\). This establishes sharpness for every prescribed \(m<0<M\), already among commuting qubits. The equal-state case is separate and trivial.

This classical argument is a standard endpoint/reverse-Cauchy–Schwarz construction, not a basis for a novelty claim. A primary historical comparison is Newman's *Kantorovich's Inequality* [1], whose proof also optimizes weighted endpoint bounds for positive functions. I did not verify that paper as a source of the precise normalized formula (3).

**Noncommuting distinction:** bounds on the spectrum of \(X-Y\) do not directly bound every Nussbaum–Szkoła gap \(x_i-y_j\) with nonzero overlap. Nor can one exponentiate the operator inequalities \(mI\le X-Y\le MI\) as though the exponential were operator monotone. Those shortcuts would not prove (2).

## 3. Closest verified quantum geometric prior

Reeb, Kastoryano, and Wolf [2], Proposition 18, prove

\[
F_{\mathrm{root}}(\rho,\sigma)\ge
\operatorname{sech}\bigl(h(\rho,\sigma)/4\bigr),
\]

where \(F_{\mathrm{root}}=\|\sqrt\rho\sqrt\sigma\|_1\) and \(h\) is Hilbert's projective metric defined by Löwner-order ratios. Their Proposition 20 bounds the Chernoff exponent by \(h/2\). Immediately after it, they conjecture the stronger all-orders bound
\(\min_{0\le s\le1}\operatorname{Tr}\rho^s\sigma^{1-s}\ge\operatorname{sech}(h/4)\).

These are close conceptual precedents, but their overlap and metric differ from those in (2). Operator monotonicity of the logarithm gives, as an elementary comparison,
\(\operatorname{osc}(\log\rho-\log\sigma)\le h(\rho,\sigma)\).
Since \(F_{\mathrm{root}}\ge A\), (2) implies the stated root-fidelity estimate, with the smaller log-spectrum parameter. At \(s=1/2\), it also gives the corresponding restricted case of their conjectured Chernoff inequality. It does **not** resolve their full minimization over \(s\). The later status of that conjecture was not settled by this bounded search.

## 4. Gibbs specialization and a separate standard route to trace distance

For \(\rho_H=e^{-\beta H}/Z_H\), \(\rho_K=e^{-\beta K}/Z_K\),

\[
L=-\beta(H-K)+(\log Z_K-\log Z_H)I,
\qquad
\operatorname{osc}(L)=|\beta|\operatorname{osc}(H-K).
\]

Equation (2) therefore gives

\[
A(\rho_H,\rho_K)\ge\operatorname{sech}(s),\qquad
T(\rho_H,\rho_K)\le\tanh(s),\qquad
s=\frac{|\beta|\,\operatorname{osc}(H-K)}4,
\tag{4}
\]

where \(T=\|\rho_H-\rho_K\|_1/2\). The trace-distance conclusion also follows directly from known sharp relative-entropy inequalities, independently of the affinity theorem:

\[
4T\,\operatorname{artanh}T
\le J:=D(\rho\|\sigma)+D(\sigma\|\rho)
=\operatorname{Tr}[(\rho-\sigma)L]
\le\operatorname{osc}(L)\,T.
\tag{5}
\]

For the first inequality, perform a Helstrom measurement, apply quantum data processing to each relative entropy, and use the exact classical Jeffreys-versus-total-variation minimum. Sason [3], Proposition 4, states that minimum with \(J_{\mathrm{Sason}}=(D(P\|Q)+D(Q\|P))/2\); doubling his expression yields (5). The last inequality uses \(\operatorname{Tr}(\rho-\sigma)=0\), centering \(L\) at its spectral midpoint, and trace/operator-norm duality. Divide by \(T>0\); \(T=0\) is immediate.

Consequently, the tanh conclusion should be presented as a sharp corollary compatible with established divergence theory, without claiming an independent discovery. Abbas et al. [4], Lemma 5.12, give the neighboring estimate
\(\|e^{H_1}/\operatorname{Tr}e^{H_1}-e^{H_2}/\operatorname{Tr}e^{H_2}\|_1\le\|H_1-H_2\|\)
using ordinary Pinsker and the same symmetrized-entropy identity. The sharp Jeffreys inequality and optimal scalar centering strengthen that proof route to (4).

Both universal constants in (4) are attained by
\(H=\operatorname{diag}(-h,h)\), \(K=-H\):
\(\operatorname{osc}(H-K)=4h\), \(A=\operatorname{sech}(\beta h)\), and \(T=\tanh(|\beta|h)\).

## 5. Fluctuation and log-moment context

For any positive classical pair, let \(z=\log(P/Q)\) and \(w=(P+Q)/2\). The identity

\[
\sum\sqrt{PQ}=\mathbb E_w[\operatorname{sech}(z/2)]
\]

is immediate pointwise algebra. Together with the Nussbaum–Szkoła representation, it is the source of the second/fourth log-moment formulas in our previous review. Its fluctuation-theorem interpretation must not be presented as an independently new identity.

Aw, Buscemi, and Scarani [5] formulate forward/retrodictive likelihood-ratio laws and statistical \(f\)-divergences, including a squared-Hellinger example (Section IV and Table I). That is verified primary evidence of the broader connection, not a source I located for the exact sech moment envelope. The first-two-log-moment quantum transfer and general standard-\(f\)-divergence representation remain better matched by Tomamichel–Hayashi [6] and Androulakis–John [7], already documented in the main round-8 review. No exact second/fourth-moment optimization theorem matching the present formulas was identified in this bounded additional check.

## 6. Safe wording

“The weighted block construction gives a sharp affinity bound in terms of the extreme eigenvalues of the log-density difference. Its commuting specialization is the elementary endpoint bound for the Bhattacharyya coefficient. Closely related hyperbolic bounds occur in Hilbert-projective quantum geometry, and the Gibbs trace-distance corollary also follows from established sharp Jeffreys-divergence inequalities. We do not claim priority for these consequences.”

## Primary sources checked

1. Morris Newman, *Kantorovich's Inequality*, Journal of Research of the National Bureau of Standards B, 64B, pp. 33–34. [Original NIST PDF](https://nvlpubs.nist.gov/nistpubs/jres/64B/jresv64Bn1p33_A1b.pdf). The source's scanned date/header metadata are inconsistent; no date-dependent claim is used here.
2. David Reeb, Michael J. Kastoryano, Michael M. Wolf, *Hilbert's projective metric in quantum information theory* (2011), Propositions 18 and 20 and the subsequent conjecture. [arXiv:1102.5170](https://arxiv.org/abs/1102.5170), [full PDF](https://arxiv.org/pdf/1102.5170).
3. Igal Sason, *Tight Bounds for Symmetric Divergence Measures and a Refined Bound for Lossless Source Coding* (2015), Section III-D, Definition 7, Proposition 4. [arXiv:1403.7164v7](https://arxiv.org/html/1403.7164v7).
4. Amira Abbas et al., *Nearly optimal algorithms to learn sparse quantum Hamiltonians in physically motivated distances*, arXiv:2509.09813v2 (25 September 2026), Section 5.2, Lemma 5.12. [Full PDF](https://arxiv.org/pdf/2509.09813).
5. Clive Cenxin Aw, Francesco Buscemi, Valerio Scarani, *Fluctuation Theorems with Retrodiction rather than Reverse Processes*, AVS Quantum Science **3**, 045601 (2021). [DOI](https://doi.org/10.1116/5.0060893), [arXiv PDF](https://arxiv.org/pdf/2106.08589).
6. Marco Tomamichel and Masahito Hayashi, *A Hierarchy of Information Quantities for Finite Block Length Analysis of Quantum Tasks*, Section V-A. [arXiv:1208.1478v3](https://arxiv.org/html/1208.1478v3).
7. George Androulakis and Tiju Cherian John, *Quantum f-divergences via Nussbaum–Szkoła Distributions and Applications to f-divergence Inequalities*, Theorem 3.8. [arXiv:2308.02929](https://arxiv.org/pdf/2308.02929).

Search scope: targeted combinations of affinity/fidelity, logarithmic spectrum, Gibbs perturbation, oscillation, Kantorovich/reverse Cauchy–Schwarz, Hilbert projective metric, Hellinger, fluctuation relations, and entropy-production moments. Nearby primary articles were opened at the relevant statements. This was a bounded comparison, not an exhaustive priority review.
