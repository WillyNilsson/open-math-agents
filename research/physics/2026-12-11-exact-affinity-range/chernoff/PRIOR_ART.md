# Prior-art note: generalized Kantorovich constants and the Chernoff bounds

**11 December 2026.** This note records an exact scalar predecessor and the parameter mapping used in the accompanying Chernoff manuscript. It does not claim publication priority for the quantum consequences.

## Exact scalar predecessor

Takayuki Furuta, *Basic properties of the generalized Kantorovich constant K(h,p) and its applications*, **Acta Sci. Math. (Szeged) 70 (2004), 319–337**, supplies the needed scalar estimate. See the [journal-hosted primary PDF](https://acta.hu/download.phtml?id=2785): Definition 1, p.320; Theorem 1(ii) and Remark 1, p.322; Theorem 3(ii), p.327.

Write \(\kappa=b/a>1\), to distinguish the endpoint ratio from the logarithmic Hilbert distance \(h=\log\kappa\). Furuta's constant is

\[
K(\kappa,s)=\frac{\kappa^s-\kappa}{(s-1)(\kappa-1)}
\left[\frac{s-1}{s}\frac{\kappa^s-1}{\kappa^s-\kappa}\right]^s,
\qquad 0<s<1.
\]

The cited results give, for a bounded positive invertible operator \(aI\le T\le bI\) and a unit vector \(v\),

\[
\langle T^s v,v\rangle\ge K(b/a,s)\langle Tv,v\rangle^s,
\qquad
K(\kappa,s)\ge K(\kappa,1/2)
=\frac{2\kappa^{1/4}}{1+\sqrt\kappa}
=\operatorname{sech}\!\left(\frac{\log\kappa}{4}\right).
\tag{1}
\]

For a probability measure \(\mu\) supported on \([m,M]\), with \(\int e^u\,d\mu(u)=1\), apply (1) on \(L^2(\mu)\) to multiplication by \(e^u\) and the unit vector \(1\). This proves

\[
\int e^{su}\,d\mu(u)\ge K(e^{M-m},s)
\ge\operatorname{sech}\!\left(\frac{M-m}{4}\right).
\tag{2}
\]

The operator theorem permits arbitrary Hilbert spaces, so this specialization covers general measures, including measures with a continuous part. The orders \(s=0,1\) and the degenerate interval \(m=M\) are handled directly by normalization; the continuous extension has \(K(\kappa,0)=K(\kappa,1)=K(1,s)=1\).

The manuscript's optimized hyperbolic expression is exactly the same constant:

\[
K(e^{2x},s)=
\frac{[\sinh((1-s)x)/(1-s)]^{1-s}
      [\sinh(sx)/s]^s}{\sinh x}.
\tag{3}
\]

Consequently, the manuscript's AM–GM and convexity calculation is an alternative derivation of a known scalar inequality. It is not a new scalar estimate.

## Quantum consequences of established inputs

Let \(\rho,\sigma\) be faithful finite-dimensional density matrices and \(Q_s=\operatorname{Tr}(\rho^s\sigma^{1-s})\).

For \(T=\sigma^{-1/2}\rho\sigma^{-1/2}\), with extreme eigenvalues \(a,b\), the established comparison

\[
Q_s\ge\operatorname{Tr}(\sigma T^s)
\]

is stated in Hiai–Mosonyi, [*Different quantum f-divergences and the reversibility of quantum operations*](https://arxiv.org/abs/1604.03089), Proposition 4.1 and Example 4.5; it also follows from Lieb's joint concavity via a preparation map. Diagonalizing \(T\) and applying (1), with weights \(q_i=\langle u_i,\sigma u_i\rangle\), uses \(\sum q_i=\sum q_i t_i=1\) and yields

\[
Q_s\ge K(e^h,s)\ge\operatorname{sech}(h/4),
\qquad h=\log(b/a).
\tag{4}
\]

For the stronger logarithmic-width statement, let \(L=\log\rho-\log\sigma\), \(m=\lambda_{\min}(L)\), \(M=\lambda_{\max}(L)\), and \(D=M-m\). [Stahl's BMV theorem](https://arxiv.org/abs/1107.4875), Theorem 2 and support formula (1.15), supplies a probability measure on \([m,M]\) representing \(Z(s)=\operatorname{Tr}\exp(\log\sigma+sL)\), with \(Z(0)=Z(1)=1\). The [Golden–Thompson inequality](https://www.math.cmu.edu/~af1p/Teaching/ATIRS/Papers/LRA/Thompson.pdf) gives \(Q_s\ge Z(s)\). Equation (2) therefore gives

\[
Q_s\ge Z(s)\ge K(e^D,s)\ge\operatorname{sech}(D/4).
\tag{5}
\]

Equations (4) and (5) are explicit combinations of established results. This note does not assert that Furuta's paper itself states either quantum consequence. Taking the minimum over \(0\le s\le1\) gives the corresponding Chernoff-overlap bounds.

## Search scope and conclusion

A bounded search used 28 queries covering generalized Kantorovich constants, bounded likelihood-ratio Chernoff information, projective-distance Rényi bounds, and spectral-width terminology, followed by targeted primary-source reads. It found the exact scalar predecessor above. It did **not** locate an inspected primary source explicitly presenting either combined quantum statement (4) or (5). This does not establish that either formulation is new. One concrete unresolved lead was Seo's 2022 paper on quantum \(\natural_\alpha\)-Rényi divergence and its 2023 erratum, whose primary full texts were inaccessible in this search.

The defensible attribution is: **the scalar inequality is prior mathematics; the manuscript gives explicit quantum consequences by combining published results, along with complete written derivations and sharpness examples. No new scalar inequality, first resolution of an open conjecture, or full quantum Lean certification is claimed.** The accompanying [search record](PRIORITY_SEARCH.md) gives the inspected sources and retrieval limitations in more detail.
