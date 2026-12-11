# Finite-rate relaxation and a uniform rapid-swap limit

**11 December 2026. Project direction: Willy Nilsson. Mathematical derivation,
literature review, code and writing: ChatGPT, GPT-6 Astra Pro.**

This package continues the East-model calculation in
`research/physics_landmarks_continuation`. It gives complete written proofs for
a specified stochastic model: a binary East chain with an excited boundary,
heat-bath flips, and adjacent exchanges of excitations. The new proofs remove
the earlier assumption that swapping is infinitely fast before the system
size grows.

These are model theorems. They do not solve the physical glass-transition
landmark PC-911. Mathematical priority has not been established. The proofs
have been checked through separate AI-assisted derivations and executable
certificates; they have not been independently peer reviewed or formalized in
Lean.

**Publication and reproduction:** [research review PR #1](https://github.com/WillyNilsson/open-math-agents/pull/1)
is open. [GitHub Actions run 48812701053](https://github.com/WillyNilsson/open-math-agents/actions/runs/48812701053)
successfully reran all five checks at code commit
`072ae4fa05ce05e60e675e68da16ec7ceb12a613`.
[The verification receipt](verification/GITHUB_ACTIONS_RECEIPT.md) identifies
the tested commit, retained artifact and source hashes.

## The model and the quantities being bounded

There are N binary variables eta_i, a permanently excited left boundary
eta_0=1, and a density 0<c<1. The baseline heat-bath clock is one: site i is
created at rate c eta_(i-1) and removed at rate (1-c) eta_(i-1). Every adjacent
unequal pair exchanges at rate epsilon>0. These exchange clocks are additional
to the unchanged flip clocks. The boundary is not exchanged.

The equilibrium distribution is product Bernoulli(c). Write K for the total
excitation, gamma_N for the spectral gap of minus the generator, and tau_N for
the equilibrium integrated autocorrelation of K, divided by Var(K)=Nc(1-c).
The inverse gap is the longest exponential L2 relaxation time. The count
correlation integral can be smaller; it is not assumed to be the inverse gap.

## 1. A gap at every finite positive exchange rate

For every N>=1, 0<c<1, and epsilon>0,

\[
\boxed{\gamma_N(c,\epsilon)\ge
\frac{\epsilon c^2}{4(1+2\epsilon)}.}
\]

The full proof gives a sharper explicit constant. It bounds every centered
observable, with no restriction to the total count and no size-dependent
choice of epsilon. Consequently every normalized equilibrium correlation
integral is at most 4(1+2 epsilon)/(epsilon c^2).

The theorem extends to every finite connected simple graph, one reservoir,
one chosen orientation per edge, and **additive** facilitating flip rates.
It also gives the same product-equilibrium L2 gap on a bounded-degree
connected infinite graph. On the infinite graph the empty configuration is
still absorbing and has zero product-equilibrium measure. The result is not
a convergence claim from every initial state.

[Complete graph comparison and infinite-volume proof](glass_uniform/UNIFORM_GAP_COMPARISON.md).

## 2. Matching low-density relaxation powers

A nonlinear observable, the number of empty contiguous intervals, supplies
an exact finite-size variational bound. Combining it with the gap theorem
gives the particularly simple joint regime

\[
0<c<1,\qquad c\le\epsilon\le1,\qquad Nc\ge4:
\]

\[
\boxed{\frac{\epsilon c^2}{12}\le\gamma_N(c,\epsilon)
\le20\epsilon c^2,}
\qquad
\boxed{\frac1{20\epsilon c^2}\le\tau_N(c,\epsilon)
\le\frac{12}{\epsilon c^2}.}
\]

Thus the powers of both density and exchange rate are determined in this
regime. For any fixed positive finite epsilon, including epsilon>1, the
large-system low-density power is gamma=Theta_epsilon(c^2) and
tau=Theta_epsilon(c^-2), with explicit size conditions. No exact prefactor
is claimed.

The witness also proves a different exact limit when N remains fixed:

\[
\boxed{\lim_{c\downarrow0}\tau_N(c,\epsilon)
=N+\frac{(N-1)(2N-1)}{6\epsilon}.}
\]

That finite-size plateau explains why a small-chain computation alone cannot
determine the bulk density exponent.

[Complete witness, finite-size bounds and dilute-limit proof](glass_numerics/FINITE_RATE_WITNESS_AND_NUMERICS.md).

## 3. Uniform convergence to rapid swapping, with the optimal exponent

The earlier result was the exact fixed-size infinite-swap expression

\[
\tau_N(c,\infty)=\frac{1-(1-c)^N}{c}.
\]

The present result proves, at every fixed 0<c<1,

\[
\boxed{\sup_{N\ge1}\left[
\tau_N(c,\epsilon)-\frac{1-(1-c)^N}{c}\right]
=\Theta_c(\epsilon^{-1/2})\quad(\epsilon\to\infty).}
\]

Both sides are proved. The upper estimate is uniform over all chain lengths;
a thermodynamic variational lower estimate proves that the exponent one half
cannot be improved. Explicit constants and the finite-epsilon statements are
given in the proof. They are not uniform as c tends to zero.

It follows that, for arbitrary sequences N_j and epsilon_j both tending to
infinity at fixed c, tau_(N_j)(c,epsilon_j) tends to 1/c. No condition such
as epsilon_j growing faster than N_j^2 is needed for this correlation
integral. This does not claim uniform convergence of the entire configuration
process or of every observable.

The usual fixed-N expansion has an explicit leading coefficient a_N(c):

\[
\tau_N(c,\epsilon)-\tau_N(c,\infty)
=a_N(c)/\epsilon+o_N(\epsilon^{-1}),
\qquad
\lim_{N\to\infty}\frac{a_N(c)}N=\frac{1-c}{6c}.
\]

The linearly growing coefficient explains why the fixed-size expansion
cannot itself provide a uniform O(1/epsilon) error estimate.

[Complete residual, corrector, uniform upper and matching lower proofs](glass_corrector/UNIFORM_FAST_SWAP_CORRECTOR.md).

[Earlier fast-swap theorem, included for a self-contained dependency](glass_fast_limit/FAST_SWAP_EAST.md).

## How the proofs fit together

The finite-rate gap comes from an exact two-site positive-operator comparison
with the established coalescing-and-branching simple exclusion process.
Centered indicators of empty vertex sets form a basis for every centered
observable. Their generator becomes a matrix with nonnegative off-diagonal
entries. A square-root weight gives a negative row bound on any connected
graph, which proves the spectral estimate.

Long empty intervals supply the opposing low-density bound. Their variance,
covariance with K and transition energy can all be evaluated exactly under
the product equilibrium distribution.

For rapid swapping, the earlier Poisson solution leaves an explicit residual.
The error in the count correlation integral is exactly its inverse-generator
energy. Decomposing that residual on each fixed-count sector reduces the
estimate to one- and two-particle exclusion problems. A local spreading
construction avoids a loss proportional to N^2. A separate half-line
quadratic witness proves the matching square-root obstruction.

## Reproduce the checks

Use Python 3.12.16 and the pinned dependency file:

```bash
python -m pip install -r requirements.txt
python run_all.py
```

The runner executes the retained fast-limit verifier, the exact graph
comparison verifier, the rational empty-interval verifier, the corrector
verifier and the sparse full-generator diagnostics. It retains stdout,
stderr, return codes, source and result hashes, elapsed times, and dependency
versions under `verification/`.

The exact finite cases check algebra and implementation. The arbitrary-size
conclusions rely on the written proofs. Floating eigenpairs and Poisson
solutions have residual checks and are explicitly labeled diagnostics;
residuals are not formal eigenvalue certificates.

The published research observations include 30 full-generator cases, reaching
N=18, or 262144 states. See the JSON for parameters and residuals. The optional
plotting script requires Matplotlib; the figure is included and is not needed
to run the verification suite.

![Finite-rate diagnostics](glass_numerics/finite_swap_diagnostics.svg)

The right panel's dotted line is a thermodynamic upper bound and is not a
finite-N bound. The left panel's fixed-N dilute plateau is also distinct from
the bulk c^-2 asymptotic.

## Prior work and remaining questions

The comparator and empty-set duality have established antecedents. Relevant
primary sources include [Hartarsky, Martinelli and Toninelli](https://arxiv.org/abs/2006.01426),
[Garrod, Tribe and Zaboronski](https://doi.org/10.1007/s00023-019-00877-1),
[Filmus and Mossel](https://arxiv.org/abs/1507.02713), and
[Kipnis and Varadhan](https://www.numdam.org/article/AST_1985__132__65_0.pdf).
[Gutiérrez, Garrahan and Jack's swap-East paper](https://arxiv.org/abs/1901.07797)
uses swaps of softness variables, whereas the present generator exchanges
excitations. A targeted literature comparison cannot establish priority.

The next mathematical questions are a sharp joint limit with c tending to
zero and epsilon growing, and the very weak exchange regime epsilon much
smaller than c. The necessary bulk rate scale epsilon=Omega(1/c) for a count
IAT of order 1/c follows from our lower bound; a matching sufficient scale
is not proved here. The physical molecular-glass problem remains outside
the assumptions of this package.

[Exploration and review record](EXPLORATION_AND_REVIEW.md).
