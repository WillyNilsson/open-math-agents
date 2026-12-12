# Scope of the actual finite East-model fast-swap limit

Research and formalization: ChatGPT. Project direction: Willy Nilsson.

## Main result and parameters

The implemented result concerns the stationary integrated autocorrelation of the **total occupation count in the actual finite East-plus-exchange model**. Write `n=N+1` for the number of physical sites, fix `N : ℕ`, and fix density `c` with `0<c<1`. For the exchange rate `epsilon`, the final declarations state

\[
\lim_{\epsilon\to\infty}\tau_{n,c}(\epsilon)
=\frac{1-(1-c)^n}{c}
\]

and

\[
\exists C=C(n,c)\in[0,\infty)\quad
\forall\epsilon>0,\qquad
0\le\tau_{n,c}(\epsilon)-\frac{1-(1-c)^n}{c}
\le\frac{C}{\epsilon}.
\]

The quantifier order matters: size and density are fixed before the constant is obtained. The same constant then works for every positive exchange rate. A separate, previously proved comparison theorem establishes that the actual IAT is nonincreasing in this rate. Together, the results give nonincreasing convergence from above to the displayed limit.

The exact theorem statements and proof chain are described below. The verification section records the completed local checks and the independently downloaded final integrated CI evidence.

## Actual model and observable

A configuration is `eta : Fin n → Bool`. Its count is

\[
K(\eta)=\sum_{i=0}^{n-1}\eta_i,
\qquad f(\eta)=K(\eta)-nc.
\]

The equilibrium law is the actual Bernoulli product law of density `c`. If `D_i` denotes the heat-bath update at site `i`, with replacement probabilities `c` and `1-c`, the generator is

\[
L_\epsilon=D_0+
\sum_{i=0}^{n-2}\eta_i D_{i+1}
+\epsilon\sum_{i=0}^{n-2}(T_{i,i+1}-I).
\]

Here `D_0` is the unfacilitated left reservoir update, the other heat-bath updates require an occupied left neighbor, and `T_{i,i+1}` exchanges the two adjacent occupations. Each exchange edge has rate exactly `epsilon`. These are the definitions `configurationReservoirGenerator` and `configurationEastGenerator` in `Configuration.lean` and `FullEast.lean`.

The full configuration flow is the previously constructed spectral flow of the square-root conjugate of the actual negative generator. The formalized scalar is

\[
\tau_{n,c}(\epsilon)
=\frac{1}{nc(1-c)}
\int_0^\infty
\mathbb E_c[f(\eta)\,(e^{tL_\epsilon}f)(\eta)]\,dt.
\]

This is the existing definition `configurationEastIAT` in `FullEastFlow.lean`. The new final statements use that definition directly. The generic residual theorem proves integrability from its structural hypotheses, so its time integral is supported by an actual Poisson and integrability argument.

## Exact final declarations

All declarations are in namespace `FiniteSwap`. The three principal new statements are in `FiniteSwap/FullEastFastLimit.lean`.

### Normalized count IAT

```lean
theorem configuration_east_iat_fast_swap_limit (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1) :
    Tendsto (fun epsilon : ℝ => configurationEastIAT N c epsilon hc hc1)
      atTop (𝓝 ((1-(1-c)^(N+1))/c))
```

### Error at every positive rate

```lean
theorem configuration_east_iat_fast_swap_error_bound (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ epsilon : ℝ, 0 < epsilon →
      0 ≤ configurationEastIAT N c epsilon hc hc1 - (1-(1-c)^(N+1))/c ∧
      configurationEastIAT N c epsilon hc hc1 - (1-(1-c)^(N+1))/c ≤ C/epsilon
```

### Unnormalized integral

```lean
theorem configuration_east_integral_fast_swap_limit (N : ℕ) (c : ℝ)
    (hc : 0 < c) (hc1 : c < 1) :
    Tendsto (fun epsilon : ℝ =>
      ∫ t : ℝ in Set.Ioi 0, configurationExpectation (N + 1) c
        (fun eta => centeredConfigurationCount (N + 1) c eta *
          configurationEastFlow N c epsilon hc hc1 t
            (centeredConfigurationCount (N + 1) c) eta))
      atTop (𝓝 (((N + 1 : ℕ) : ℝ) * (1-c) * (1-(1-c)^(N+1))))
```

The final parameter premises are only the natural finite size and strict physical density restrictions. Count-fiber connectivity, residual orthogonality, corrector existence, and Poisson solvability are established inside the theorem chain.

## Actual-model proof chain

### 1. Exchange invariance is exactly count dependence

`ConfigurationCountFibers.lean` proves that equal-count Boolean configurations are related by a coordinate permutation. The proof matches the true and false Boolean fibers using their proved equal cardinalities. Adjacent transpositions generate all coordinate permutations, so an observable invariant under every actual adjacent exchange is constant on each actual count fiber.

`ConfigurationExchangeKernel.lean` defines the unit exchange symmetric operator as the difference between the actual full symmetric operators at rates one and zero. Its exact quadratic form is one half the sum of product expectations of squared adjacent-swap differences. Strict positivity of every product weight for `0<c<1` turns zero exchange energy into pointwise swap invariance.

The declarations `configuration_exchange_kernel_count_lift` and `configuration_exchange_count_lift_zero` establish both directions of the exchange-kernel characterization.

### 2. The harmonic residual is orthogonal to every count function

Set

\[
h(\eta)=nH_{K(\eta)},\qquad
H_k=\sum_{j=1}^{k}\frac1j,\quad H_0=0.
\]

The preceding count-projection module proves the actual count pushforward law and the exact full-generator energy of every count-only trial. `CountHarmonicOrthogonality.lean` polarizes that energy identity to obtain

\[
\mathbb E_c[(a\circ K)(-L_\epsilon)(b\circ K)]
=c(1-c)\,
\mathbb E_{J\sim\mathrm{Bin}(n-1,c)}
[(J+1)\Delta a(J)\Delta b(J)].
\]

For `b(k)=nH_k`, the proved forward difference is `n/(k+1)`. It cancels the factor `J+1`; the binomial Stein identity then identifies the result with `E_c[(a∘K)f]` for every count function `a`.

The usable final statement is `configuration_harmonic_residual_weighted_orthogonal_count`. Thus orthogonality of `f-(-L_0)h` to count functions is derived from the actual model and product law, rather than imposed as a premise.

### 3. Orthogonality supplies an actual exchange corrector

Use the positive-weight conjugation to a finite-dimensional real inner-product space. Let `A` be the conjugated negative rate-zero generator, let `B` be the unit exchange operator, and let `H(epsilon)` be the actual full conjugated negative generator. In these coordinates,

\[
H(\epsilon)=A+\epsilon B.
\]

Symmetry identifies the range of `B` with the orthogonal complement of its kernel. The proved count-kernel characterization and harmonic orthogonality therefore give an actual vector `w` satisfying

\[
Bw=f-Ah.
\]

This is `configuration_harmonic_exchange_corrector_exists`. Count preservation gives `Bh=0`, and `configuration_harmonic_corrector_all_rates` proves

\[
H(\epsilon)h=f-Bw
\]

using the same `w` at every rate.

### 4. A residual comparison gives the quantitative squeeze

`FastRateLimit.lean` proves a generic theorem for finite symmetric operators. Positivity of `B` and domination

\[
\epsilon\langle x,Bx\rangle\le\langle x,H(\epsilon)x\rangle
\]

combine with the fixed residual corrector to establish Poisson solvability, integrability, and

\[
0\le I(\epsilon)-\langle f,h\rangle
\le\frac{\langle w,Bw\rangle}{\epsilon}.
\]

The reference residual solution for `epsilon B` is explicitly `epsilon⁻¹ w`. The comparison applies even though `B` has a nontrivial kernel. The named APIs are `spectral_integral_exchange_residual_bounds` and `spectral_integral_tendsto_of_exchange_residual`.

The actual-model domination follows because the difference between the full form and `epsilon` times the exchange form is the nonnegative rate-zero East form.

### 5. Exact pairing and variance give the displayed limit

The earlier actual-law harmonic computation gives

\[
\langle f,h\rangle=n(1-c)[1-(1-c)^n],
\qquad\operatorname{Var}_c(K)=nc(1-c)>0.
\]

The final assembly divides the integral squeeze by this variance. One admissible constant is

\[
C(n,c)=\frac{\langle w,Bw\rangle}{nc(1-c)}\ge0.
\]

Corrector existence makes this a finite real constant. The theorem does not evaluate it as an explicit elementary function of size and density.

## Monotonicity and the direction of convergence

The existing declaration `configuration_east_iat_antitone_rate` in `FullEastRateComparison.lean` states that, at fixed `N,c`,

\[
0<\epsilon_1\le\epsilon_2
\quad\Longrightarrow\quad
\tau_{n,c}(\epsilon_2)\le\tau_{n,c}(\epsilon_1).
\]

It follows from ordering of the actual Dirichlet forms as the exchange rate increases. The new residual squeeze and limit theorem add the exact limiting value and the fixed-parameter error estimate. The combined statement is **nonincreasing convergence from above**.

Strict decrease is not asserted. In the one-site case `N=0`, there are no exchange edges and the IAT is identically one, which agrees with the limit formula. Monotonicity is supplied by the existing actual-model comparison theorem; a generic `C/epsilon` squeeze alone would not order the function at two different rates.

## Scalar integral limit and process averaging

The new main result is a scalar theorem about the stationary time-integrated covariance of the total count for the actual full dynamics. Its proof identifies the exchange kernel and computes the required count-restricted bilinear form, which are structural ingredients relevant to averaging.

The declarations above do not establish convergence in law of the whole configuration process, convergence of count paths on a path space, convergence of transition kernels for every observable, or a full finite-dimensional-distribution averaging theorem. They also do not assert that the count projection is itself Markov at a finite exchange rate. Those are different statements and require their own precise formulation and proof.

The result is fixed-size and fixed-density. It supplies neither a bound on `C(n,c)` uniform in size or density nor interchange of the fast-swap limit with a thermodynamic or dilute limit. In particular, substituting a diverging size or a vanishing density into an existential fixed-parameter bound does not establish a joint scaling law.

## Verification status and evidence

All five new modules have compiled locally with exit code 0 under Lean 4.35.0 and pinned mathlib revision `56a005855ea17e0b0958f73ec801ae140b0a1679`. Their final verified source SHA256s are:

| Source | SHA256 |
| --- | --- |
| `ConfigurationCountFibers.lean` | `98605763aa514b85659013562ddfa1ea1ca90d619ac06822cad746a9ab4be1a1` |
| `ConfigurationExchangeKernel.lean` | `12978da5f81daa1a42cbc79aad8ac7250dd7a47beed714f014e62b3794462128` |
| `FastRateLimit.lean` | `e8fafb53f3dffdbf6ceab97b76a6d18121d3b47aa7cacd3f14f1564b964b7065` |
| `CountHarmonicOrthogonality.lean` | `6f21c8ce9a9bee133163a823bbd21edca8279766a26016c9f465f9c01b895fc5` |
| `FullEastFastLimit.lean` | `298b2abef85e121dcdd5bab2e630e19f52092b524fcb388c5281136dba4aceb2` |

The independent review records all proof-only compiler repairs and confirms that no theorem statement, assumption, definition, or conclusion changed. The two bridge modules compiled without warnings. `FullEastFastLimit.lean` has two nonfatal lint warnings concerning an unnecessary `<;>` tactic combinator; its compiler exit code is zero. No warning-free integrated-project claim is made.

The clean integrated build and exhaustive axiom audit subsequently passed at source commit `1eff63954362d7b782f5e4f25bc6ebe3024fd2c2`, in [GitHub Actions run 48987509572](https://github.com/WillyNilsson/open-math-agents/actions/runs/48987509572). The complete inventory is thirty modules and 307 theorem/lemma declarations. The root independently downloaded and checked the evidence against the exact tested Git sources, including all 36 recorded source/configuration/generated-audit hashes. Only the standard axioms `propext`, `Classical.choice` and `Quot.sound` appear. The [current verification receipt](../verification/ALL_ALGEBRAIC_FAST_LIMIT_ACTIONS_RECEIPT.md) records the source identity, artifact metadata and complete scope. The clean build retains nonfatal style/deprecation warnings; compilation and the audit pass.

The source contains no new assumed convergence principle or corrector-existence axiom. Semantic review and individual local compiler results are documented separately from final integrated verification.
