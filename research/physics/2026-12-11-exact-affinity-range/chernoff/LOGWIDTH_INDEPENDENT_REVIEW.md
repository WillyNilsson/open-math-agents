# Independent internal review: all-order Petz overlap and logarithmic width

**Date:** 11 December 2026. **Reviewer:** ChatGPT agent `local_interaction`, independently of the manuscript's main derivation. **Verdict: PASS on the mathematical statements and proof scope reviewed below.** This is an internal AI mathematical review, not external peer review or a Lean certificate of the full quantum theorem. No novelty or priority claim is established by this review.

## 1. Material reviewed and conclusion

I read the complete `chernoff/CHERNOFF_THEOREM.md` in the `2026-12-11-exact-affinity-range` package, with particular attention to Section 4. I independently checked its scalar chord, the hyperbolic substitution, the AM–GM weights, the second derivative and Jensen constants, the two quantum comparison directions, the support and normalization of the Stahl measure, and the sharp commuting example. I also checked the exact conjectured inequality in the primary Reeb–Kastoryano–Wolf paper, printed page 24, immediately after Proposition 20 [RKW11]. It contains the minimum over all orders, as the manuscript states.

For faithful finite density matrices, the written argument correctly proves

\[
\operatorname{Tr}(\rho^s\sigma^{1-s})\ge
\operatorname{sech}\!\left(\frac{\operatorname{osc}(\log\rho-\log\sigma)}4\right),
\qquad 0\le s\le1.
\]

Taking the minimum over this compact order interval is legitimate. The proof does not substitute a midpoint-affinity estimate for an all-orders statement. Its common-support compression and its separate treatment of unequal supports for the Hilbert-distance statement are appropriate. The logarithmic-width statement uses actual finite matrix logarithms of faithful states.

The direct Hilbert-distance argument in Section 3 is also correct. Its two preparation states are positive semidefinite with trace one; the displayed probabilities are positive and normalized; substitution reconstructs both states. Applying Lieb joint concavity to the indicated pairs gives the lower, rather than upper, bound on the overlap. If \(a\sigma\le\rho\le b\sigma\), operator monotonicity of the logarithm gives
\(\log a\,I\le\log\rho-\log\sigma\le\log b\,I\), so the logarithmic width is at most \(\log(b/a)\). No operator monotonicity of the exponential is used.

## 2. Stahl measure: assumptions, support, and normalization

Let \(Y=\log\sigma\), \(L=\log\rho-\log\sigma\), \(m=\lambda_{\min}(L)\), \(M=\lambda_{\max}(L)\), and \(B=MI-L\). Then \(Y\) is Hermitian and \(B\ge0\), with spectrum in \([0,M-m]\). Theorem 2 and equation (1.15) of Stahl [Stahl12] provide a finite positive measure \(\nu\) supported in that interval such that

\[
\operatorname{Tr}e^{Y-tB}=\int e^{-tv}\,d\nu(v),\qquad t\ge0.
\]

Multiplication by \(e^{tM}\) and the pushforward \(u=M-v\) therefore give

\[
Z(t):=\operatorname{Tr}e^{Y+tL}
=\int_{[m,M]}e^{tu}\,d\mu(u).
\]

The normalizations are literal: \(\mu([m,M])=Z(0)=\operatorname{Tr}\sigma=1\) and \(\int e^u d\mu=Z(1)=\operatorname{Tr}\rho=1\). A finite measure does not mean a measure with finite support. Its continuous part must be permitted; the manuscript's integral scalar lemma does so. Neither simple eigenvalues nor commutation is required by the final representing-measure theorem.

Only \(t\in[0,1]\) is required. If an all-real-parameter statement is desired, compact support makes the integral entire, and the finite matrix trace exponential is entire. The identity on the nonnegative real axis thus extends by analytic uniqueness. This extension is valid but unnecessary for the proof as written.

Golden–Thompson is applied to \(s\log\rho\) and \((1-s)\log\sigma\), giving the correct direction

\[
Z(s)\le\operatorname{Tr}\big(e^{s\log\rho}e^{(1-s)\log\sigma}\big)
=\operatorname{Tr}(\rho^s\sigma^{1-s}).
\]

Consequently, a lower bound for \(Z(s)\) transfers to the Petz overlap. The representing measure is a measure for \(Z\), not in general a measure for the Petz overlap with the same spectral support.

## 3. Independent scalar verification

Here is a second parametrization of the scalar argument. Suppose \(\mu\) is a probability measure supported on \([m,M]\), with \(\int e^u d\mu=1\). Necessarily \(m\le0\le M\). If either endpoint is zero, the support lies on one side of zero and normalization forces concentration at zero, so the integral is one. The zero-width case and the orders \(s=0,1\) are likewise immediate. It remains to take \(m=-2p<0<2q=M\), \(p,q>0\), and \(0<s<1\).

The concave chord for \(v^s\) on \([e^m,e^M]\), integrated using the two normalizations, gives

\[
\int e^{su}d\mu\ge
F_s:=\frac{(e^M-1)e^{ms}+(1-e^m)e^{Ms}}{e^M-e^m}.
\]

Write \(d=p+q\), \(t=s-\tfrac12\). Direct cancellation yields

\[
F_s=\frac{\sinh(q)e^{-2pt}+\sinh(p)e^{2qt}}{\sinh d}.
\]

Weighted AM–GM with weights \(q/d,p/d\) bounds the numerator below by

\[
d\left(\frac{\sinh q}{q}\right)^{q/d}
 \left(\frac{\sinh p}{p}\right)^{p/d}.
\]

For \(g(x)=x\log(\sinh x/x)\), differentiation gives

\[
x\sinh^2x\,g''(x)=N(x)
=2x\sinh x\cosh x-\sinh^2x-x^2,
\quad N(0)=0,\quad N'(x)=4x\sinh^2x>0.
\]

Thus \(g\) is convex on the positive axis. Midpoint Jensen gives
\(g(p)+g(q)\ge2g(d/2)\). The numerator is consequently at least \(2\sinh(d/2)\), proving

\[
F_s\ge\frac{2\sinh(d/2)}{\sinh d}
=\operatorname{sech}(d/2)
=\operatorname{sech}((M-m)/4).
\]

This verifies the same constant without a finite-support assumption. I separately checked the manuscript's alternative \((c,x)\) substitution: its equation (7) is exact; its AM–GM factors cancel \(c\); its function \(g_x(t)\) has the displayed second derivative; and its Jensen weights are \(1/2,1/2\), with \(s,1-s\) as the arguments.

## 4. Sharpness, Gibbs specialization, and two exact obstructions

For the displayed commuting qubits \(\rho_z\propto\operatorname{diag}(e^z,e^{-z})\), \(\sigma_z\propto\operatorname{diag}(e^{-z},e^z)\), the logarithmic width is exactly \(4z\), and the all-order overlap is \(\cosh((2s-1)z)/\cosh z\). Its minimum equals \(\operatorname{sech}z\). Thus the universal width-only constant is sharp already in dimension two. This does not classify every equality case.

For actual normalized Gibbs states of Hermitian \(H,K\),
\(\log\rho_H-\log\rho_K=-\beta(H-K)+(\log Z_K-\log Z_H)I\).
The scalar shift does not change spectral width, and multiplication by any real \(-\beta\) multiplies the width by \(|\beta|\). Both the factor \(1/4\) and the absolute value in the manuscript are correct. Taking minus the logarithm gives the stated quantum Chernoff exponent bound.

Two stronger interpretations are false; both are now explicitly excluded in the manuscript:

1. **The centered-affinity numerator cannot be kept for every order.** Take \(\rho=\operatorname{diag}(9/10,1/10)\), \(\sigma=I/2\). Then \(Q_s=\tfrac12[(9/5)^s+(1/5)^s]\), \(Q_{1/2}=2/\sqrt5\), and
   \(Q'_{1/2}=\log(729/625)/(2\sqrt5)>0\). The midpoint attains the centered spectral ratio bound, yet a slightly smaller order has smaller overlap.
2. **The Petz exponential-sum distribution need not have support in \([m,M]\).** Let \(\sigma=\operatorname{diag}(3/4,1/4)\), \(\rho=R_\theta\sigma R_\theta^*\), where \(R_\theta\) is the real planar rotation and \(0<\theta<\pi/2\). The logarithmic difference has eigenvalues \(\pm(\log3)\sin\theta\). The Petz overlap's positive exponential-sum distribution instead has atoms at \(\pm\log3\) with positive weights. These lie outside that interval. The Golden–Thompson intermediary is therefore substantive.

These are exact analytic counterexamples to overextensions, not numerical observations.

## 5. Primary literature comparison and provenance

The primary sources checked for this review are:

- **[RKW11]** Reeb, Kastoryano, Wolf, [arXiv:1102.5170v2](https://arxiv.org/pdf/1102.5170), printed p.24, remark after Proposition 20. The conjecture and its minimum-over-orders scope match the manuscript; Proposition 1 also confirms the unequal-support convention.
- **[Stahl12]** Stahl, [arXiv:1107.4875v3](https://arxiv.org/pdf/1107.4875), Theorem 2, equation (1.15). This is the support theorem used above, including the continuous-measure case.
- **[RB26]** Rey-Bellet, *Quantum Robustness via Sandwiched Rényi Divergences*, author manuscript dated 9 November 2026, [author-hosted PDF](https://github.com/Luc-UMass/Luc-UMass.github.io/blob/main/pdf/RenyiDRO.pdf). Lemma 4.7, equation (48), pp.25–26 explicitly gives the probability representation of \(\operatorname{Tr}e^{\log\sigma+tL}\) on the spectral interval of \(L\), for all real \(t\), citing Stahl and Heinävaara. Thus this structural reduction is prior mathematics. Section 6.2 also develops moment-based classical reductions. The relevant sections inspected do not state the displayed Chernoff width bound; that observation and targeted text searches do not establish priority.

The recent paper was retrieved from the author's repository rather than inferred from an aggregator. Inspected Git blob: `07d13804978b93b4879f28c2bdde86afa9db279f`; PDF SHA-256: `43c2393f7992a3b814c090db39d42355d16148b36c0bcdd16690c4a77c8a8012`. The primary PDF and extraction are internal research caches; this review and the small metadata JSON can be distributed without redistributing the full source paper.

## 6. Verification boundary

This review establishes no new formal certificate. The centered-affinity package's fresh receipt certifies 51 named declarations in four proof modules, including actual centered logarithms and actual Gibbs spectral-width affinity at \(s=1/2\). The full written all-order theorem additionally uses established Lieb, Stahl, and Golden–Thompson results. Neither that receipt nor the scalar hyperbolic package alone formalizes those quantum reductions. I did not rerun or certify the aggregate numerical case counts during this review; their scripts and receipts have a separate diagnostic role. The theorem's written reasoning above is independent of those counts.

**Final finding:** no concrete mathematical or scope defect found in the reviewed manuscript. Priority remains unresolved; the representation theorem is explicitly credited; the all-orders quantum proof remains written rather than fully machine certified.
