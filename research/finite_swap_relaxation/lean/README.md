# Lean proofs and candidates for finite correlations and marker probability

Project direction: Willy Nilsson. Mathematical derivation, formalization,
code and writing: ChatGPT, GPT-6 Astra Pro. 12 December 2026.

This package proves two exact equilibrium time-integral formulas for
explicit finite generators, two-sided bounds for the actual full
East-plus-adjacent-exchanges model, its fixed-size fast-swap and dilute
IAT limits, and its exact density supremum. The proofs connect actual
transition rules, equilibrium laws, Poisson equations and variances to
constructed flows satisfying the original generator equations. The
integrals are Lean Lebesgue integrals over `Set.Ioi 0`, with integrability
proved. Separate modules formalize the actual integer-lattice
protected-marker recursion, global two-buffer isolation, and the
arbitrary-cutoff logarithmic pivotal seed barrier. Four new candidate
modules add the actual finite Bernoulli pivotal-event probability and
fixed-observable density derivative, covariance and influence identities.

The candidate inventory contains **37 modules and 385 theorem/lemma
declarations**, including intermediate and generic results. **The final
integrated compilation and exhaustive axiom audit are pending.** CI at
`51ebb18` compiled `BernoulliCountTail` and `BernoulliDensityDerivative`.
The probability repair at `830b76b9589905f19270410b7823bd60dd3ea72e`
still needs a final verification receipt. Source inventory, individual
module compilation and the integrated axiom audit are distinct checks.

The [round-9 verification receipt](../verification/ALL_RATE_DENSITY_MARKER_ACTIONS_RECEIPT.md)
records the successful clean build and exhaustive audit of the earlier
**33 modules and 341 declarations**, at tested source
`bad94ee1db64953f85466b5e2ed9db117d634781`, together with independently
downloaded evidence and exact source hashes. Its evidence is retained
for that snapshot. The allowed axioms are `propext`, `Classical.choice`
and `Quot.sound`.
The preceding 307-declaration
[clean-build receipt](../verification/ALL_ALGEBRAIC_FAST_LIMIT_ACTIONS_RECEIPT.md)
and the earlier 273-, 244-, 183- and 33-declaration receipts remain
historical evidence for their respective snapshots.

The accompanying written theorem now gives, uniformly over `epsilon>=0`
and finite `Nc^4>=4`,

\[
\log\tau_N,\ \log\gamma_N^{-1}
=\min\!\left\{\frac{\ell^2}{2\log2}
 +\frac{\ell}{\log2}\log\ell,\ \log_+(1/\epsilon)\right\}+O(\ell)
\]

as `c` tends to zero, with `ell=log(1/c)` and `log_+(1/0)=+infinity`.
This full crossover theorem is **not fully formalized in Lean**. The
new probability estimate is the fixed-cutoff binomial bound; the sharper
factorial certificate count, renewal analysis, finite witness covariance,
conditional energies, block comparison and published CFM input retain
written proof status. See the [current review](../FACTORIAL_AND_PROBABILITY_REVIEW.md).

## 1. Exact averaged count-chain correlation

For a positive integer \(N\) and \(0<c<1\), the state is
\(k\in\{0,\ldots,N\}\). The actual birth and death rates are

\[
b_k=\frac{c(N-k)(k+1)}N,\qquad
d_k=\frac{(1-c)k^2}N.
\]

The generator is
\(Lf(k)=b_k[f(k+1)-f(k)]+d_k[f(k-1)-f(k)]\), with unavailable endpoint
terms removed. Its equilibrium distribution is the explicit finite law
\(\pi(k)=\binom Nk c^k(1-c)^{N-k}\). Lean proves normalization, strict
positivity, detailed balance, stationarity, mean \(Nc\) and variance
\(Nc(1-c)\).

Writing \(g(k)=k-Nc\), the final theorem is

\[
\boxed{\frac{1}{Nc(1-c)}\int_0^\infty
\sum_{k=0}^N\pi(k)g(k)(P_tg)(k)\,dt
=\frac{1-(1-c)^N}{c}.}
\]

The declaration is `FiniteSwap.finiteCountFlow_normalized_integral` in
[`CountFlow.lean`](FiniteSwap/CountFlow.lean). The harmonic potential
\(u(k)=NH_k\), where \(H_k=\sum_{j=1}^k1/j\), satisfies
\(-Lu=g\), including both boundaries. Finite binomial Stein identities
give
\(\mathbb E_\pi[gu]=N(1-c)[1-(1-c)^N]\). These identities and the
spectral integration theorem establish the displayed result; its only
hypotheses are the size and density restrictions.

See [the finite count flow scope](FINITE_COUNT_FLOW_SCOPE.md) and
[the binomial equilibrium scope](BINOMIAL_EQUILIBRIUM_SCOPE.md) for the
definitions and intermediate certificates. The count model is the finite
averaged chain. The full-model scalar IAT convergence is now formalized
below; convergence of the whole configuration process to an averaged
process is a separate statement.

## 2. Exact reservoir-plus-swaps correlation

For \(M\ge1\) binary sites, let \(L_{\mathrm{res}}\) have a rate-one
Bernoulli\((c)\) heat-bath reservoir at site zero and an adjacent
transposition clock of rate \(\epsilon\) on every edge. The generator
acts on every observable on the full configuration space. An update that
retains the current bit, or exchanges equal bits, contributes zero.

For \(0<c<1\) and \(\epsilon>0\), let \(\pi_c\) be the independent
Bernoulli product law and \(g(\eta)=K(\eta)-Mc\). Lean proves

\[
\boxed{\frac{1}{Mc(1-c)}\int_0^\infty
\mathbb E_{\pi_c}[g\,P_tg]\,dt
=M+\frac{(M-1)(2M-1)}{6\epsilon}.}
\]

The declaration is `FiniteSwap.configuration_reservoir_iat_exact` in
[`ConfigurationSemigroup.lean`](FiniteSwap/ConfigurationSemigroup.lean).
The code uses \(M=N+1\), so its parameter \(N=0\) includes the one-site
case. The generator, product expectation, state probabilities, stationary
law, adjoint identity, exact Dirichlet form, full-configuration Poisson
equation and variance normalization are all proved from their definitions.
The final theorem assumes only the physical parameter restrictions.

The [configuration semigroup scope](CONFIGURATION_SEMIGROUP_SCOPE.md)
details this assembly. This model contains the reservoir and exchanges;
the full East model also contains facilitated interior flips.

## 3. Actual full-East count correlation bounds

For the actual n-site East model, the reservoir and exchanges above are
supplemented by the facilitated interior heat-bath clocks. Their exact
added Dirichlet form is nonnegative, so the full operator dominates the
reservoir operator. The newly proved generic range inclusion supplies an
actual full-model Poisson solution from the existing reservoir solution.
The original-coordinate full-East flow and its correlation integrability
are then proved from the actual generator.

For `n>=1`, `0<c<1`, and `epsilon>0`, the current final statement is

\[
\boxed{\frac{1-(1-c)^n}{c}\le\tau_n(c,\epsilon)
\le n+\frac{(n-1)(2n-1)}{6\epsilon}.}
\]

The declaration `FiniteSwap.configuration_east_iat_geometric_bounds` in
[`FullEastGeometricLower.lean`](FiniteSwap/FullEastGeometricLower.lean)
combines the stronger lower bound with the reservoir upper bound. Its only
hypotheses are the physical parameter conditions. `configurationEastIAT`
is the actual full-flow correlation integral divided by the actual count
variance. The upper bound uses proved energy domination and actual integral
monotonicity.

For the lower bound, `ConfigurationCountProjection` proves that the actual
product expectation pushes forward to the explicit binomial count law.
It evaluates the actual Dirichlet form for every count trial, including
the reservoir and every facilitated adjacent position. Exchanges preserve
the count pointwise. With `h(k)=n H_k`, the covariance and energy both equal
`n(1-c)[1-(1-c)^n]`. The completed-square variational inequality and the
actual Poisson-to-integral identity give the displayed bound. The source
also proves it dominates the preceding `n/[1+(n-1)c]` estimate. This bridge
does not assume that the full generator preserves count-only functions.

The code uses `n=N+1`, including the one-site case N=0, where both bounds
equal one. See [the harmonic count bridge](COUNT_VARIATIONAL_BRIDGE.md) and
the [preceding full-East scope map](FULL_EAST_IAT_SCOPE.md).

### Dependence on exchange rate

[`FullEastRateComparison.lean`](FiniteSwap/FullEastRateComparison.lean)
proves for the actual full-model integral:

\[
0<e_1\le e_2\implies\tau_n(c,e_2)\le\tau_n(c,e_1),
\]

\[
\tau_n(c,ae_1+(1-a)e_2)
\le a\tau_n(c,e_1)+(1-a)\tau_n(c,e_2)
\quad(0\le a\le1,\ e_1,e_2>0).
\]

The final declarations are `configuration_east_iat_antitone_rate` and
`configuration_east_iat_convex_rate`. The energy's affine dependence is
derived from the actual exchange clocks. Actual Poisson existence supplies
all operator-level source equations, and normalization uses the same
strictly positive variance at every rate. The generic `OperatorConvexity`
module permits zero modes. No strictness or infinite-volume statement is
claimed. See [the independent rate review](../reviews/INDEPENDENT_RATE_REVIEW.md).

### Actual fixed-size fast-swap limit

[`FullEastFastLimit.lean`](FiniteSwap/FullEastFastLimit.lean) proves

\[
\lim_{\epsilon\to\infty}\tau_n(c,\epsilon)=\frac{1-(1-c)^n}{c},
\]

and, at each fixed `n>=1` and `0<c<1`,

\[
\exists C\ge0\quad\forall\epsilon>0:\qquad
0\le\tau_n(c,\epsilon)-\frac{1-(1-c)^n}{c}\le\frac C\epsilon.
\]

The final declarations are `configuration_east_iat_fast_swap_limit` and
`configuration_east_iat_fast_swap_error_bound`. The code uses `n=N+1`.
Their only final premises are the physical size and density conditions.
The quantified constant depends on those parameters and is not asserted
to be uniform or given by an explicit sharp expression.

The actual exchange operator is the rate-one minus rate-zero conjugated
full generator. Its exact squared-increment energy and strict product-law
positivity identify its kernel with adjacent-swap-invariant observables.
Equal-count configurations are related by a coordinate permutation, and
adjacent transpositions generate all such permutations. The kernel is
therefore exactly the weighted count functions.

Polarizing the actual count-trial energy and applying the proved binomial
Stein identity shows that the harmonic residual is orthogonal to every
count function. Symmetry supplies an actual exchange corrector `w`.
The generic `FastRateLimit` theorem derives Poisson existence,
integrability and the error bound from this residual and energy
domination. The last module evaluates and normalizes the limit in the
original model coordinates. Thus the model-specific corrector and kernel
claims are proved, rather than left as final hypotheses.

The existing rate theorem also proves the IAT is nonincreasing, so the
convergence is from above. Strict decrease is not asserted. The one-site
case has constant IAT equal to one. See
[the completed fast-swap scope](FULL_EAST_FAST_LIMIT_SCOPE.md),
[the residual bridge](FAST_RATE_BRIDGE.md), and
[the independent semantic review](../reviews/INDEPENDENT_FAST_LIMIT_REVIEW.md).

### Actual dilute limit and exact density supremum

For fixed `n=N+1>=1` and `epsilon>0`, define

\[
U_n(\epsilon)=n+\frac{(n-1)(2n-1)}{6\epsilon},\qquad
t_j=n+\frac{j(2n-j-1)}{2\epsilon},\qquad
D_n(\epsilon)=\frac1n\sum_{j=1}^{n-1}t_j^2.
\]

[`FullEastDensityEnvelope.lean`](FiniteSwap/FullEastDensityEnvelope.lean)
proves for every actual physical density `0<c<1` that

\[
\boxed{U_n(\epsilon)-cD_n(\epsilon)
\le\tau_n(c,\epsilon)\le U_n(\epsilon).}
\]

Consequently,

\[
\boxed{\lim_{c\downarrow0}\tau_n(c,\epsilon)
=\sup_{0<c<1}\tau_n(c,\epsilon)
=n+\frac{(n-1)(2n-1)}{6\epsilon}.}
\]

The final declarations are `configuration_east_iat_dilute_bounds`,
`configuration_east_iat_dilute_limit`, and
`configuration_east_density_supremum`. The module also proves the
corresponding `IsLUB` statement for the set of actual IAT values over
physical densities.

The reservoir Poisson potential is a linear observable with coordinate
differences `t_j`. Its exact additional facilitated East energy is
`c^2(1-c) sum_{j=1}^{n-1} t_j^2`; the reservoir site is already included
in the reference operator. The full-model variational principle and
actual Poisson-to-integral identity give the lower estimate. Dividing by
the proved count variance `n c(1-c)` yields precisely the error `c D_n`.
The upper estimate is the existing full-East/reservoir comparison.

The one-sided limit holds at fixed size and fixed positive exchange rate.
Its total-function density wrapper agrees with the actual IAT throughout
`0<c<1`, which holds eventually as `c` approaches zero from above. The
supremum itself ranges only over those physical densities. No value at
the degenerate endpoint `c=0`, density-monotonicity assumption, or
attainment at an interior density is used. `D_n` is the explicit error
coefficient, not a proved derivative of the IAT. No uniform joint
dilute/large-size/small-rate limit is asserted. For one site, `D_1=0`
and the IAT is exactly one.

See [the density-envelope scope](FULL_EAST_DENSITY_ENVELOPE_SCOPE.md) and
[the independent density review](../reviews/INDEPENDENT_DENSITY_ENVELOPE_REVIEW.md).

## 4. Why these are actual generator integrals

All three model constructions use the proved change of coordinates

\[
(Wf)(x)=\sqrt{\pi(x)}f(x),\qquad H=W(-L)W^{-1}.
\]

Strict positivity of the actual equilibrium weights makes \(W\)
invertible. The generic `WeightedJump` and `WeightedLinear` modules
preserve the weighted pairing and transfer the model's proved
self-adjointness, nonnegative energy and Poisson equation to a symmetric
positive semidefinite Euclidean linear map.

`SpectralPoisson` constructs \(T_t\) from the eigenbasis of that map and
proves its evolution properties. Each model then returns to its original
observable coordinates, \(P_t=W^{-1}T_tW\), and proves

\[
P_0f=f,\qquad P_{s+t}f=P_s(P_tf),\qquad
\frac{d}{dt}P_tf=L(P_tf).
\]

The physical weighted correlation is formally identified with the
Euclidean correlation. If \(Hu=f\), the generic theorem proves

\[
\int_0^\infty\langle f,T_tf\rangle\,dt=\langle f,u\rangle.
\]

Zero eigenvalues require no inverse or assumed positive spectral gap:
the Poisson equation forces the corresponding coefficients of \(f\) to
vanish. Positive modes have integrable exponential decay. The separate
`SpectralUniqueness` module proves that every globally differentiable
solution of \(y'=-Hy\) agrees with this spectral flow at its actual
initial value. This supplies a uniqueness characterization of the
operator evolution. A probability space of stochastic sample paths is
not constructed; the completed theorems use the finite
generator-semigroup formulation of equilibrium correlation.

## 5. Deterministic protected-marker barrier at every cutoff

[`ProtectedMarker.lean`](FiniteSwap/ProtectedMarker.lean) defines the
actual simultaneous-deletion recursion on Boolean configurations
`eta : ℤ → Bool`:

\[
a_0(\eta,i)=\eta_i,\qquad
a_{s+1}(\eta,i)=a_s(\eta,i)\land\neg a_s(\eta,i-(s+1)),
\qquad R_s=\frac{s(s+1)}2.
\]

It proves irreversible deletion, distance greater than `s` between
distinct level-`s` marks, and dependence of the output at `i` only on
the initial interval `[i-R_s,i]`. It then proves the full two-buffer
isolation lemma: configurations agreeing outside an interval `[a,b]`
of span `ell=b-a`, with a common occupied left endpoint and empty
adjacent buffers of length `ell`, agree everywhere at level `ell` and
at every later level. The proof covers both complete exterior regions
as well as the interval interior.

[`ProtectedMarkerSeeds.lean`](FiniteSwap/ProtectedMarkerSeeds.lean)
uses that isolation theorem to prove an actual pivotal-birth barrier.
Let `eta(-1)=1`, `eta(0)=0`, and let `eta+` add the excitation at zero.
For every cutoff `s>=1`,

\[
\boxed{a_s(\eta)\ne a_s(\eta^+)
\quad\Longrightarrow\quad
\#\{i\in[-R_s,R_s]:\eta_i=1\}
\ge\lfloor\log_2s\rfloor+2.}
\]

The final declaration is `protectedMarker_pivotal_seed_bound`. It counts
original occupied sites, including the facilitator and excluding the new
birth. Its formal statement needs only the occupied facilitator and a
surviving discrepancy; the discrepancy itself rules out an already
occupied birth site. No finite-support assumption on the initial
configuration is required.

The argument starts with `[-1,0]`. If its current span is at most the
target cutoff, a surviving discrepancy forces another original occupied
site into an adjacent buffer. Adjoining this site increases the selected
finite-set cardinality by exactly one and at most doubles the span.
The proof iterates these actual interval extensions and uses causal
truncation to place every selected seed in the displayed finite window.
It assumes neither monotonicity of pivotality under adding occupied
sites nor a cover by inclusion-minimal pivotal patterns.

This completes the deterministic arbitrary-cutoff lower barrier in the
verified baseline. The new candidate modules below connect that barrier
to the actual finite-product probability. Sharpness examples, the sharper
factorial certificate count, renewal identities, finite-witness covariance,
conditional outside-anchor energies and application to the full physical
crossover remain written arguments. In this auxiliary lattice theorem,
zero is the location of a possible facilitated birth; it is not the fixed
boundary site of the finite physical chain.

See [the protected-marker scope](PROTECTED_MARKER_SCOPE.md) and
[the independent marker review](../reviews/INDEPENDENT_PROTECTED_MARKER_LEAN_REVIEW.md).

## 6. Actual Bernoulli pivotal-event probability: candidate bridge

Let `R_s=s(s+1)/2`, `m_s=floor(log_2 s)+2`, and `s>=1`. The candidate
conclusion for the actual event under the independent Bernoulli(`c`) law
on `[-R_s,R_s]`, with `0<=c<=1`, is

\[
\boxed{\mathbb P_c(\eta_{-1}=1,\eta_0=0,
 a_s(\eta)\ne a_s(\eta^{0\to1}))
\le (1-c)\binom{2R_s-1}{m_s-1}c^{m_s}.}
\]

The probability is defined as the existing recursive product expectation
of the actual event indicator; no probability estimate is assumed in its
definition. `BernoulliCountTail` derives
`E_c[1_(K>=k)]<=choose(N,k)c^k` from the independent-bit recursion and
Pascal's identity, including `k>N` and both endpoint densities.

`ProtectedMarkerProbability` reserves independent bits for the occupied
facilitator and empty birth source. The deterministic seed theorem forces
at least `m_s-1` occupied remaining coordinates. The source derives the
exact factor `c(1-c)` before applying the occupied-count tail.

`ProtectedMarkerWindowProbability` proves that its canonical coordinate
map lists each site of `[-R_s,R_s]` other than `-1` and `0` exactly once.
It also proves that arbitrary modifications outside the window preserve
the pivotal event. Thus the intended result concerns the actual finite
cylinder; it does not construct an infinite product measure or assume
that the exterior must be empty in the original configuration.

The final candidate declarations are
`protectedMarker_window_birth_probability_le` and
`protectedMarker_window_birth_probability_le_without_vacancy`.
The latter drops the factor `1-c`. The count-tail source compiled in CI;
verification of the repaired probability modules and their integrated
axiom audit remains pending.

This binomial estimate addresses the fixed-cutoff rare-event bridge. It
does not certify the factorial certificate count used by the new all-rate
theorem. See [the probability scope](PROTECTED_MARKER_PROBABILITY_SCOPE.md).

## 7. Actual density differentiation and absolute influences

[`BernoulliDensityDerivative.lean`](FiniteSwap/BernoulliDensityDerivative.lean)
differentiates the actual recursive independent-bit expectation of a fixed
observable `f : BinaryConfiguration N -> Real`. It derives

\[
c(1-c)\,\frac{d}{dc}\mathbb E_c[f]
=\mathbb E_c[(K-Nc)f],\qquad
\frac{d}{dc}\mathbb E_c[f]
=\sum_i\mathbb E_c[f(\eta^{i\to1})-f(\eta^{i\to0})].
\]

The `HasDerivAt` and differentiability statements are proved from the
expectation recursion; the covariance identity is a conclusion. The
existing count-mean theorem identifies its right-hand side with the actual
count covariance. Each signed coordinate difference is independent of
the replaced bit, so averaging over the complete state space gives the
correct influence expectation.

For `0<=c<=1`, the additional inequalities are

\[
\left|\frac{d}{dc}\mathbb E_c[f]\right|
\le\sum_i\mathbb E_c|\Delta_i f|,\qquad
|\operatorname{Cov}_c(K,f)|
\le c(1-c)\sum_i\mathbb E_c|\Delta_i f|.
\]

No monotonicity of the observable or a pivotal event is required. The
multiplied covariance identity is algebraic at every real density, while
the divided version requires `0<c<1`; probability and absolute-influence
bounds use `0<=c<=1`. The volume, observable and any cutoff are held fixed
during differentiation. For a marker witness, differentiate at fixed
cutoff and only then choose `s=s(c)` in the resulting pointwise identity.
The module does not differentiate the staircase cutoff itself.

This 14-declaration source compiled in CI at `51ebb18`. Its inclusion in
the final exhaustive current-source audit remains pending. It supplies
a finite-product derivative bridge, not the renewal calculation or the
finite witness covariance estimate. See
[the density-derivative scope](BERNOULLI_DENSITY_DERIVATIVE_SCOPE.md) and
[independent semantic review](../reviews/DENSITY_DERIVATIVE_SEMANTIC_REVIEW.md).

## 8. Formal module inventory

Counts refer to theorem and lemma declarations, including intermediate
identities and generic infrastructure. The first 33 modules retain their
round-9 verification; the candidate total awaits one final integrated
compile and exhaustive axiom-audit receipt.

| Module | Count | Main contribution |
|---|---:|---|
| `LocalComparison` | 8 | Two-site quadratic forms and sum-of-squares comparison |
| `WeightedRow` | 7 | Finite-matrix weighted maximum principle and dual rows |
| `CountChain` | 18 | Actual count generator, harmonic Poisson equation and killed-walk profile |
| `BinomialPoisson` | 25 | Explicit equilibrium, Stein identities and Poisson pairing |
| `Reversible` | 15 | Dirichlet identity, variational comparison and residual energy |
| `WeightedJump` | 9 | Square-root-weight conjugation of jump generators |
| `WeightedLinear` | 7 | Conjugation of weighted symmetric linear maps |
| `SpectralPoisson` | 13 | Spectral flow, integrability and Poisson integral theorem |
| `SpectralUniqueness` | 2 | Scalar and finite-dimensional ODE uniqueness |
| `CountHamiltonian` | 15 | Actual count operator and spectral correlation assembly |
| `CountFlow` | 6 | Original count-coordinate flow and exact integral |
| `Configuration` | 6 | Actual reservoir/exchange generator and Poisson equation |
| `BernoulliConfiguration` | 12 | Product expectation, covariance, variance and pairing |
| `ConfigurationReversible` | 15 | Actual product-law stationarity and self-adjointness |
| `ConfigurationEnergy` | 6 | Strict weighted positivity and exact transition energy |
| `ConfigurationSemigroup` | 19 | Actual configuration flow and exact integral |
| `ConfigurationLocalEnergy` | 11 | Arbitrary-coordinate constrained product-law bilinear form |
| `FullEast` | 15 | Actual facilitated generator, stationarity, symmetry, nonnegativity and reservoir domination |
| `FullEastCountEnergy` | 9 | Count preservation, coordinate differences and exact full count energy |
| `OperatorComparison` | 14 | Kernel/range order, derived Poisson existence, variational and integral comparisons |
| `FullEastFlow` | 12 | Actual full flow, integrability and two-sided count-IAT bounds |
| `ConfigurationCountProjection` | 13 | Actual product-to-binomial pushforward and full count-trial energy |
| `FullEastGeometricLower` | 7 | Harmonic trial, geometric lower bound and comparison to the prior bound |
| `OperatorConvexity` | 2 | Poisson-pairing and spectral-integral convexity with zero modes |
| `FullEastRateComparison` | 7 | Actual affine energy, nonincreasing rate dependence and convexity |
| `ConfigurationCountFibers` | 6 | Equal-count permutations and factorization of adjacent-swap invariants |
| `ConfigurationExchangeKernel` | 8 | Actual exchange energy, kernel characterization, count-rate independence and domination |
| `CountHarmonicOrthogonality` | 5 | Actual count cross form and harmonic residual orthogonality |
| `FastRateLimit` | 8 | Derived Poisson existence, integrability, residual bound and fast-rate convergence |
| `FullEastFastLimit` | 7 | Actual exchange corrector, normalized IAT limit and fixed-size error |
| `FullEastDensityEnvelope` | 11 | Actual linear-density error, dilute IAT limit and exact physical-density supremum |
| `ProtectedMarker` | 15 | Actual integer-lattice recursion, deletion, causality, separation and global two-buffer isolation |
| `ProtectedMarkerSeeds` | 8 | Distinct-seed interval growth, causal truncation and arbitrary-cutoff pivotal seed barrier |
| **Verified round-9 subtotal** | **341** | **33 modules at the historical checked source** |
| `BernoulliCountTail` | 5 | Actual occupied-count tail from independent-bit recursion; compiled in CI |
| `ProtectedMarkerProbability` | 10 | Actual pivotal indicator, facilitator/source factorization and count-tail bound; repaired candidate pending |
| `ProtectedMarkerWindowProbability` | 15 | Canonical window coordinates, exterior invariance and actual cylinder probability; candidate pending |
| `BernoulliDensityDerivative` | 14 | Actual derivative, count covariance and absolute-influence identities; compiled in CI |
| **Candidate total** | **385** | **37 modules; integrated verification pending** |

## 9. Reproduction and remaining scope

Use **Lean 4.35.0** and mathlib revision
`56a005855ea17e0b0958f73ec801ae140b0a1679`; `lake-manifest.json` pins the
transitive dependencies. From this directory run:

```bash
lake exe cache get
lake build
python3 audit_lean.py
```

The audit enumerates declarations from every module, invokes Lean's axiom
printer, checks the complete result against the three allowed standard
axioms, and records the theorem list and source hashes. For the current
385-declaration candidate, the final integrated build and exhaustive audit
remain pending. CI compilation of two new modules is supporting evidence,
not a completed audit of all four new modules.

The round-9 receipt records its passed clean build and exhaustive audit.
All 341 declarations at that tested source use only the permitted standard
axioms. Its downloaded axiom log and 39 source/configuration/generated-audit
hashes were verified against that historical source. Successful individual
local checks and a separate marker audit remain supporting evidence. The
preceding 307-declaration receipt likewise retains its original scope.

The project runner now lists 19 reproducibility programs. The first 18
passed CI; the nineteenth, the actual small-cutoff marker-probability
checker, was independently reproduced locally. That checker covers
526,370 complete assignments at cutoffs one through four and five rational
densities, including both endpoints. These exact finite checks support the
event interpretation but do not replace the general Lean compilation or
the universal written proofs. The final receipt must record all checks
against the same source snapshot.

Formal coverage now includes the actual scalar fixed-size fast-swap
limit and existential `C/epsilon` error, the fixed-size dilute limit and
exact density supremum, and the complete deterministic arbitrary-cutoff
marker isolation and logarithmic seed barrier. The density supremum is
an exact least-upper-bound statement; an interior maximizing density is
not asserted.

Full process averaging, graph-wide transfer of the local comparison,
the full East gap/correlation crossover, an explicit size-uniform sharp
rapid-swap error, and infinite-volume or joint-parameter scaling results
remain separate written arguments. The new candidate probability and
derivative modules address specific finite-product bridges. The factorial
certificate count, renewal analysis, finite marker-witness covariance,
outside-anchor energies, block comparisons and their final application to
the physical crossover still need formalization. Exact Python certificates
support those written derivations. The deterministic core and generic
comparison lemmas provide checked infrastructure for the remaining work.

The [formal bridge review](../reviews/INDEPENDENT_FORMAL_BRIDGE_REVIEW.md),
[concrete model review](../reviews/INDEPENDENT_MODEL_FORMALIZATION_REVIEW.md)
and [weak-swap audit](../reviews/ROOT_WEAK_SWAP_AUDIT.md) document independent
passes by other AI agents within the project. They are internal reviews;
mathematical priority and external peer review remain separate questions.

The added [full-East semantic review](../reviews/INDEPENDENT_FULL_EAST_REVIEW.md)
and [finite-cluster review](../reviews/INDEPENDENT_FINITE_CLUSTER_REVIEW.md)
separately check model fidelity and the written finite-size extension.
