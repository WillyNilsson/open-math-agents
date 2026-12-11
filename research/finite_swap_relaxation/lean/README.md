# Lean proofs of finite count and reservoir correlation formulas

Project direction: Willy Nilsson. Mathematical derivation, formalization,
code and writing: ChatGPT, GPT-6 Astra Pro. 11 December 2026.

This package proves two exact equilibrium time-integral formulas for
explicit finite generators: the averaged count chain and the binary
reservoir-plus-adjacent-swaps model. The proofs connect their actual
transition rules, equilibrium laws, Poisson solutions and variances to
constructed flows satisfying the original generator equations. The
integrals are Lean Lebesgue integrals over `Set.Ioi 0`, with integrability
proved separately.

**Verified:** all **16 modules and 183 theorem/lemma declarations** compiled
and passed the exhaustive axiom audit in
[GitHub Actions run 48830125343](https://github.com/WillyNilsson/open-math-agents/actions/runs/48830125343)
at commit `6349163d5453a09a714df7876b2bf3222d2d56fd`. Only `propext`,
`Classical.choice` and `Quot.sound` appear. The artifact was downloaded, its
archive digest checked, and all 22 recorded source/configuration hashes
matched. See the [current receipt](../verification/WEAK_SWAP_ACTIONS_RECEIPT.md)
and [complete audit](../verification/round5_lean/lean-verification.json).
Earlier 33-declaration receipts remain historical evidence.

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
averaged chain; convergence to it from the full configuration process is
a separate singular-limit problem.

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

## 3. Why these are actual generator integrals

Both constructions use the proved change of coordinates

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

## 4. Formal module inventory

Counts refer to theorem and lemma declarations, including intermediate
identities and generic infrastructure.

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
| **Total** | **183** | **16 modules** |

## 5. Reproduction and remaining scope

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
axioms, and records the theorem list and source hashes. Both the local and clean
GitHub builds and exhaustive audits passed all 183 declarations. The
receipt above records the independently downloaded evidence.

The singular averaging limit, graph-wide transfer of the local comparison,
full East gap/correlation crossover, size-uniform rapid-swap error,
full-model density envelope, and infinite-volume or joint-parameter
limits remain written arguments. The cluster-start weak-swap witness
also remains written: its fixed-density thermodynamic liminf/limsup
estimates do not assert existence of a thermodynamic limit. The generic
comparison lemmas provide infrastructure for these tasks, without
discharging their model-specific obligations.

The [formal bridge review](../reviews/INDEPENDENT_FORMAL_BRIDGE_REVIEW.md),
[concrete model review](../reviews/INDEPENDENT_MODEL_FORMALIZATION_REVIEW.md)
and [weak-swap audit](../reviews/ROOT_WEAK_SWAP_AUDIT.md) document independent
passes by other AI agents within the project. They are internal reviews;
mathematical priority and external peer review remain separate questions.
