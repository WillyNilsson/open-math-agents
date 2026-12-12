# Joint density–swap exploration and verification record

11 December 2026. Project direction: Willy Nilsson. Research, mathematical
proofs, formalization, code and writing: ChatGPT, GPT-6 Astra Pro.

## Question carried into this continuation

The preceding package established finite-rate relaxation, a fixed-density
uniform rapid-swap error of order epsilon^(-1/2), and a necessary swap scale
of order 1/c for a bulk count correlation time of order 1/c. It did not
supply the matching sufficient scale or a density-uniform error estimate.

The old gap comparison saturated at order c^2. Substituting it into the
corrector estimate retained a density loss. Taking a global exchange gap
would instead introduce a system-size dependence. Neither estimate resolved
the joint question directly.

## Exploratory change that succeeded

The relevant local length is 1/c. A block of that size has a probability
bounded away from zero of containing an excitation. Count averaging inside
a closed active block gives an explicit birth-death chain. The previous
harmonic pair and endpoint calculations extend to an arbitrary count
function and bound the count-to-exchange cross energy by (4n/3) times the
count energy.

This controls a block's internal relaxation at swap rates of order its
length. The two ground vectors, empty and product equilibrium, define a
coarse two-state site with nondegenerate vacancy probability. The resulting
heterogeneous empty-set comparison yields a constant coarse gap. Overlapping
neighboring block windows transfer it back to the full chain with a factor
of at most two.

The resulting theorem is gap >=c/288 at epsilon>=32/c, uniformly in N.
Combining it with the existing witnesses gives matching min/max laws and
closes the previously missing crossover order.

## Stronger consequence from a second calculation

The new block gap improves the corrector upper bound uniformly in density.
To find a matching lower bound, compute the exact East energy on row-zero
harmonic quadratic trial functions. Finite-range separation profiles lead
to a half-line operator with bulk mass 2c and an endpoint correction.
Its explicit Green value is 1/[1-c+sqrt(c^2+4c epsilon)].

Restricting the full resolvent variational problem to these trials gives
the lower bound without assuming that East preserves the quadratic space.
The upper and lower bounds show that the worst-size relative error has
order (c epsilon)^(-1/2), with universal constants. The exact convergence
criterion is c epsilon -> infinity.

A separate reservoir deletion comparison extends the earlier fixed-size
dilute plateau to an all-density bound. The earlier dilute limit then
establishes the exact supremum over density; no monotonicity assumption is
needed.

## Mathematical review and exact code review

The author derivation, root review and separate mathematical reviewer
checked the same theorem independently within this AI-assisted workflow.
The reviews checked canonical path factors, count-gradient boundaries,
conditional covariance constants, the active-block cross inequality,
reservoir routing, heterogeneous coarse rows, internal block-complement
sectors, overlap counting, remainder blocks and small N.

The sharp-error review independently derived the quadratic East energy,
checked the half-line endpoint Green function, and examined the bounded-
subsequence proof of the necessary-and-sufficient criterion. The statement
concerns the supremum over sizes. It does not assert necessity along every
individual chosen finite-size sequence.

The separate code review distinguishes exact matrix certificates from
finite test examples. The count cross-matrix check certifies every count
vector for each tested finite matrix. The quadratic-energy group supplies
12 explicit examples; the general identity is proved in the manuscript.
The reservoir and full-model Poisson solves are constructed independently
from the closed-form comparison formulas.

These are internal AI-assisted audits. They are not independent human peer
review, external acceptance or a priority determination.

## Lean work completed in parallel

Three modules formalize concrete supporting statements, including actual
operators and boundary equations. Two compiler-repair rounds corrected real
division noncomputability, algebraic normalization and proof-tactic API
usage. The mathematical statements were not weakened to make compilation
pass. The final build and exhaustive axiom audit verified all 33 declarations.

The artifact was downloaded, its archive digest checked, and its source
hashes matched locally. The printed dependencies contain only the standard
Lean axioms. The full graph, probabilistic and limiting bridges remain
explicitly outside the formalized scope.

## Research boundaries and next priorities

The model crossover and uniform relative-error questions now have complete
written proofs under their stated hypotheses. The regime epsilon much
smaller than c still lacks matching general bounds. Exact crossover
prefactors and a scaling function are also open in this package.

The next formal work should connect the actual reversible generator to the
empty-set basis and prove the Poisson/IAT identification. Those bridges
would expand coverage more substantially than additional isolated algebra.
The block and resolvent arguments can then be formalized on that foundation.

The proofs do not establish a mechanism for molecular glass formation.
Established comparison, coarse-graining and exclusion methods are cited in
the manuscripts, and a broader priority assessment is still required before
claiming the model theorems as novel contributions.
