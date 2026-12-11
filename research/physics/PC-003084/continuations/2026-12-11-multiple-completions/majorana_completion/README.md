# Collective response for general quadratic Majorana dynamics

## Checked physical theorem

This completion proves the collective bound **16** for actual Heisenberg
evolution under a constant, general even-quadratic Majorana Hamiltonian.
The coefficient matrix is arbitrary real antisymmetric, so pairing terms
are allowed. The state can be any density matrix on the full finite Fock
space.

The concrete Jordan–Wigner matrices in the earlier verified package define

\[
\gamma_{j,0}=c_j+c_j^\dagger,\qquad
\gamma_{j,1}=i(c_j^\dagger-c_j),\qquad
Z_j=i\gamma_{j,0}\gamma_{j,1}.
\]

The last equality, including its sign, is proved against the actual on-site
Pauli-Z matrix used by that implementation. For a real matrix
\(M\in\mathbb R^{2n\times2n}\) with \(M^\mathsf T=-M\), set

\[
H(M)=\frac{i}{4}\sum_{a,b}M_{ab}\gamma_a\gamma_b,\qquad
Z_i(t)=e^{itH(M)}Z_i e^{-itH(M)},\qquad
D_{ij}(t)=[Z_i(t),Z_j].
\]

For every real time, every source site, and every positive semidefinite
\(\rho\) with \(\operatorname{Tr}\rho=1\), Lean proves

\[
\boxed{\quad
\sum_{j=1}^{n}\operatorname{Re}\operatorname{Tr}
\left(\sqrt\rho\,D_{ij}(t)^\dagger\sqrt\rho\,D_{ij}(t)\right)\le16.
\quad}
\]

The square root is Mathlib's canonical positive `CFC.sqrt`. Singular states
are included. The state need not be Gaussian, Gibbs, stationary, or commute
with the Hamiltonian. No spatial locality or coefficient-size condition is
used. Dividing by the number of sites gives the checked average bound
\(16/n\), meaningful for a nonempty system.

The main declarations are
`PC3084.MajoranaCompletion.static_quadratic_all_state_bound` and
`static_quadratic_average_bound`, in `StaticQuadraticDynamics.lean`.

## The dynamics are derived

`StaticQuadraticDynamics.lean` proves that the displayed Hamiltonian is
Hermitian, derives its commutator with every concrete Majorana matrix, and
uses the previously checked finite-matrix exponential intertwining theorem
to establish

\[
e^{itH(M)}\gamma_a e^{-itH(M)}
  =\sum_b(e^{tM})_{ab}\gamma_b.
\]

It also proves that the real matrix exponential \(e^{tM}\) is orthogonal,
and connects the evolved on-site Pauli-Z to the product of its two rotated
Majorana rows. Thus the main theorem does not assume the desired linear
evolution formula, a final response inequality, or orthogonality of an
unspecified propagator. All those needed facts are derived from the
explicit Hamiltonian and real antisymmetry of \(M\).

`OrthogonalSource.lean` separately proves the corresponding observable and
response theorem for any real orthogonal matrix, including matrices that
are not the exponential of a real antisymmetric matrix. Distinct orthogonal
rows give a Hermitian source whose square is the identity. The physical
Hamiltonian theorem instantiates this algebraic result with the actual
matrix exponential.

## Finite-degree operator theorem

The completion also checks a general finite-product statement. Write

\[
\gamma(u)=\sum_j u_jc_j+
  \left(\sum_j u_jc_j\right)^\dagger,\qquad
A=\eta\,\gamma(u_1)\cdots\gamma(u_k),
\]

where \(|\eta|=1\) and \(\sum_j|u_{rj}|^2=1\) for each factor. For every
density matrix,

\[
\sum_j\operatorname{Re}\operatorname{Tr}
\left(\sqrt\rho\,[A,Z_j]^\dagger\sqrt\rho\,[A,Z_j]\right)
\le4k^2.
\]

No orthogonality between the factors is needed for this estimate. Such an
arbitrary product and phase need not be Hermitian; the theorem is an
operator bound for this larger class. The degree-two theorem additionally
proves Hermiticity and the involution identity when the two real Majorana
directions are orthonormal. The corresponding bounds are then 16, and
the physical static evolution theorem uses precisely this subclass.

The proof first derives the exact single-field commutator norm
\(\|[\gamma(u),Z_j]\|=2|u_j|\). The product commutator rule, operator norm
submultiplicativity, and Cauchy–Schwarz give

\[
\sum_j\|[A,Z_j]\|^2\le4k^2.
\]

The separately checked `TraceBound.density_regularized_trace_le` then
bounds each canonical half-density expression by that squared operator
norm. The norms are Euclidean matrix operator norms, with the
`Matrix.Norms.L2Operator` scope.

## Scope of the completed work

| Statement | Status |
|---|---|
| Concrete Jordan–Wigner Majorana CAR and local Pauli-Z identity | Checked in Lean |
| Arbitrary orthogonal Majorana bilinear source, any density matrix, sum at most 16 | Checked in Lean |
| Explicit constant quadratic Majorana Hamiltonian, including pairing, actual exponential evolution, sum at most 16 | Checked in Lean |
| Arbitrary normalized finite Majorana product, any density matrix, sum at most \(4k^2\) | Checked in Lean |
| Time-dependent quadratic Hamiltonian ODE and its propagator | Not formalized here |
| Stronger rank-dependent bound \(4k(2-k/n)\), sharpness, and Gaussian-orbit stability | Separate written research; not part of this Lean audit |
| Interacting Hamiltonians or arbitrary local target observables | Not covered by these physical theorems |

The Hamiltonian parameterization is exactly the displayed quadratic
expression, without a separately parameterized scalar energy offset.
The targets are the complete set of on-site Pauli-Z density observables.
This is a finite-dimensional response theorem. No novelty or general
quantum-chaos claim follows from successful kernel checking alone.

## Files and audit

| Source | Main role |
|---|---|
| `MajoranaAlgebra.lean` | Concrete Majorana fields, CAR, exact single-field norm, bilinear observable |
| `FiniteDegreeBound.lean` | Product commutator estimates, all-state finite-degree and bilinear bounds |
| `OrthogonalSource.lean` | Real coordinate encoding, orthogonal sources, exact on-site Pauli-Z link |
| `StaticQuadraticDynamics.lean` | Actual quadratic Hamiltonian, commutator closure, exponential evolution, physical response theorem |
| `MajoranaAxiomAudit.lean` | Exhaustive audit commands for named declarations in these four sources |
| `verify_majorana.py` | Portable dependency checks, compilation, axiom inventory, and receipt generation |
| `majorana_verification.json` | Compiler status and source/output/log/runner/prerequisite hashes |
| `model_scope.json` | Machine-readable mathematical scope and limitations |
| `artifact_manifest.json` | Hashes of the final source, documentation, logs, and audit artifacts |

The completed audit covers **64 named declarations**: 33 theorems, 17
lemmas, 13 definitions, and one abbreviation. All are accepted with only
`propext`, `Classical.choice`, and `Quot.sound` as permitted axioms. The
scanner also rejects `sorry`, `admit`, and source `axiom` declarations.
Every compilation exited 0. `FiniteDegreeBound.lean` emits four harmless
tactic-linter warnings in the arithmetic conversion of the even-degree
corollary; the other new source compilations have empty diagnostic logs.
The warnings are recorded in the complete logs.

The prior verified public package and collective-density modules are
immutable prerequisites. Their recorded source and compiled-output hashes
are checked before this runner starts. This completion imports no gated
official task definitions. No earlier proof source was modified.

## Reproduce the verification

The recorded environment is Lean **4.35.0**, commit
`eb6cafb7290e8bd5f2937522d8d804f58f02bafc`, and mathlib commit
`56a005855ea17e0b0958f73ec801ae140b0a1679`.

First rebuild the public prerequisites with
`PC3084Extension/verify_all.py`, then the collective-density prerequisites
with `next_research/collective_density/verify_collective_density.py`.
Use the same compatible Lean and mathlib installation for all three
runners. After those receipts pass, run:

```bash
python3 next_research/majorana_completion/verify_majorana.py \
  --lean-binary /path/to/lean \
  --dependency-root /path/to/project/.lake/packages
```

All prerequisite source roots can be supplied explicitly using
`--extension-root`, `--support-root`, `--collective-root`, and `--trace-root`.
The dependency root contains the cached package directories, each with its
`.lake/build/lib/lean` directory. The script sets `LEAN_NUM_THREADS=1`, uses
`lean -j1`, compiles in dependency order into `build/lib/lean`, and writes
full compiler output under `logs/`. The final axiom output is
`MajoranaAxiomAudit.log`.

The runner is independent of the original machine's absolute paths and
requires no network access. The hashes and exact declaration-by-declaration
axiom lists in the generated receipt identify the checked snapshot; a new
run records its own compiled artifacts and timings.
