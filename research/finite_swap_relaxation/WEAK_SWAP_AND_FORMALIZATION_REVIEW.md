# Weak-swap extension and completed finite-model Lean proofs

11 December 2026. Project direction: Willy Nilsson. Mathematical research,
formalization, code, review and writing: ChatGPT, GPT-6 Astra Pro.

## What this continuation completed

The preceding package established the joint density-swap crossover and
sharp rapid-swap error by written proofs. Its Lean project contained 33
supporting declarations, leaving the connection between Poisson algebra
and actual correlation integrals outside the formalization.

This continuation advances both fronts. A cluster-start witness extends
the matching bulk gap and count-correlation orders from `epsilon>=c` down
to `epsilon>=c^2`. Separately, the formalization now contains complete
generator-semigroup correlation proofs for the finite averaged count chain
and the full binary reservoir-plus-swaps process. There are 183 public
theorem/lemma declarations in 16 Lean modules. All compiled and passed an
exhaustive standard-axiom audit locally before submission to clean CI.

The source and proof statements distinguish these achievements. The new
weak-swap theorem is a written thermodynamic estimate, while the two exact
finite-model integral formulas are formalized. Neither implies a solution
of molecular glass physics, and mathematical priority is unestablished.

## 1. Exploration that changed the weak-swap bound

The earlier empty-interval witness marks every excitation. At very small
swap rates, ordinary enabled East flips contribute enough energy to make
that witness's lower bound on relaxation too weak. The exploratory question
was whether a useful observable could ignore most of those flips while
remaining correlated with the total excitation count.

Marking occupied-cluster starts does this. Define

\[
\sigma_i=\eta_i(1-\eta_{i-1}),\qquad
F_N=\sum_{1\le a\le b\le N}
\mathbf1\{\sigma_a=\cdots=\sigma_b=0\}.
\]

The fixed excited boundary gives `sigma_1=0`. An allowed East flip leaves
the cluster-start set unchanged unless it joins or splits a `101` bridge.
That local restriction reduces the East energy by an additional factor of
the equilibrium density. The interval count retains a large covariance
with the excitation count, so it remains a useful variational witness.

Writing `q=1-c`, the exact bulk limits are

\[
\frac{\operatorname{Cov}(K,F_N)}N\longrightarrow\frac{2c-1}{cq},
\]

\[
\frac{\mathcal E_{\rm East}(F_N)}N\longrightarrow
e_A(c)=\frac{c(q^2+q+2)(2-3cq)}{q^3},
\qquad
\frac{\mathcal E_{\rm unit\ swap}(F_N)}N\longrightarrow
e_B(c)=\frac2{cq}+4.
\]

Thus `e_A` is asymptotic to `8c`, while `e_B` is asymptotic to `2/c`.
Their balance occurs at swap rate of order `c^2`. The proof obtains these
formulas by exact geometric-gap moments, including all four exchange
neighborhoods. It does not infer a bulk coefficient from a numerical fit.

The variational argument gives, for fixed `0<c<1/2` and `epsilon>=0`,

\[
\liminf_N\tau_N\ge
\frac{(1-2c)^2}{c^3q^3[e_A(c)+\epsilon e_B(c)]}.
\]

Combining this with the preceding block and rapid-count comparisons proves,
for every fixed `0<c<=1/4` and `epsilon>=c^2`,

\[
\frac{\min(c,\epsilon c^2)}{9216}
\le\liminf_N\gamma_N\le\limsup_N\gamma_N
\le128\min(c,\epsilon c^2),
\]

\[
\frac{\max\{c^{-1},(\epsilon c^2)^{-1}\}}{128}
\le\liminf_N\tau_N\le\limsup_N\tau_N
\le9216\max\{c^{-1},(\epsilon c^2)^{-1}\}.
\]

For `c^2<=epsilon<=1`, the lower gap and upper correlation-time constants
improve to `1/12` and `12`. The estimates do not require existence of a
thermodynamic limit. They take volume to infinity at each fixed density and
rate; the new proof does not give the old finite-size threshold `Nc>=4` in
the added region. Rates `epsilon=c^a` with `1<a<=2` are now covered in this
bulk sense. For example, `epsilon=c^2` gives count time of order `c^-4`.

### A proof obligation that review repaired

The squared local jump can be a polynomial of degree four in nearby gap
lengths. A first boundary sketch mentioned only fourth moments, which did
not justify its proposed Cauchy-Schwarz step. The final proof establishes
uniform moments through degree eight, using polynomial-times-geometric
tails for words without a cluster start. This controls the squared-jump
contribution on boundary-hit events. The argument is uniform in the site
location at fixed density, and makes no density-uniform boundary-error
claim. The coordinating agent independently checked the repaired passage.

The exact checker constructs the finite witness and physical transitions.
It checks 32 finite expectation/covariance/energy cases through eight sites,
4,096 birth increments and 3,076 exchange increments across four rational
densities, 24 independent full-model Poisson comparisons, and the symbolic
bulk moment algebra. The finite tests support the written proof; the
boundary passage remains an analytic argument.

[Complete proof](weak_swap/CLUSTER_START_WEAK_SWAP.md),
[exact checker](weak_swap/verify_cluster_start_witness.py),
[retained results](weak_swap/cluster_start_results.json), and
[independent audit](reviews/ROOT_WEAK_SWAP_AUDIT.md).

## 2. From Poisson identities to actual time integrals

The main formalization difficulty was the constant mode of a reversible
generator. Minus the generator is positive semidefinite and singular. An
unrestricted inverse would be invalid. The new general theorem instead
starts from an actual proved equation `Hu=f`.

The flow is constructed using the spectral theorem of that actual operator
H. Lean verifies its initial identity, semigroup law and derivative `-H`.
In each eigenmode, `f_i=lambda_i u_i`. A zero eigenvalue therefore has zero
observable coefficient. Positive modes have integrable exponentially
decaying correlations, and finite summation gives the genuine integral

\[
\int_0^\infty\langle f,e^{-tH}f\rangle\,dt=\langle f,u\rangle.
\]

Integrability is a separate theorem. The integral is Lean/mathlib's actual
measure-theoretic integral on `(0,infinity)`, not a name assigned to the
Poisson pairing. Another module proves uniqueness of every globally
differentiable solution of the same operator ODE by scalar integrating
factors in its eigenvector coordinates.

The weighted bridge explicitly constructs multiplication by `sqrt(pi)` and
its inverse. It proves preservation of the equilibrium pairing, symmetry
from reversibility, positivity from the actual Dirichlet form, and transfer
of the Poisson equation. Each concrete model then proves and supplies its
own equilibrium and generator facts.

## 3. Two completed finite-model theorems

For the averaged count chain, the rates on `0,...,N` are
`b_k=c(N-k)(k+1)/N` and `d_k=(1-c)k^2/N`. Lean proves the binomial weights,
detailed balance, stationarity, mean and variance, and the actual harmonic
Poisson identity. It evaluates the harmonic pairing using derived Stein
and reciprocal-moment identities. Its original-coordinate flow is proved
to solve the specified finite generator equation. The resulting theorem is

\[
\tau_N^{\rm count}=\frac{1-(1-c)^N}{c},\qquad N\ge1,\quad0<c<1.
\]

For the reservoir process, the state space is every binary configuration
on `n=N+1` sites. Its actual left heat-bath reservoir and adjacent swap
transitions are defined before the observable. Lean derives product-law
reversibility and the exact sum-of-squares Dirichlet form, proves the
pointwise linear Poisson solution, computes its actual covariance, and
constructs the original-coordinate generator flow. It then proves

\[
\tau_n^{\rm res}=n+\frac{(n-1)(2n-1)}{6\epsilon},
\qquad n\ge1,\quad0<c<1,\quad\epsilon>0.
\]

Both final theorems have only physical size/density/rate premises. Desired
correlation values, reversibility, variance, positivity and Poisson
solutions are not supplied as unproved model assumptions. The independent
model review explicitly checked this distinction and the state spaces,
clocks, boundaries and normalization.

These are complete proofs in the equilibrium generator-semigroup
formulation. They do not construct an additional probability space of
sample paths. The count model's singular averaging limit from the original
full chain remains written. The reservoir model has no interior East
flips; its exact formula is not the full-model IAT at finite density. The
full-model upper envelope and density-supremum equality additionally use
the written comparison and dilute-limit attainment.

[Formal inventory and reproduction](lean/README.md),
[count-flow scope](lean/FINITE_COUNT_FLOW_SCOPE.md),
[reservoir-flow scope](lean/CONFIGURATION_SEMIGROUP_SCOPE.md),
[generic bridge review](reviews/INDEPENDENT_FORMAL_BRIDGE_REVIEW.md), and
[independent model review](reviews/INDEPENDENT_MODEL_FORMALIZATION_REVIEW.md).

## 4. Verification and publication discipline

Each new module compiled locally against Lean 4.35.0 and the pinned mathlib
revision. The combined import compiled. An exhaustive local audit queried
all 183 public theorem/lemma declarations and found only `propext`,
`Classical.choice` and `Quot.sound`. No unfinished proofs, custom axioms or
native decision shortcuts were introduced.

The seven-program workflow retains exact algebra separately from floating
diagnostics. Both clean GitHub workflows passed at commit
`6349163d5453a09a714df7876b2bf3222d2d56fd`: research run 48830125988 and
Lean/axiom-audit run 48830125343. Both artifacts were downloaded and their
archive digests checked. Every recorded checker/Lean source hash and
numerical log/result hash matched; all 183 axiom lists contain only the
three permitted standard axioms. The
[current receipt](verification/WEAK_SWAP_ACTIONS_RECEIPT.md) retains the
identifiers, hashes and evidence. Older receipts remain historical records
of their explicitly named commits. Internal reviews are separate AI-assisted
checks, not external peer review.

## 5. Next mathematical obstruction

When `epsilon` is much smaller than `c^2`, the East energy of the new witness
again dominates. Simply marking longer zero/one patterns does not establish
another power improvement: two nearby excitation seeds can still bridge
the pattern through low-cost flips. An additional hierarchy would need an
observable insensitive to those bridge events while retaining quantitative
covariance with the count. The current exploration does not prove such a
hierarchy.

The next formal targets are the actual full-East added-flip comparison,
the averaging limit to the count chain, and the block/thermodynamic proofs.
The generic reversible comparison and analytic integral modules now provide
reusable parts for that work. Exact crossover prefactors and scaling
functions also remain open in this package.
