# An exact interacting response outside the quadratic orbit

**11 December 2026. Completed Lean formalization.**

The two source modules prove an explicit, parity-preserving, norm-one
six-qubit Hamiltonian has a density response that no orthogonally rotated
Majorana bilinear can reproduce. This strengthens the earlier written
interaction example with a completely checked dynamical and thermal bridge.
It uses the previously formalized quadratic response bound 16, rather than
assuming the sharper rank-dependent bound from the written paper.

## Checked physical result

On the existing concrete recursively tensorized qubit space, put

\[
A_N=X^{\otimes N},\quad Z_i=\text{on-site Pauli }Z,\quad
H_{N,i}=iA_NZ_i.
\]

For every source site, Lean proves Hermiticity, \(H_{N,i}^2=I\),
\(\|H_{N,i}\|=1\), and the actual exponential evolution

\[
e^{i(\pi/4)H_{N,i}}Z_i e^{-i(\pi/4)H_{N,i}}=-A_N.
\]

For the last site and \(N=6\), the Hamiltonian is literally

\[
H_{6,6}=X^{\otimes5}\otimes Y.
\]

It commutes with the full fermion-parity matrix. It is a single six-qubit
Pauli interaction; the theorem does not impose a two-body or fixed spatial
range restriction.

For every **positive temperature** \(T>0\), the proof constructs the
Hamiltonian's actual Gibbs state

\[
\rho_{H,T}=e^{-H/T}/\operatorname{Tr}(e^{-H/T}),
\]

proves its positive semidefiniteness and unit trace, and uses Mathlib's
canonical positive square root. With

\[
D_j=[e^{i(\pi/4)H_{N,i}}Z_i e^{-i(\pi/4)H_{N,i}},Z_j],
\]

the checked result is

\[
\operatorname{Re}\operatorname{Tr}(\sqrt\rho D_j^\dagger\sqrt\rho D_j)=4,
\qquad
\sum_j\operatorname{Re}\operatorname{Tr}(\sqrt\rho D_j^\dagger\sqrt\rho D_j)=4N.
\]

At six modes this is **24**, while the earlier general quadratic theorem
allows at most **16** for any density matrix. Applying that theorem to this
same interacting Gibbs state proves the output cannot equal any
orthogonally rotated Majorana bilinear. In particular, it cannot equal the
density evolution from any constant real-skew quadratic Hamiltonian, any
source site and any real time. No Gaussian-state assumption is involved.

The main declarations are:

- `quench_evolution`: actual exponential at the fixed time.
- `quenchHamiltonian_last`, `quenchHamiltonian_norm`,
  `six_mode_parity_preserved`: explicit physical normalization and parity.
- `gibbsDensity_eq_exp`, `gibbsDensity_posSemidef`, `gibbsDensity_trace`:
  actual normalized thermal state.
- `quench_density_response`, `quench_collective_response`: exact response.
- `six_mode_not_quadratic`, `six_mode_not_orthogonal_bilinear`: separation.

All names are in `PC3084.InteractingWitness`.

## How the proof works

`QuenchAlgebra.lean` derives the matrix exponential of an arbitrary
involution from the two eigenspace projectors. Rectangular exponential
intertwining, already proved in the public prerequisites, carries the
identities to the actual exponential. The trigonometric formula gives the
quarter-turn identity; no evolution formula is postulated.

`InteractingWitness.lean` proves the tensor-Pauli identities by induction.
Each response commutator is twice a unitary channel. That channel commutes
with the Hamiltonian and hence with the actual Gibbs density and its
canonical square root. The trace therefore equals four exactly. The
all-state quadratic bound then gives the contradiction \(24\le16\).

The finite-temperature proof uses the Hermitian half-factor
\(K=e^{-H/(2T)}\) to construct the density. A separate theorem identifies
it with the normalized full Gibbs exponential. The positivity,
normalization and commutation facts are proved inside Lean.

## Verification

All **41 named declarations**, including four definitions and one local
decidability instance, compiled and were audited. The axiom sets are subsets
of `propext`, `Classical.choice`, and `Quot.sound` only. There are no compiler
warnings, admitted proofs, new axioms or native-decide certificates.

- Lean 4.35.0, commit `eb6cafb7290e8bd5f2937522d8d804f58f02bafc`.
- Mathlib `56a005855ea17e0b0958f73ec801ae140b0a1679`.
- [Complete receipt](witness_verification.json).
- [Axiom commands](WitnessAxiomAudit.lean).
- [Axiom output](logs/WitnessAxiomAudit.log).

Rebuild the public prerequisite modules through `StaticQuadraticDynamics`
using the reproduction guide in the preceding immutable package, then run:

```bash
python3 verify_witness.py \
  --lean-binary /path/to/lean \
  --mathlib-root /path/to/mathlib \
  --prerequisite-build /path/to/compiled/public/prerequisites
```

The final argument is the directory containing the earlier `.olean` files.
The runner compiles both new modules into `build/lib/lean`, regenerates an
audit covering every named declaration, rejects any unexpected axiom, and
records source, compiler-output and prerequisite hashes. It uses one Lean
thread and does not access any private checker or task definitions.

## Sources and scope

The construction continues section 4 of our completed written
[rank-budget paper](https://github.com/WillyNilsson/open-math-agents/blob/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-003084/continuations/2026-12-11-multiple-completions/rank_budget/PARITY_RESPONSE_THEOREM.md).
The earlier four-mode comparison used the sharper written threshold 12.
The present six-mode comparison is chosen so that the already formal
threshold 16 suffices, allowing the entire obstruction to be checked now.

The prerequisites, exact Jordan–Wigner conventions and arbitrary-state
quadratic theorem are in the immutable
[Majorana package](https://github.com/WillyNilsson/open-math-agents/tree/26cd23c222606ae68afb5b78646bdc6247ab1734/research/physics/PC-003084/continuations/2026-12-11-multiple-completions/majorana_completion).
Both new modules were developed against these unchanged sources. The
receipt identifies the compiled prerequisites used in the audit.

This is a finite-dimensional interaction witness, not a chaos, locality,
thermodynamic-limit or memory-lifetime theorem. It does not complete the
sharper rank-dependent formalization. No literature-priority or external
acceptance claim is made. Clifford algebra, Pauli rotations and quadratic
fermion evolution are established mathematics; this package contributes a
fully checked assembly and explicit separation in the stated conventions.

**Attribution:** Willy Nilsson directed the research. ChatGPT performed the
mathematics, Lean implementation and internal checks. Original source code
is Apache-2.0; original explanatory text is CC BY 4.0. Dependencies retain
their existing licenses.
