# Sharp quantum Chernoff bounds from logarithmic spectral width

**11 December 2026. Research direction: Willy Nilsson. Derivation, implementation and internal mathematical review: ChatGPT.**

This note gives a complete written proof of the inequality stated as a conjecture in the remark after Proposition 20 of Reeb, Kastoryano and Wolf (2011). A second proof through Stahl's theorem gives the stronger bound in terms of the spectral width of the difference of matrix logarithms. Both bounds are sharp on commuting two-dimensional states. The scalar estimate is already a consequence of Furuta's 2004 generalized Kantorovich results; the quantum steps use established trace inequalities. This note records their explicit quantum consequences, an alternative scalar derivation and its formalization. Priority for the quantum formulations has not been established, and the full quantum proof is not certified by the adjoining Lean affinity packages.

## 1. Statements and conventions

For finite positive-definite density matrices rho and sigma, define

\[
Q_s(\rho,\sigma)=\operatorname{Tr}(\rho^s\sigma^{1-s}),\qquad
Q(\rho,\sigma)=\min_{0\le s\le1}Q_s(\rho,\sigma).
\]

All logarithms are natural. Let

\[
L=\log\rho-\log\sigma,\qquad D=\lambda_{\max}(L)-\lambda_{\min}(L).
\]

Let a,b be the smallest and largest eigenvalues of sigma^(-1/2) rho sigma^(-1/2), and let h=log(b/a), the Hilbert projective distance for the positive-semidefinite cone [RKW11, Proposition 1].

**Theorem 1 (all orders, logarithmic spectral width).** For every s in [0,1],

\[
\boxed{Q_s(\rho,\sigma)\ge\operatorname{sech}(D/4).}
\tag{1}
\]

Therefore

\[
\boxed{Q(\rho,\sigma)\ge\operatorname{sech}(D/4)
\ge\operatorname{sech}(h/4).}
\tag{2}
\]

The second inequality follows from operator monotonicity of the logarithm: a sigma≤rho≤b sigma implies
log(a) I≤L≤log(b) I, hence D≤h. We do not infer an exponential operator-order inequality from this logarithmic inequality.

The Hilbert-distance part of (2) is equivalent to the original conjecture

\[
\sqrt{1-Q(\rho,\sigma)^2}\le\tanh(h/4)
\]

in the remark after Proposition 20 of [RKW11], printed page 24. A proof only for Q_(1/2) would not establish this minimum-over-s statement. The argument below proves the bound for every order before taking the minimum.

**Corollary 2 (Gibbs states).** For Hermitian H,K and every real beta,

\[
Q(\rho_{H,\beta},\rho_{K,\beta})\ge
\operatorname{sech}\left(\frac{|\beta|}{4}\operatorname{osc}(H-K)\right),
\quad
\rho_{H,\beta}=\frac{e^{-\beta H}}{\operatorname{Tr}e^{-\beta H}}.
\tag{3}
\]

Indeed L=−beta(H−K)+(log Z_K−log Z_H)I, so its spectral width is |beta| osc(H−K). The optimal asymptotic binary discrimination exponent, in the quantum Chernoff convention [ACM+07], consequently satisfies

\[
\xi(\rho_{H,\beta},\rho_{K,\beta})=-\log Q
\le\log\cosh\left(\frac{|\beta|}{4}\operatorname{osc}(H-K)\right).
\tag{4}
\]

This statement applies to normalized states of arbitrary finite size and contains no commutation assumption. It gives a constraint on distinguishability from the spectral width of the Hamiltonian perturbation.

## 2. A scalar lemma for bounded likelihood ratios

**Lemma 3.** Let mu be a probability measure supported on a finite interval [m,M], satisfying

\[
\int e^u\,d\mu(u)=1.
\]

Then for every s in [0,1],

\[
\int e^{su}\,d\mu(u)\ge\operatorname{sech}((M-m)/4).
\tag{5}
\]

No finite-support assumption is made. This is necessary for the later noncommuting application of Stahl's theorem.

**Proof.** The cases s=0 and s=1 give integral one. If m=M, normalization forces m=M=0 and again gives equality. Suppose m<M and 0<s<1. Set a=e^m, b=e^M, so a≤1≤b. Concavity of v↦v^s gives its endpoint chord below the function throughout [a,b]. Integrating that pointwise inequality and using both normalizations yields

\[
\int e^{su}\,d\mu(u)\ge
\frac{(b-1)a^s+(1-a)b^s}{b-a}.
\tag{6}
\]

Write x=(M−m)/2>0 and c=(M+m)/2. Substitution of a=e^(c−x), b=e^(c+x) gives exactly

\[
C_s(c,x)=
\frac{e^{sc}\sinh((1-s)x)+e^{-(1-s)c}\sinh(sx)}{\sinh x}.
\tag{7}
\]

Weighted arithmetic–geometric mean, with weights 1−s and s, shows that its numerator is at least

\[
\left(\frac{\sinh((1-s)x)}{1-s}\right)^{1-s}
\left(\frac{\sinh(sx)}s\right)^s.
\tag{8}
\]

The c-dependent exponential factors cancel. This inequality holds for all real c, so there is no optimization-domain assumption.

Define g_x(t)=t log(sinh(tx)/t), t>0. With u=tx, direct differentiation gives

\[
g_x''(t)=
\frac{N(u)}{t\sinh^2u},\qquad
N(u)=2u\sinh u\cosh u-\sinh^2u-u^2.
\]

Here N(0)=0 and N'(u)=4u sinh²u>0 for u>0. Thus g_x is strictly convex. Midpoint Jensen at the two arguments s and 1−s gives

\[
g_x(s)+g_x(1-s)\ge2g_x(1/2)
=\log(2\sinh(x/2)).
\tag{9}
\]

Exponentiating (9), inserting it into (8), and dividing by sinh x proves

\[
C_s(c,x)\ge\frac{2\sinh(x/2)}{\sinh x}
=\operatorname{sech}(x/2).
\]

Since x/2=(M−m)/4, this is (5). The midpoint Jensen weights in (9) are 1/2,1/2; s and 1−s are its arguments. This completes the proof.

### Existing generalized Kantorovich formulation

The scalar lemma is prior mathematics. Furuta [F04, Theorem 3(ii), p.327] proves, for a positive invertible operator V with spectrum in [a,b] and a unit vector v,

\[
\langle V^s v,v\rangle\ge K(b/a,s)\langle Vv,v\rangle^s,
\qquad 0<s<1.
\]

His Theorem 1(ii) and Remark 1, p.322, give

\[
K(\kappa,s)\ge K(\kappa,1/2)
=\frac{2\kappa^{1/4}}{1+\sqrt\kappa}
=\operatorname{sech}(\log\kappa/4).
\]

Apply this to multiplication by e^u on L²(mu), with unit vector 1. Its expectation is one and its spectral bounds are e^m,e^M, proving Lemma 3 directly. Thus the general-measure version, including its constant, follows from the 2004 paper. Mićić–Pečarić–Perić [MPP13, Appendix 1, Lemma 14(iv)] later record the same minimum.

For x>0 and kappa=e^(2x), substitution into Furuta's Definition 1 gives

\[
K(e^{2x},s)=
\frac{[\sinh((1-s)x)/(1-s)]^{1-s}[\sinh(sx)/s]^s}{\sinh x}.
\]

This is exactly the intermediate lower bound (8) divided by sinh x. The exponential factors cancel after writing each difference of exponentials as a hyperbolic sine. Consequently the scalar proof above independently rederives a known inequality. The new Lean files certify this derivation; they do not establish mathematical priority for its statement.

Combining this prior scalar theorem with the standard quantum comparison in Section 3 supplies a short proof of the Hilbert inequality. Combining it with Stahl and Golden–Thompson supplies the logarithmic-width consequence in Section 4. We have not established whether these exact quantum consequences were previously recorded elsewhere.

## 3. Direct quantum proof of the Hilbert-distance conjecture

This proof does not use Stahl's theorem. Assume first that rho≠sigma are faithful, so 0<a<1<b. The spectral definitions give a sigma≤rho≤b sigma. Define the two density matrices

\[
\tau_a=\frac{b\sigma-\rho}{b-1},\qquad
\tau_b=\frac{\rho-a\sigma}{1-a}.
\]

Their positivity follows from the operator inequalities and their traces equal one. They may be singular, which is permitted. Define positive probabilities

\[
q_a=\frac{b-1}{b-a},\quad q_b=\frac{1-a}{b-a},\qquad
p_a=a q_a,\quad p_b=b q_b.
\]

Direct substitution gives

\[
q_a\tau_a+q_b\tau_b=\sigma,\qquad
p_a\tau_a+p_b\tau_b=\rho,
\quad q_a+q_b=p_a+p_b=1.
\tag{10}
\]

Lieb's joint concavity theorem for (A,B)↦Tr(A^s B^(1−s)), 0<s<1 [Lieb73, Corollary 1.1], applies to these positive-semidefinite matrices. Applying it with weights q_a,q_b and pairs (a tau_a,tau_a), (b tau_b,tau_b) yields

\[
Q_s(\rho,\sigma)\ge q_a a^s+q_b b^s
=\frac{(b-1)a^s+(1-a)b^s}{b-a}.
\tag{11}
\]

Equation (10) can also be interpreted as a classical-to-quantum preparation channel. Its application increases the overlap, in the direction required in (11). The endpoint distribution of log(a),log(b) with weights q_a,q_b has total mass one and exponential mean one. Lemma 3 therefore proves Q_s≥sech(log(b/a)/4). The cases s=0,1 give one, and rho=sigma gives h=0 and equality.

This proves the complete Hilbert-distance conjectured inequality. Its quantum reduction is established mathematics: the general reverse-test method is developed by Matsumoto [M13]; Hiai–Mosonyi [HM17, Proposition 4.1 and Example 4.5] give the equivalent trace comparison, and Lanier–Béguinot–Rioul [LBR25] give explicit spectral reverse-test distributions. The binary construction above is sufficient for the present estimate.

If the states are singular with the same support, restrict to that support and use the faithful proof. If their supports differ, the Hilbert distance in [RKW11] is infinite and its conjectured formulation reduces to the trivial upper bound one. This completes the original finite-dimensional scope. The logarithmic-width statement (1) is asserted for faithful states, or after common-support compression; no full-space matrix logarithm of a singular state is used.

## 4. Stronger logarithmic-width proof using Stahl

Let Y=log(sigma), L=log(rho)−log(sigma), m=lambda_min(L), M=lambda_max(L), and B=M I−L≥0. Stahl's theorem [Stahl12, Theorem 2, equation (1.15)] gives a positive measure nu, supported on [0,M−m], with

\[
\operatorname{Tr}e^{Y-tB}=\int e^{-tv}\,d\nu(v),\qquad t\ge0.
\]

Multiplying by e^(tM) and pushing the measure forward by u=M−v gives

\[
Z(t):=\operatorname{Tr}e^{Y+tL}=\int_{[m,M]}e^{tu}\,d\mu(u),\qquad t\ge0.
\tag{12}
\]

At t=0 and t=1, normalized states give Z(0)=Tr sigma=1 and Z(1)=Tr rho=1. Hence mu satisfies the two normalizations in Lemma 3. The measure can have a continuous component; the integral version of that lemma applies directly. Only t in [0,1] is needed, so no analytic continuation is required.

The Golden–Thompson inequality [Golden65, Thompson65] gives

\[
Z(s)=\operatorname{Tr}e^{s\log\rho+(1-s)\log\sigma}
\le\operatorname{Tr}\rho^s\sigma^{1-s}=Q_s(\rho,\sigma).
\tag{13}
\]

Combining (5), (12) and (13) proves (1). Operator monotonicity of log then gives D≤h and the second inequality in (2). The Gibbs specialization follows from the elementary normalized logarithm identity, as in Section 1.

The representation (12) is prior mathematics. In addition to its direct derivation from Stahl, an explicit recent formulation appears in Rey-Bellet [RB26, Lemma 4.7, equation (48), pp.25–26]. That paper develops quantum distributional robustness via sandwiched Rényi divergences and credits Stahl and Heinävaara for the representing-measure theorem. We claim no new representing-measure construction.

## 5. Sharpness and quantitative effect

For z≥0, take commuting qubit states

\[
\rho_z=\frac{\operatorname{diag}(e^z,e^{-z})}{2\cosh z},\qquad
\sigma_z=\frac{\operatorname{diag}(e^{-z},e^z)}{2\cosh z}.
\]

They have D=h=4z, and a direct computation gives

\[
Q_s(\rho_z,\sigma_z)=\frac{\cosh((2s-1)z)}{\cosh z}.
\]

The minimum occurs at s=1/2 and equals sech(z). Thus neither the width-only nor the Hilbert-distance-only bound can be improved universally. The Gibbs bound is attained by choosing opposite two-level Hamiltonians. This proves sharpness without asserting a classification of every possible equality case.

For a small logarithmic width D, the Chernoff exponent bound is

\[
\xi\le\log\cosh(D/4)=D^2/32+O(D^4).
\]

At large D it is D/4−log 2+o(1). The exponent result is a statement about repeated-copy discrimination, whereas the previously formalized affinity theorem concerns the single fixed order s=1/2. Their distinction explains why the all-orders step matters.

### Two limits of the extension

The stronger centered-affinity numerator cannot be carried unchanged through the minimization over s. For rho=diag(9/10,1/10) and sigma=diag(1/2,1/2),

\[
Q_s=\tfrac12[(9/5)^s+(1/5)^s],\qquad
Q_{1/2}=2/\sqrt5,
\quad
Q'_{1/2}=\frac{\log(729/625)}{2\sqrt5}>0.
\]

Here Q_(1/2) attains the centered spectral ratio cosh((M+m)/4)/cosh((M−m)/4), yet some s<1/2 gives a smaller value. The all-orders theorem retains the width-only sech bound, as stated.

Likewise, the representing measure in (12) is a measure for Z(s), not for Q_s itself. For sigma=diag(3/4,1/4) and rho obtained by rotating sigma through an angle theta in (0,pi/2), L has eigenvalues ±(log 3) sin(theta), while the Petz exponential-sum distribution has positive atoms at ±log 3. Thus that distribution need not be supported in the spectrum interval of L. The Golden–Thompson intermediary in (13) is an essential step.

## 6. Verification and literature status

Two separate agents reviewed the Hilbert-distance and Stahl/logarithmic-width routes. They checked the original conjecture, constants, quantum comparison direction, chord identity, AM–GM weights, convexity, support and normalization, and explicit sharpness. Their reviews accompany this note. These are internal AI reviews, not independent human peer review.

The root diagnostic script checks 420 faithful noncommuting pairs in dimensions 2 through 8 at 25 fixed orders per pair, with a separate numerical minimization over the Chernoff parameter. It checks both bounds, the Golden–Thompson direction, and the maximal-overlap comparison. Seventy additional scalar cases use 80-digit arithmetic; explicit equality families are checked separately. Another independently written diagnostic checks 6,000 order/state comparisons and binary preparation identities. These are reproducible diagnostic checks and are not the mathematical proof.

The adjoining Lean packages certify the exact moment range, actual four-dimensional realization, centered affinity and Gibbs spectral-width affinity. A separate [two-module scalar package](../chernoff_scalar/README.md) now certifies (7)≥sech(x/2) for every x>0, 0≤s≤1 and real c, including exact equality at s=1/2,c=0; all 20 named declarations pass a fresh exhaustive standard-axiom audit. Its scope is the hyperbolic endpoint expression, not the preceding likelihood-ratio substitution or the full measure reduction. These certificates do not certify Lieb's theorem, Stahl's theorem, Golden–Thompson, or this complete all-orders quantum argument.

The exact conjecture was located in [RKW11]. The subsequent adjacent-terminology search located an exact prior scalar result in [F04], with the explicit correspondence above. The full quantum inequalities follow by combining that prior result with established quantum theorems. Targeted searches did not locate a separately stated earlier proof of precisely the quantum formulations, but that does not establish continued openness or priority. The contribution recorded here is the explicit derivation, sharpened quantum formulation, supporting formalization and checkable proof record. No new scalar inequality or first resolution of an open conjecture is claimed.

## Primary references

1. **[RKW11]** D. Reeb, M. J. Kastoryano, M. M. Wolf, *Hilbert's projective metric in quantum information theory*, J. Math. Phys. 52, 082201 (2011). [arXiv:1102.5170](https://arxiv.org/abs/1102.5170), [DOI](https://doi.org/10.1063/1.3615729). Exact target: remark after Proposition 20, printed p.24.
2. **[Lieb73]** E. H. Lieb, *Convex trace functions and the Wigner–Yanase–Dyson conjecture*, Advances in Mathematics 11 (1973), 267–288. [Primary archival text](https://www.numdam.org/item/RCP25_1973__19__A4_0.pdf), Corollary 1.1; [DOI](https://doi.org/10.1016/0001-8708(73)90011-X).
3. **[Stahl12]** H. R. Stahl, *Proof of the BMV conjecture*, [arXiv:1107.4875v3](https://arxiv.org/abs/1107.4875), 2012 manuscript. Theorem 2 and support equation (1.15); published in Acta Mathematica 211 (2013), 255–290.
4. **[Golden65]** S. Golden, *Lower Bounds for the Helmholtz Function*, Phys. Rev. 137, B1127 (1965). [DOI](https://doi.org/10.1103/PhysRev.137.B1127).
5. **[Thompson65]** C. J. Thompson, *Inequality with Applications in Statistical Mechanics*, J. Math. Phys. 6, 1812–1813 (1965). [Primary paper copy](https://www.math.cmu.edu/~af1p/Teaching/ATIRS/Papers/LRA/Thompson.pdf).
6. **[HM17]** F. Hiai, M. Mosonyi, *Different quantum f-divergences and the reversibility of quantum operations*, [arXiv:1604.03089v4](https://arxiv.org/abs/1604.03089), Proposition 4.1 and Example 4.5.
7. **[M13]** K. Matsumoto, *A new quantum version of f-divergence*, [arXiv:1311.4722](https://arxiv.org/abs/1311.4722), maximal-divergence/reverse-test construction.
8. **[LBR25]** D. Lanier, J. Béguinot, O. Rioul, *From Classical to Quantum: Explicit Classical Distributions Achieving Maximal Quantum f-Divergence*, [arXiv:2501.14340](https://arxiv.org/abs/2501.14340), Theorem 1.
9. **[RB26]** L. Rey-Bellet, *Quantum Robustness via Sandwiched Rényi Divergences*, author manuscript dated 9 November 2026, Lemma 4.7, equation (48), pp.25–26. [Author-hosted PDF](https://github.com/Luc-UMass/Luc-UMass.github.io/blob/main/pdf/RenyiDRO.pdf). Inspected blob `07d13804978b93b4879f28c2bdde86afa9db279f`; PDF SHA-256 `43c2393f7992a3b814c090db39d42355d16148b36c0bcdd16690c4a77c8a8012`. The downloaded primary text, not an aggregator summary, was used for the comparison.
10. **[ACM+07]** K. M. R. Audenaert et al., *Discriminating States: The Quantum Chernoff Bound*, Phys. Rev. Lett. 98, 160501 (2007). [DOI](https://doi.org/10.1103/PhysRevLett.98.160501).
11. **[F04]** T. Furuta, *Basic properties of the generalized Kantorovich constant K(h,p) and its applications*, Acta Sci. Math. (Szeged) 70 (2004), 319–337. [Primary journal PDF](https://acta.hu/download.phtml?id=2785). Definition 1, p.320; Theorem 1(ii) and Remark 1, p.322; Theorem 3(ii), p.327.
12. **[MPP13]** J. Mićić, J. Pečarić, J. Perić, *Refined converses of Jensen's inequality for operators*, J. Inequal. Appl. 2013, 353. [Primary article](https://link.springer.com/article/10.1186/1029-242X-2013-353), Appendix 1, Lemma 14(iv).
