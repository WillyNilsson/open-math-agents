# Independent audit of the cluster-start weak-swap extension

11 December 2026. Reviewer: the coordinating ChatGPT agent, independently of
the derivation agent. Project direction: Willy Nilsson.

## Result and scope

I independently checked the cluster-start definition, finite expectation,
covariance identity, local transition increments, four swap neighborhoods,
geometric moments, boundary argument and the final comparison constants in
`CLUSTER_START_WEAK_SWAP.md`. I also read the exact checker. The result is a
written arbitrary-size proof with exact finite and symbolic support. The
cluster-start theorem itself has not been translated to Lean.

The new conclusion is a thermodynamic liminf/limsup estimate at each fixed
density and swap rate. It does not assert existence of a thermodynamic limit,
an error uniform in density in the boundary passage, or the earlier finite
size threshold `Nc >= 4` for this new witness. For `0<c<=1/4` and
`epsilon>=c^2`, its order matches the earlier block lower bound.

## Definition and equilibrium calculation

The left boundary is excited, so the first physical site cannot be a marked
start: `sigma_1=eta_1(1-eta_0)=0`. For marked positions separated by distance
`d`, the number of unmarked intervals in the gap is `d(d-1)/2`. This verifies
the gap representation including both artificial endpoints. An interior
length-r segment without a marked start has an underlying bit word of
length r+1 containing no `01`, and hence consists of ones followed by zeros.
The boundary segment has only r random bits. These observations give the
stated exact mean with the separate boundary term.

Differentiating a finite Bernoulli product expectation gives
`Cov(K,F)=c(1-c) dE[F]/dc`. The convergent geometric sums give the stated
bulk covariance `(2c-1)/(c(1-c))`; its sign is negative below one half and
must be squared in the variational bound. The proof does so.

## Transition energies

For an allowed East birth, the left bit is one. The witness changes only
when the right bit is also one, so the local pattern is `101 -> 111`.
The change merges adjacent gaps and is `(U+1)(V+W)`. The pattern probability
is `c^2(1-c)` and the birth rate is c. Multiplying by the geometric second
moments yields exactly the displayed `e_A(c)`. This is the source of the
extra factor c compared with marking every excitation.

For an oriented exchange `10 -> 01`, I checked all four outside-bit cases.
The moves either translate a marker or create/remove a neighboring pair of
markers. In the `10` outside-bit case the extra forced one and zero give
`-(U+1)(W+1)`, including both offsets. In the other cases the stated
translation or gap-merger increments follow from the same triangular-gap
polynomial. The probability-weighted conditional second moments simplify
to `e_B(c)=2/(c(1-c))+4`. A reversible Dirichlet form counts the two
orientations with a factor one half; counting one orientation as here
therefore introduces no additional factor two.

## Boundary control and a repaired proof obligation

The first version only discussed fourth moments of nearby gaps. Since the
squared jump can have degree four, that was insufficient for the proposed
Cauchy–Schwarz uniform-integrability step. The final proof explicitly
establishes uniform distance moments through degree eight, using the
polynomial-times-geometric probability of a word without a cluster start.
This gives a uniform second moment for the squared jump and makes the
boundary-hit term vanish. Reservoir/end contributions are bounded at each
fixed density. Coupling to the infinite product sequence and then Cesaro
averaging yields the two stated bulk energy densities. The repaired step
is valid without interchanging the density and volume limits.

## Constants and comparison

For `c<=1/4`, the bounds `e_A<=512c/27`, `e_B<=11/(3c)` and
`(1-c)^3/(1-2c)^2<=4` imply the bulk gap upper bound
`(2048/27)c^4+(44/3)epsilon c^2`. At `epsilon>=c^2`, this is at most
`128 epsilon c^2`. The same variational quotient gives the reciprocal
lower bound for the count correlation time. For all `epsilon>=c^2`, combine
these estimates with the earlier block lower bound and the exact rapid
count comparison. This yields the min/max crossover with constants 128
and 9216. The displayed stronger constants for `epsilon<=1` follow from
the earlier graph comparison. I found no reversal of a gap/IAT inequality.

## Checker review

The checker enumerates the actual finite Bernoulli configurations and
generator transitions. It compares the closed witness increments to direct
witness evaluation, checks exact rational expectation/covariance/energies,
and separately solves finite full-model Poisson equations to check the
variational inequality. Its symbolic part derives the geometric moments
and simplified energy coefficients. The 4,096 birth and 3,076 exchange
comparisons are totals over four tested densities, not claims about that
many distinct bit configurations. Finite tests support the proof; they do
not replace the boundary argument or prove the thermodynamic estimates by
extrapolation.

Reviewed proof SHA-256:
`ccdc38226062b5c13b2fd86ec1d7f3510a5f0a46658ec9d4063d3962287c789b`.

Reviewed checker SHA-256:
`46a41f57095c8ea88d10c6aa4f0f50c051450feef682235595022a16cb03c53f`.

This is an independent pass by a second AI agent within the project, not
external peer review. Mathematical priority remains unestablished.
