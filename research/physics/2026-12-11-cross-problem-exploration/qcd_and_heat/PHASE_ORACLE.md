# Additive-pressure estimation from phase samples: exact obstruction and its limits

11 December 2026. **Status:** complete written elementary theorem for the specified oracle model. Diagnostic code accompanies the proof. **Not a completion of PC-001038 or PC-000186.** The missing connection to actual fixed-mass QCD is decisive, not an optional qualification. No novelty is claimed for the statistical tools or exponential sign-sampling obstruction.

## 1. The target and the access model

PC-001038 asks for pressure and baryon density of physical three-colour lattice QCD in its cold benchmark, with additive error and controlled physical limits, or an obstruction in a specified computational model. Its exact physical family remains part of that question.

For a signed or complex-weight representation with positive real mean phase \(\mu\), write

\[
\mu=Z/Z_{\rm pq}=e^{-h\Delta},\qquad
h=V/T>0,\qquad
p=p_{\rm pq}+h^{-1}\log\mu=p_{\rm pq}-\Delta.
\]

We grant exact knowledge of \(p_{\rm pq}\), the vacuum subtraction, and \(h\). The oracle returns independent phase observations. An estimator may use arbitrary computation and randomness but at most \(n\) observations. It has no additional access to a known action, configuration labels, derivatives, alternate ensembles, exact regroupings, or an analytic formula for the hidden mean. This restrictive access model is the content of the theorem.

The usual sample-mean relative variance is standard prior work [TW05]. Additive accuracy for \(p\) is a different output requirement, so we prove its obstruction directly rather than substituting a relative-error claim.

## 2. Two-point lower bound for every estimator

Fix \(h,\varepsilon,\Delta>0\). Consider the two phase laws on \(\{-1,1\}\) with respective means

\[
u=e^{-h\Delta},\qquad v=e^{-h(\Delta+3\varepsilon)}.
\]

Their pressure values differ by \(3\varepsilon\). Define their classical square-root affinity

\[
A(u,v)=\frac{\sqrt{(1+u)(1+v)}+\sqrt{(1-u)(1-v)}}2\in(0,1).
\]

**Theorem.** If the estimator is accurate to \(\varepsilon\) with probability at least \(2/3\) for each law, then

\[
\boxed{n\ge\frac{\log(9/8)}{-2\log A(u,v)}.}
\]

This applies to randomized estimators and to adaptive stopping with a deterministic maximum budget \(n\).

**Proof.** Threshold the pressure estimate at the midpoint of the two pressures. The two accuracy intervals are disjoint and lie on the appropriate sides of that midpoint. The resulting test therefore makes an error of at most \(1/3\) under either hypothesis. For the transcript laws \(P,Q\), their total variation distance must satisfy \(\operatorname{TV}(P,Q)\ge1/3\). Randomization is a stochastic postprocessing, and a bounded stopping rule can be padded to \(n\) observations, so it suffices to compare the full independent samples.

For any probability masses \(p_x,q_x\), Cauchy–Schwarz gives

\[
\operatorname{TV}(p,q)=\tfrac12\sum_x
|\sqrt{p_x}-\sqrt{q_x}|(\sqrt{p_x}+\sqrt{q_x})
\le\sqrt{1-\left(\sum_x\sqrt{p_xq_x}\right)^2}.
\]

Independent-sample affinity is multiplicative, giving
\(\operatorname{TV}(P_u^{\otimes n},P_v^{\otimes n})\le\sqrt{1-A(u,v)^{2n}}\).
Thus \(A^{2n}\le8/9\); taking logarithms proves the theorem. No central-limit approximation or assumption that the estimator is a sample mean is used.

An elementary explicit consequence follows from Pinsker and the inequality \(D(P\Vert Q)\le\chi^2(P\Vert Q)\):

\[
D(P_u\Vert P_v)\le\frac{(u-v)^2}{1-v^2},\qquad
n\ge\frac{2(1-v^2)}{9(u-v)^2}.
\]

For \(u\le1/2\), therefore,

\[
n\ge\frac{e^{2h\Delta}}{6(1-e^{-3h\varepsilon})^2}.
\]

For fixed positive \(\Delta,\varepsilon\) and large \(h\), the necessary count is exponential in \(h\Delta\). The exact-affinity formula gives asymptotic coefficient \(4\log(9/8)\) in front of \((u-v)^{-2}\) when both means tend to zero.

The scale is attainable for this two-hypothesis experiment: threshold the empirical sign mean halfway between \(u\) and \(v\). Hoeffding's inequality bounds either error by \(\exp[-n(u-v)^2/8]\); \(n\ge8\log3/(u-v)^2\) suffices. This is only a comparison for the two-hypothesis oracle, not a QCD algorithm.

## 3. Why an exponentially small mean does not suffice

### A sample may encode the mean directly

For any \(0<\mu<1\), let

\[
X_\mu=\mu+iS\sqrt{1-\mu^2},\qquad
\Pr(S=1)=\Pr(S=-1)=1/2.
\]

Every observation has unit modulus, the law is conjugation-symmetric, and \(\mathbb E X_\mu=\mu\). Yet \(\operatorname{Re}X_\mu=\mu\) exactly. One ideal exact observation determines the mean and hence pressure, even if \(\mu=e^{-h\Delta}\). The large complex variance \(1-\mu^2\) is irrelevant to this estimator. With finite absolute precision, exponentially small means require a number of bits proportional to \(h\), rather than exponentially many independent observations. This example rules out deriving a universal sample lower bound from unit modulus, conjugation symmetry and small mean alone.

### Exponential cancellation may have an easy analytic cure

Consider \(L\) independent sites with local signed weights \(w(+)=4\), \(w(-)=-1\). Then

\[
Z=3^L,\qquad Z_{\rm pq}=5^L,\qquad
\langle\mathrm{sign}\rangle_{\rm pq}=(3/5)^L.
\]

The sign-only oracle has an exponentially small signal. Nonetheless the partition function and pressure are elementary once the local factorization is available. These are signed sums used as a logical counterexample; they are not claimed to be physical three-colour QCD. They refute the inference that small average phase alone implies hardness for an algorithm allowed to inspect and reorganize weights.

## 4. What would be required for a QCD obstruction

The hard Bernoulli laws above have **not** been realized as the permitted QCD input family. A valid QCD reduction would need to specify legal physical inputs and the full information available to an algorithm, prove an appropriate transcript indistinguishability or computational reduction for those inputs, and preserve the requested error, temperature, chemical-potential and limiting regimes. Varying arbitrary signed weights, hiding the known QCD parameters, or replacing configuration access by a phase-only oracle does not supply that reduction.

Generic sign-problem hardness [TW05] uses an explicitly constructed family of spin models and does not establish hardness of every restricted physical theory. The 2026 complex-Langevin calculation cited by the catalogue concerns hot QCD above crossover [MSU26]; it does not supply a polynomial-cost controlled algorithm for the cold benchmark. The current plaquette result [PC186] exactly solves its own finite strong-coupling grouping problem and also does not establish the needed QCD-family reduction.

**Conclusion for the catalogue:** retain PC-001038 as unresolved. The theorem supplies a clean model obstruction and identifies the additional assumption that a claimed full completion would have to prove.

## 5. Hubble/Chernoff cross-connection: a decisive domain check

The accepted PC-118 contribution [PC118] uses a Gaussian distance vector with covariance \(C\), fixed sound horizon and fixed material background. For two distinct model means \(m_0,m_1\) and a positive-definite common covariance, the log-likelihood ratio is affine in the data with nonzero slope. Since a nondegenerate Gaussian has full unbounded support, its essential range is all of \(\mathbb R\). A finite-logarithmic-width bound has width infinity here and gives only the trivial lower bound zero. Truncating the likelihood would require tracking discarded probability and changes the model.

The exact Gaussian affinity is instead

\[
A=\exp[-(m_0-m_1)^TC^{-1}(m_0-m_1)/8].
\]

It follows directly by completing the square in \(\int\sqrt{p_0p_1}\). More generally,
\(\int p_0^s p_1^{1-s}=\exp[-s(1-s)d^2/2]\), where \(d^2\) is the displayed squared Mahalanobis distance; its minimum is at \(s=1/2\). These formulas quantify distinguishability **within** the fixed Gaussian model. They neither remove the cosmological calibration assumptions in [PC118] nor identify which physical mechanism caused the observed discrepancy. Consequently this cross-connection does not complete the Hubble-tension target.

## Sources and diagnostic

- **[TW05]** Troyer and Wiese, [original paper](https://arxiv.org/pdf/cond-mat/0408370), Phys. Rev. Lett. 94, 170201 (2005), especially equation (7), the definition of polynomial complexity, and the explicit restricted-subclass caveat in the conclusion.
- de Forcrand, [Simulating QCD at finite density](https://arxiv.org/pdf/1005.0539), PoS LAT2009:010, for QCD phase reweighting and alternative approaches.
- **[MSU26]** Mandl, Sexty, Unterhuber, [Finite-density equation of state of hot QCD](https://arxiv.org/pdf/2604.19649), v2, Phys. Rev. D 114, L091501 (2026).
- **[PC186]** [Current contribution #212](https://github.com/OpenRSI-Foundation/physics-commons/issues/212), exact finite plaquette grouping and its stated limits.
- **[PC118]** [Current contribution #190](https://github.com/OpenRSI-Foundation/physics-commons/issues/190) and [pinned mathematical argument](https://github.com/DTitovAI/physics-commons-research/blob/5fec473130f7cf1d0b9f83a009701e8c80b34984/pc-118/README.md).

Run `python3 diagnose_phase_oracle.py`. It computes exact binomial total variation with rational arithmetic at sample counts below the affinity threshold and checks the signed-product identities exactly. Decimal evaluations of affinity and logarithms are diagnostics, not interval certificates; the proof above supplies the theorem.
