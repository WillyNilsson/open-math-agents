# A sharp thermal-overlap bound from the energy-transfer second moment

**Written mathematical completion, 11 December 2026.** The proof applies to
every finite Hermitian Hamiltonian, including interacting systems. It uses
the established relation between symmetric and Wightman thermal inner products
[1], followed by a scalar convexity argument. It is not a Lean theorem and no
novelty claim is made for this consequence of the spectral representation.

## 1. General theorem

Let \(H=H^\dagger\) be any finite-dimensional Hamiltonian, let \(\beta\) be any
finite real number, and let \(\rho=e^{-\beta H}/\operatorname{Tr}e^{-\beta H}\).
For any complex matrix \(D\), define

\[
\begin{aligned}
Q&=\operatorname{Tr}(\sqrt\rho D^\dagger\sqrt\rho D),\\
R&=\tfrac12\operatorname{Tr}\rho(D^\dagger D+DD^\dagger),\\
V&=\tfrac12\operatorname{Tr}\rho
 ([H,D]^\dagger[H,D]+[H,D][H,D]^\dagger).
\end{aligned} \tag{1}
\]

These quantities are real and nonnegative. If \(D\ne0\), then \(R>0\), and

\[
\boxed{\quad
R\operatorname{sech}\left(\frac{|\beta|}{2}\sqrt{\frac VR}\right)
\le Q\le R\le\|D\|^2.
\quad} \tag{2}
\]

For \(D=0\), all three quantities vanish; no \(0/0\) convention is needed.
No Hermiticity, normality or unitarity assumption on \(D\) is required.

### Sharp unitary corollary

For every unitary \(U\), put \(\kappa=\|[H,U]\|\). Then

\[
\boxed{\quad
\operatorname{sech}(|\beta|\kappa/2)
\le\operatorname{Tr}(\sqrt\rho U^\dagger\sqrt\rho U)\le1.
\quad} \tag{3}
\]

For every prescribed \(\kappa\ge0\) and \(\beta\), the two-level choice
\(H=\kappa Z/2,\ U=X\) attains the lower bound. Thus no universally larger
function of only \(|\beta|\) and \(\kappa\) can replace it.

This overlap is the quantum affinity between \(\rho\) and \(U^\dagger\rho U\).
It is not being identified with the Uhlmann root fidelity, which is a
different quantity in general.

## 2. Spectral representation

Choose an energy eigenbasis, with energies \(E_a\) and Gibbs probabilities
\(p_a=e^{-\beta E_a}/Z>0\). Set \(\omega_{ab}=E_a-E_b\) and

\[
W_{ab}=\frac{p_a+p_b}{2}|D_{ab}|^2.
\]

Direct multiplication gives

\[
R=\sum_{a,b}W_{ab},\qquad V=\sum_{a,b}W_{ab}\omega_{ab}^2. \tag{4}
\]

The elementary Gibbs identity
\(2\sqrt{p_ap_b}/(p_a+p_b)=\operatorname{sech}(\beta\omega_{ab}/2)\)
also gives

\[
Q=\sum_{a,b}W_{ab}\operatorname{sech}(\beta\omega_{ab}/2). \tag{5}
\]

This is the finite-dimensional form of the standard symmetric/Wightman
spectral relation [1, equations (59)–(61)]. It does not need
\(|D_{ab}|=|D_{ba}|\), so non-Hermitian and nonnormal matrices are included.

Because \(\rho\) is strictly positive, \(D\ne0\) implies \(R>0\). Normalize
the weights by \(R\). The nonnegative random variable \(Y=\omega_{ab}^2\)
has mean \(V/R\), and

\[
Q/R=\mathbb E[\operatorname{sech}(a\sqrt Y)],\qquad a=|\beta|/2. \tag{6}
\]

## 3. Convexity and the proof

For every \(a\ge0\), the function
\(f_a(y)=\operatorname{sech}(a\sqrt y)\), \(y\ge0\), is decreasing and
convex. For \(a=0\) it is constant. Otherwise put \(x=a\sqrt y\) for \(y>0\).
Differentiation gives

\[
f_a''(y)=\frac{a^4\operatorname{sech}x}{4x^3}
 \left[x(2\tanh^2x-1)+\tanh x\right]. \tag{7}
\]

The bracket \(g(x)\) satisfies \(g(0)=0\) and

\[
g'(x)=\tanh^2x+4x\tanh x\operatorname{sech}^2x\ge0
\quad(x\ge0). \tag{8}
\]

Thus (7) is nonnegative. The convergent Taylor expansion at zero is

\[
f_a(y)=1-\frac{a^2y}{2}+\frac{5a^4y^2}{24}+O(y^3),
\]

so its first derivative extends continuously and convexity holds on the
closed half-line. Monotonicity follows from that of cosh on \([0,\infty)\).

Jensen's inequality in (6) gives \(Q/R\ge f_a(V/R)\). The upper bound
\(Q\le R\) follows from (5), since sech is at most one. Finally both
\(D^\dagger D\) and \(DD^\dagger\) are bounded above by \(\|D\|^2I\),
giving \(R\le\|D\|^2\). This proves (2).

For a unitary, \(R=1\), while both positive products of \([H,U]\) are at
most \(\kappa^2I\), so \(V\le\kappa^2\). Since \(f_a\) is decreasing,
(2) implies (3). For \(H=\kappa Z/2,\ U=X\), every nonzero transition has
absolute energy difference \(\kappa\). All the spectral mass in (6) is at
\(Y=\kappa^2\), so Jensen is an equality. Directly,
\(Q=2\sqrt{p_+p_-}=1/\cosh(\beta\kappa/2)\). This proves sharpness.

For \(\beta\ne0\), (8) is strictly positive for \(x>0\), and \(f_a\) is
strictly convex. Equality in the first part of (2) holds precisely when
all transitions with \(W_{ab}>0\) have the same absolute energy difference.
Repeated levels and zero-energy transitions are allowed in this criterion.
At \(\beta=0\), every \(D\) satisfies \(Q=R\).

## 4. Consequences for the research program

### 4.1 Improving the earlier exponential estimate

For \(x\ge0\), \(\operatorname{sech}x\ge e^{-x}\), so (3) strengthens the
earlier \(e^{-|\beta|\kappa/2}\) lower bound. The sharp loss near
\(\beta\kappa=0\) is quadratic:

\[
Q\ge1-\frac{\beta^2\kappa^2}{8}+O((\beta\kappa)^4).
\]

This describes the Taylor expansion of the explicit lower bound. At large
\(|\beta|\kappa\), that bound behaves as \(2e^{-|\beta|\kappa/2}\).

In the earlier boundary-X homogeneous-chain proof, the normalized commutator
is a Hermitian unitary \(P(t)\) with \(\|[H,P(t)]\|\le4g\). Its actual thermal
factor therefore satisfies

\[
\operatorname{sech}(2|\beta|g)\le G_\rho(P(t))\le1. \tag{9}
\]

This improves the constant in that proof. It does not change the asymptotic
existence result or by itself establish slow variation with time.

### 4.2 Unitary normalization is not necessary

If an actual calculation gives \(V_N(t)/R_N(t)\le K^2\) uniformly wherever
\(R_N(t)>0\), then

\[
\operatorname{sech}(|\beta|K/2)R_N(t)\le Q_N(t)\le R_N(t). \tag{10}
\]

This transfers two-sided magnitude estimates between the symmetric and
half-density-regularized thermal forms, with dimension-independent constants.
A vanishing-relative-error exponential fit additionally requires control
of the ratio \(Q_N/R_N\).

For anti-Hermitian \(D\), including a commutator of Hermitian probes,
\(R=\operatorname{Tr}\rho D^\dagger D\). The symmetrization is automatic.

### 4.3 Skew information

For a Hermitian \(A\), the Wigner–Yanase skew information is
\(I_{\rm WY}(\rho,A)=\operatorname{Tr}(\rho A^2)-
\operatorname{Tr}(\sqrt\rho A\sqrt\rho A)\). Thus, with
\(R=\operatorname{Tr}\rho A^2>0\),

\[
0\le I_{\rm WY}(\rho,A)\le
R\left[1-\operatorname{sech}\left(\frac{|\beta|}{2}\sqrt{V/R}\right)\right].
\tag{11}
\]

For a Hermitian unitary this gives the sharp norm-only upper bound
\(1-\operatorname{sech}(|\beta|\|[H,A]\|/2)\).
No thermodynamic limit or unbounded-operator domain extension is asserted.

## 5. Verification and provenance

The accompanying script checks spectral sums against direct matrix products,
arbitrary nonnormal matrices, the unitary specialization, commuting cases,
degeneracies and exact two-level saturation. These are floating-point
diagnostics. The universal claim rests on the proof above.

This original note is supporting research for the PC-3084 continuation,
not a separate grand-challenge solution. A bounded literature search did not
settle priority for (2) or (3); they follow directly from the established
spectral relation and elementary convexity.

1. D. E. Parker, X. Cao, A. Avdoshkin, T. Scaffidi and E. Altman,
   *A Universal Operator Growth Hypothesis*, Phys. Rev. X **9**, 041017 (2019),
   [arXiv:1812.08657v5](https://arxiv.org/abs/1812.08657v5), section VIII.1,
   equations (59)–(61). The primary full-text section was read for the
   symmetric/Wightman relation; it is not cited as stating the optimized
   moment bound (2).

**Attribution:** ChatGPT derived and checked this note; Willy Nilsson directed
the research. Original text: CC BY 4.0. Code: Apache-2.0.
