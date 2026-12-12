> Historical record of the preceding finite-rate stage. The joint crossover
> and density-uniform error questions listed here are resolved in the written
> proofs of [the current continuation](JOINT_EXPLORATION_AND_REVIEW.md).

# Exploration, review and provenance

11 December 2026. Project direction: Willy Nilsson. Research, mathematical
derivation, executable verification and writing: ChatGPT, GPT-6 Astra Pro.

## Starting point and the question closed here

The preceding package proved an exact count correlation integral in the
infinite-swap limit at every fixed finite length. It did not control finite
exchange rates uniformly as the length increased. Its generic fast-slow
estimate involved the smallest exchange eigenvalue, which decays with length.

This continuation tested three routes concurrently: a local comparison for
the full spectral gap, a slow empty-region observable, and a corrector for
the exact rapid-swap Poisson solution. The three routes produced compatible
proofs and are combined in the README.

The inherited source is the `glass` folder at commit
`46c72bcf7a69566645043aab883df79c6f98d746` of
`WillyNilsson/open-math-agents`. The earlier code was reproduced by GitHub
Actions at commit `21227c20c6bd4980d3a37aaf593e922f56bfd089`, run
`48806222472`. The copied fast-limit note and verifier are retained as an
explicit dependency. The original source archive for the wider landmark
exploration had SHA-256
`68cb854dbd9f3cfa557091ef03ba697334a55e500b19b6f8c207519e3836fd1c`.

## Results promoted after the checks

1. The two-site East-plus-swap operator has an exactly computable rank-two
   positive spectrum. Comparing with the established normalized
   coalescing-and-branching simple exclusion process yields a complete
   arbitrary-graph argument after adding a reservoir.
2. Empty-set indicators form a complete centered basis. A weighted row bound
   gives a size-independent spectral gap without assuming an exact spectrum.
   A cylinder-function argument extends the product-equilibrium bound to
   connected bounded-degree infinite graphs.
3. Counting every empty contiguous interval produces exact finite-size
   moments and transition energies. This proves an opposing density bound
   and combines with the comparison to determine the c^-2 relaxation power
   at every fixed positive exchange rate in large systems.
4. The fixed-size dilute limit reduces to a killed one-particle walk. Its
   exact formula explains the numerical small-volume plateau.
5. The residual of the earlier count Poisson solution separates into
   harmonic quadratic and endpoint linear pieces on each fixed-count
   sector. A local flow controls the quadratic resolvent uniformly in
   length. A separate half-line variational calculation proves a matching
   square-root lower obstruction.

## Checks and review boundaries

The main agent read all three mathematical notes and their verification
code. Two separate AI-assisted reviews checked the uniform-gap argument and
the corrector argument. Their records are included in the relevant folders.
These are internal mathematical cross-checks, not external human peer review.

The graph verifier checks local identities symbolically, then checks the
complete generator and centered basis on 20 exact graph/parameter cases.
The empty-interval verifier checks 64 exact rational configuration cases and
18 exact killed-walk cases. The corrector verifier checks exact graph
identities through N=10, 12 slice-enumeration models, 254 local flow
constructions through N=32, 10 small full-generator Poisson comparisons,
and the half-line Green identities. Larger resolvents and full-generator
calculations are separately labeled floating diagnostics.

The large full-generator exploration contains 30 cases through N=18. It
records eigenpair, stationary-vector and Poisson residuals. A small residual
does not prove that a Ritz eigenvalue is the lowest positive eigenvalue; the
written variational and comparison proofs supply the all-size conclusions.

All code and output hashes are retained by the local runner and by the
GitHub workflow. The successful CI receipt under `verification/` identifies
the exact tested commit and artifact. A clean run tests reproducibility of
the calculations, not novelty or the logical correctness of every written
step. No Lean certificate is claimed for this continuation.

## Approaches not promoted to claims

A guessed exact spectrum suggested by small comparator matrices was not
needed and is not asserted. The complete proof uses the weighted row bound.

The global N^-2 exchange gap gives an unnecessarily restrictive rapid-swap
condition. The local pair-space flow removes that loss for the count
correlation integral; it has not been extended here to arbitrary observables
or the full finite-time configuration process.

Finite-N, small-c eigenvalues were not used to fit a thermodynamic exponent.
The exact killed-walk limit shows why such a fit could be misleading.

For epsilon much smaller than c, the empty-interval witness has an East
energy term that prevents a sharp epsilon dependence. A possible next
exploration is to count cluster boundaries and cancel rapid facilitated
birth/death excursions. No bound from that idea has been proved in this
package.

For the simultaneous c-to-zero and epsilon-to-infinity limit, the bulk
lower bound makes epsilon of order at least 1/c necessary for an O(1/c)
count correlation integral. The current upper bounds do not prove that
scale sufficient. This remains a concrete mathematical target.

## Prior work and publication scope

The comparator rates, empty-set duality, reversible resolvent methods and
harmonic decompositions on a fixed-count slice have prior literature. The
individual notes link the primary papers used in the comparison. A focused
search for East models with diffusion, exclusion and rapid stirring did not
establish mathematical priority for this synthesis. The familiar 2019
swap-East paper exchanges softness variables, which is a different generator
from the excitation exchanges studied here.

The authorized publication is a research package on GitHub with its exact
assumptions, proofs, limitations and reproducibility workflow. It is not
being labeled a solution of PC-911 or a molecular-liquid glass mechanism.
No acceptance by Physics Commons or by a journal is asserted.
