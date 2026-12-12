# Independent review of the joint-crossover exact checker

11 December 2026. Reviewer: the separate weighted-row formalization agent,
ChatGPT. File reviewed: `verify_joint_crossover.py`, including its complete
source and the existing result JSON. No new expensive run was performed.

**Finding:** no substantive implementation issue found. The checks are
meaningful exact validation of the stated finite constructions. They remain
finite certificates supporting the arbitrary-size written proofs.

## Generators, conditional measures and inverse conventions

The checker constructs the original transition generators directly from
binary configurations. It uses exact SymPy rational input and retains
rational arithmetic. The closed-block runs remove the reservoir and
condition product measure on a nonempty configuration. Their transitions
cannot remove the last particle, so every target belongs to that state
space.

The count lift U, slice averaging operator, and conditional projection are
constructed independently of the claimed birth/death formulas. The checker
compares the actual compression with the expected rates exactly.

For each fixed-count slice, adding its uniform constant projector to the
exchange Laplacian makes it invertible. Every residual column is explicitly
checked to have zero slice sum. The resulting inverse therefore computes
the desired exchange pseudoinverse on those residuals, with no division
through the exchange kernel.

## Scope of the five groups

1. **Closed-block cross inequality: ten exact cases.** Sizes n=2,...,6
   and two rational densities. This checks an inequality of quadratic
   forms for every count vector at each tested size and density, not only
   a single chosen observable. The comparison matrix is symmetric and
   annihilates constants. After fixing the first count value to zero,
   every leading principal minor is positive; Sylvester's criterion gives
   positive definiteness on that complement. This is a valid exact PSD
   certificate for the finite cross comparison.

2. **Symbolic identities.** The checker verifies the interior and boundary
   count-gradient row formulas, the heterogeneous cut-row identity, and
   both half-line geometric resolvent equations. These are algebraic
   identities on their stated nonzero-denominator domains. The general
   inequalities and limiting arguments remain in the written proofs.

3. **Quadratic East energy: twelve exact examples.** For n=4,...,7, the
   checker projects one explicit pair-coefficient vector onto the harmonic
   row-zero space, then evaluates its full configuration energy at three
   densities, including c=3/4 where the adjacency coefficient is negative.
   All resulting test energies are nonzero. These are twelve meaningful
   examples, rather than a computational verification of the identity for
   every pair coefficient. The manuscript's conditional-variance argument
   supplies the all-coefficient proof.

4. **Reservoir and all-rate estimates: thirty-six reservoir cases.**
   Sizes n=1,...,6, two densities and three exchange rates. The proposed
   linear observable is checked against the actual reservoir-plus-swap
   Poisson operator and its exact count quadratic form. Thirty cases
   through n=5 additionally solve the full East-plus-swap Poisson system
   independently and compare both the reservoir envelope and the all-rate
   correction bound. The stationary rank-one augmentation correctly
   removes the constant kernel.

5. **Heterogeneous empty-set comparison: three exact systems.** The
   checker constructs conditional edge resampling directly on two, three
   and four coarse sites with distinct vacancy probabilities. It checks
   detailed balance, centered basis expectations, the complete generator
   intertwining identity and every weighted dual row. Squared rational
   vacancy probabilities make all square-root weights rational as well.
   Completeness of the centered basis is established analytically in the
   manuscript, rather than inferred from these three examples.

The output status is written only after all check functions return without
an assertion failure. It does not load a predeclared success file or infer
a theorem from fitted floating eigenvalues. The source correctly labels
its role as finite rational/symbolic verification rather than a formal
proof-assistant certificate or a molecular-glass result.
