# Collective response bound for finite quadratic fermions

## Checked physical statement

For every finite number of qubits `n`, every Hermitian complex one-particle
matrix `h`, every time `t`, every source site `i`, and every positive
semidefinite density matrix `rho` on the full qubit Fock space with
`trace rho = 1`, the checked theorem proves

\[
\sum_{j=1}^n \operatorname{Re}\operatorname{Tr}
  \bigl(\sqrt\rho\,D_{ij}^\dagger\sqrt\rho\,D_{ij}\bigr)\le16,
\qquad
D_{ij}=[e^{itH}Z_i e^{-itH},Z_j],\quad H=d\Gamma(h).
\]

The square root is Mathlib's canonical positive `CFC.sqrt`. Rank-deficient
states are included. The state need not be Gibbs, Gaussian, stationary, or
commute with `H`. The matrix `h` may contain complex hopping and diagonal
terms; no spatial locality assumption is used. Pairing terms are not part
of this number-conserving Hamiltonian definition.

The main declaration is
`PC3084.CollectiveDensity.quadratic_density_all_targets_bound_sixteen`.
`quadratic_density_average_bound_sixteen` gives the mean bound `16/n`.
`densityResponse_le_sixteen_transition_probability` also proves the pair-resolved
estimate `C_ij <= 16 * |(exp(-i*t*h))_ij|^2`.

## What is actually derived

`DensityCAR.lean` uses the existing explicit Jordan-Wigner matrices, not an
abstract assumed final response inequality. Their CAR imply that a normalized
linear combination of annihilation operators is a contraction. The proof
then derives the density commutator identity and its norm bound, followed by
the collective squared-norm bound.

`DensityDynamics.lean` proves that `2*c_j^dagger*c_j - 1` is the actual
on-site Pauli-Z operator for the frozen convention. It proves Hermiticity of
`dGamma(h)`, preservation of products and adjoints under the real-time
evolution, and the normalization of each row of the actual one-particle
matrix exponential. Consequently the final norm theorem concerns the
concrete spin/Fock matrices and their actual Heisenberg dynamics.

`CollectiveDensity.lean` combines that result with `TraceBound.lean`, whose
general finite-matrix estimate bounds the half-density expression by the
squared Euclidean operator norm. The positive density-matrix square root is
connected explicitly to the trace-one normalization.

`QuadratureStrengthening.lean` improves the initial sufficient constant 64
to 16. For a normalized fermion mode `a`, the density factors as
`2*a^dagger*a - 1 = (a+a^dagger)*(a-a^dagger)`. Both quadratures have norm
one. Their commutators with `Z_j` have norm exactly `2*|U_ij|`, so the
Leibniz identity gives `||D_ij|| <= 4*|U_ij|`. Summing the squared bound uses
the proved normalization of the actual unitary propagator row. This avoids
assuming a two-mode spectral formula for the commutator.

## Scope and limitation

This establishes a dimension-independent bound for the selected local
Pauli-Z density probes, at every time. It does not bound an average over
arbitrary local spin probes, and does not establish a general interacting
scrambling bound. The coefficient 16 is proved, but the result does not claim
that it is optimal over all states and finite sizes. The stronger pairwise
identity `||D_ij||^2 = 16*p_ij*(1-p_ij)` is not needed or claimed here.
Pairing/Bogoliubov dynamics are a possible separate extension and are not
included in these physical evolution statements.

## Reproducibility

First rebuild the frozen public prerequisites with `PC3084Extension/verify_all.py`.
Then run, with paths to the same compatible Lean 4.35.0/mathlib installation:

```bash
python3 verify_collective_density.py \
  --lean-binary /path/to/lean \
  --dependency-root /path/to/project/.lake/packages \
  --extension-root /path/to/pinned-package/PC3084Extension \
  --support-root /path/to/pinned-package/PC3084Lean
```

The source roots, public build directory, and location of `TraceBound.lean`
are configurable with command-line options. The runner checks frozen public
source hashes, compiles all five extension sources into a fresh dedicated
output directory, and audits every named theorem/lemma. It imports no gated
official task definitions. The generated receipt contains source, output,
log, runner, and prerequisite hashes.

The completed audit verifies all 57 named declarations: 48 in the four
collective-density modules and 9 in `TraceBound`. All use only `propext`, `Classical.choice`, and
`Quot.sound`; all compiler processes exited 0. No frozen original source or
the earlier `UniformTemperature` module was modified. The verification receipt was generated before public publication.
