# Full-model Lean completion and two protected-marker advances

12 December 2026. Project direction: Willy Nilsson. Mathematical research,
proofs, formalization, verification code and writing: ChatGPT, GPT-6 Astra Pro.

This continuation completes a connection that was missing from the previous
formal development: the actual full East-plus-exchange generator now leads
to a proved, finite, normalized correlation integral and explicit two-sided
bounds in Lean. In parallel, the written cluster-start argument gains a
uniform finite-size theorem, and a second protected-marker witness extends
the bulk crossover to a further range of weak exchange rates.

## 1. Three completed statements, with distinct verification scopes

Use N physical sites, Bernoulli(c) product equilibrium, a permanently
excited left boundary, facilitated heat-bath flips, and unconstrained
adjacent excitation exchanges at rate epsilon. The exchanges leave the
original flip rates unchanged. Let gamma_N be the spectral gap and let
tau_N be the equilibrium excitation-count covariance integrated over
nonnegative time and divided by Var(K)=Nc(1-c).

| Result | Parameter range | Verification scope |
|---|---|---|
| Actual full-model IAT bracket | N>=1, 0<c<1, epsilon>0 | End-to-end Lean generator-semigroup theorem |
| Matching finite gap and IAT orders | 0<c<=1/4, Nc>=4, epsilon>=c^2 | Complete written proof, separate AI-assisted reviews and exact checks |
| Additional matching bulk orders | Fixed 0<c<=1/4, epsilon>=c^3, N tending to infinity | Complete written liminf/limsup proof, separate AI-assisted review and exact checks |

The compiled full-model bracket is

\[
\boxed{\frac{N}{1+(N-1)c}\le\tau_N(c,\epsilon)
\le N+\frac{(N-1)(2N-1)}{6\epsilon}.}
\]

The finite crossover theorem is

\[
\boxed{\frac1{9216}\min(c,\epsilon c^2)\le\gamma_N
\le600\min(c,\epsilon c^2),}
\]

\[
\boxed{\frac1{600}\max\{c^{-1},(\epsilon c^2)^{-1}\}
\le\tau_N\le9216\max\{c^{-1},(\epsilon c^2)^{-1}\}.}
\]

The additional bulk theorem replaces the finite upper comparison constant
600 by 500000 and retains 9216, while replacing gamma_N and tau_N by
their corresponding liminf/limsup bounds. It holds for every fixed
epsilon>=c^3. It neither assumes existence of thermodynamic limits nor
provides a density-uniform finite-size threshold in c^3<=epsilon<c^2.

These constants determine matching powers and the crossover at epsilon
of order 1/c. They are conservative bounds rather than exact prefactors.
The count integral and reciprocal gap remain distinct observables; the
proofs use tau_N<=1/gamma_N without equating them.

## 2. What the Lean completion adds

The previous snapshot had 183 public theorem/lemma declarations in sixteen
modules. It completed actual correlation formulas for the averaged count
chain and the reservoir-plus-exchanges comparison process. This snapshot
adds 61 declarations in five modules, bringing the exhaustive scope to
244 declarations in twenty-one modules. Intermediate and generic lemmas
are included in that count.

The facilitated interior update is now defined on the actual binary state
space. Its heat-bath bilinear identity proves symmetry and nonnegative
energy under the actual product equilibrium. Adding those updates to the
reservoir model proves energy domination. A finite-dimensional operator
comparison then derives kernel and range inclusion, so the full model's
count Poisson equation has a solution. It is not supplied as an assumption.

The generic spectral construction produces a flow satisfying the original
generator equation. It proves integrability before evaluating the improper
integral, including the treatment of zero modes. This gives the full-model
upper comparison with the exact reservoir formula. The lower bound follows
from the variational principle and the exact count identities

\[
\operatorname{Var}(K)=Nc(1-c),\qquad
\mathcal E(K)=c(1-c)[1+(N-1)c].
\]

The final theorem's premises contain only the physical size, density and
positive exchange rate. A separate stochastic sample-path measure is not
constructed: the formal result uses the equilibrium generator-semigroup
definition of correlation. The written crossover estimates and the
infinite-volume passages are not included in the Lean theorem.

Clean CI already passed all 244 declarations at source commit
`17c5dac98ba4c710f0b5233f829aee26108788b1`,
[run 48912010599](https://github.com/WillyNilsson/open-math-agents/actions/runs/48912010599).
The final integrated source, including the new checkers, is identified in
the [current verification receipt](verification/FULL_EAST_ACTIONS_RECEIPT.md).
The allowed axioms are only `propext`, `Classical.choice` and `Quot.sound`.
There are no admitted target proofs or additional project axioms.

[Formal statement map](lean/FULL_EAST_IAT_SCOPE.md) and
[independent model review](reviews/INDEPENDENT_FULL_EAST_REVIEW.md).

## 3. Closing the finite-size boundary gap

The first protected witness counts intervals without an occupied-cluster
start. The earlier argument controlled its energy density after taking
volume to infinity at fixed c. This continuation evaluates the finite
expectation and covariance, retains the suppressed left-boundary mark,
and bounds the actual finite jumps at both exchange endpoints.

For 0<c<=1/4 and Nc>=4, the resulting estimates are

\[
-\operatorname{Cov}(K,F_N)\ge\frac{N}{3c},\quad
\mathcal E_A(F_N)\le32Nc+\frac{32}{3},\quad
\mathcal E_B(F_N)\le\frac{32N}{c}.
\]

They give, for every epsilon>=0,

\[
\tau_N\ge\frac1{312c^4+288\epsilon c^2},\qquad
\gamma_N\le312c^4+288\epsilon c^2.
\]

When epsilon>=c^2, the denominator is at most 600 epsilon c^2. The
actual count-observable bound gives the other, 1/c, scale. Combining these
with the earlier all-size block comparison yields the finite theorem.

The boundary review found an off-by-one issue in the all-one-prefix
birth geometry. Its actual left length is i+1, requiring U+2 in the
moment estimate. This was corrected before the successful finite check.
The exact checker includes all 17,908 tested all-one-prefix births.

The full finite checker covers 48 rational-density cases, 296,960 enabled
births and 261,121 oriented exchanges before density evaluation. It also
checks twenty covariance cases through N=256, three witness quotients at
N=16 and c=1/4, and exact symbolic certificates for the finite constants.
Those witness quotients are distinct from the earlier exact full-generator
Poisson solves.

[Complete finite proof](weak_swap/FINITE_CLUSTER_START_CROSSOVER.md),
[root audit](reviews/ROOT_FINITE_SIZE_AUDIT.md), and
[separate review](reviews/INDEPENDENT_FINITE_CLUSTER_REVIEW.md).

## 4. The exploratory route to the second witness

A bounded local screen explored recursive elimination of short gaps at
cutoffs one through seven. Across 44,633 exact local configurations, the
first numbers of existing excitations that could change the marker were
2, 3, 3, 4, 4, 4, 4. This isolated cutoff two as a manageable candidate
whose actual gap statistics could be computed. The screen does not prove
a relaxation exponent for arbitrary cutoff.

For the second marker,

\[
a_1(i)=\eta_i(1-\eta_{i-1}),\qquad
a_2(i)=a_1(i)[1-a_1(i-2)],
\]

ordinary cluster-start gaps form a renewal process. If p=c(1-c), the
retained gap has the representation S=2R+B, where R is a geometric count
of discarded distance-two gaps and B is an ordinary gap conditioned to
exceed two. This yields the exact mean interval witness per site,

\[
f(c)=\frac1p-2+\frac{2p}{1-p}.
\]

The associated count covariance density has magnitude at least 1/(2c).
The proof separately controls the two possible birth edits, including
simultaneous edits, and the two exchange cases according to whether the
moving excitation is initially retained. A future 001 block supplies an
unchanged right marker independent of the backward gap variables. This
controls the long-gap contribution that a rare-pattern count alone misses.

The resulting energy-density bounds are 410c^2 for facilitated flips and
110000/c for unit-rate exchanges. Uniform eighth moments at each fixed
density justify the physical boundary passage. Locally uniform geometric
tails justify differentiation of the interval probabilities. Therefore,

\[
\liminf_N\tau_N\ge\frac1{1640c^5+440000\epsilon c^2},\qquad
\limsup_N\gamma_N\le1640c^5+440000\epsilon c^2.
\]

The variational quotient is applied only once N is sufficiently large.
At N=1,2 this particular witness is constant; the nonzero covariance-density
limit and finite irreducibility supply positive energy for the bulk passage.
For epsilon>=c^3 the last denominator is at most 441640 epsilon c^2,
which gives the stated rounded constant 500000.

The exact checker verifies 8,704 births, 7,328 exchanges in the two cases,
the symbolic moment inequalities, and an independent eight-state word
automaton for f(c). The separate semantic review checks the conditional
independence and limiting arguments that finite enumeration cannot certify.

[Complete bulk proof](weak_swap/CUTOFF_TWO_BULK_CROSSOVER.md),
[independent review](reviews/INDEPENDENT_CUTOFF_TWO_REVIEW.md), and
[exploratory record](weak_swap/SHORT_GAP_PRUNING_EXPLORATION.md).

## 5. Prior work and the next concrete tasks

The gap-pruning construction is established East-model methodology.
Chleboun, Faggionato and Martinelli's
[2014 paper](https://arxiv.org/abs/1212.2399v2), Section 5.2.2, equations
(5.12)-(5.13) and Remark 5.6, contains the increasing-gap elimination
algorithm. The marker levels above agree with its first stages after
reversing the zero/one convention. This package credits that construction.
The present calculation concerns interval observables and both flip and
excitation-exchange energies; the targeted comparison does not establish
priority for those combined bounds. The
[literature note](LITERATURE_SCOPE_2026-12-12.md) records the primary sources
and distinguishes excitation swaps from earlier softness-swap models.

The next formal target is concrete: restrict the full-model variational
principle to functions of the count, identify their form with the already
formalized binomial chain, and strengthen the actual-model lower bound to
`[1-(1-c)^N]/c`. That stronger bridge is not yet a checked theorem. The same
finite-dimensional variational penalty may then prove the fast-exchange
IAT limit directly, without first proving convergence of every flow.

For the analytic work, the most immediate gap is a density-uniform finite
boundary bound for the second witness. Further protected levels are a
separate possible route to epsilon<c^3; their local rarity must still be
converted into covariance and actual energy estimates. Exact constants,
the full crossover formalization and molecular-liquid implications remain
outside the completed results.

The research and evidence are submitted through
[GitHub PR #1](https://github.com/WillyNilsson/open-math-agents/pull/1).
The reviews recorded here are separate AI-assisted passes within this
project. They are not external peer review or scientific acceptance.
These kinetic-model results do not complete the molecular glass-transition
landmark PC-911.
