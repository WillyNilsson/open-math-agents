# Independent internal review: interacting witness and response stability

**11 December 2026. Verdict:** no mathematical or formal-statement gap found
in the three reviewed source files. The scope below matches the actual Lean
statements. This is a separate internal source review, not external acceptance
or a literature-priority determination.

## Sources and verification record

I read `rank_formal/QuenchAlgebra.lean`, `InteractingWitness.lean`, and
`ResponseStability.lean` in full. I also checked the actual definitions of
`timeEvolution`, `halfGibbs`, `partition`, `sourceDensityResponse`,
`rotatedSource`, and the imported arbitrary-state quadratic response theorem
in the unchanged public prerequisites.

The recorded fresh build passes all three modules and audits all 63 named
declarations. I compared the current source bytes with the receipt hashes;
they match. The receipt reports zero warnings, no missing audit entries and
no axioms outside `propext`, `Classical.choice`, and `Quot.sound`. I inspected
the portable runner and its dependency/output handling. I did not repeat the
already successful compilation as part of this source review.

Reviewed SHA-256 values:

- `QuenchAlgebra.lean`: `4d2ff476031d921fd8ce838e61c97b1b756e760e5de6f79c1f9875fbe36d0e38`
- `InteractingWitness.lean`: `aacb25d010461c8b6d22f91c8885893dbee736c4b6b32ca83d38f8f42dea1c20`
- `ResponseStability.lean`: `941b1eaa2695535e45e2742e23592c7bfbc65b3d756bd9ed39835422f52cb010`

## Dynamical and thermal bridge

`timeEvolution` is the actual matrix-exponential expression
`exp(itH) A exp(-itH)`. The involution exponential is derived using the two
projector channels and exponential intertwining. The quarter-turn theorem
therefore proves the actual evolution to `-X⊗…⊗X`; the minus sign is handled
in the commutator calculation.

The Hamiltonian is explicitly `i A Z_i`; Hermiticity, involution and operator
norm one are proved. At six modes and the last site it is the literal Pauli
string `X⊗X⊗X⊗X⊗X⊗Y`, with separately proved fermion-parity preservation.

The density is initially constructed from the Hermitian half-Gibbs factor.
`gibbsDensity_eq_exp` identifies it with the normalized full exponential;
positivity and complex unit trace are established for every `T > 0`.
`density_response_unitary` uses Mathlib's canonical positive square root.
Each response commutator is twice a unitary that commutes with the actual
interacting Gibbs state, which proves the exact value four per target.
There is no substituted infinite-temperature or comparison-Hamiltonian
state. The same interacting density is used when applying the universal
quadratic budget.

## Normalization and stability

The target observables are on-site Pauli Z matrices of operator norm one.
The collective response is a sum, with no division by the number of sites:
it equals `4N`, hence 24 at six modes. The comparison budget is the already
formalized constant 16. The sharper written four-mode budget 12 is not
imported or assumed.

`regularized_eq_hsSq` identifies the response with a Hilbert–Schmidt norm
square through two fourth-root density factors. This works for singular
density matrices and introduces no inverse. The response vector is linear
in the source, so the reverse triangle inequality gives

$$|\sqrt{S_\rho(X)}-\sqrt{S_\rho(Y)}|
  \le 2\sqrt{|J|}\,\|X-Y\|.$$

The hypotheses explicitly require a positive semidefinite unit-trace
density and operator-norm-contractive targets. The targets need not be
Hermitian. The constant depends on the number of targets `|J|`, while being
independent of the matrix/Hilbert-space dimension for a fixed target count.
The distance theorem requires a nonempty target family; the class-infimum
version also requires a nonempty comparison class. These conditions avoid
degenerate denominator and empty-infimum interpretations.

## Exact separation claim and limits

The six-mode theorem establishes the operator-norm distance

$$\|X-Y\|\ge\frac{\sqrt{24}-4}{2\sqrt6}
  \approx0.1835034191$$

for every orthogonally rotated normalized Majorana bilinear `Y`, in any
distinct source coordinate pair. The earlier dynamical theorem identifies
constant quadratic evolutions of local densities with such bilinears.
Thus the quadratic density-orbit interpretation is justified.

This does not quantify distance from arbitrary linear combinations of
quadratic observables. It does not impose a two-body or fixed spatial-range
condition on the interacting Hamiltonian. The example is a finite six-body
Pauli interaction; the formal result does not replace the earlier written
four-mode/quartic example or formalize its sharper rank-dependent budget.
Positive-temperature Gibbs states, fixed density targets and the stated
source orbit are the checked physical scope. The source and README preserve
these distinctions.

**Reviewer:** a separate ChatGPT agent; project direction by Willy Nilsson.
