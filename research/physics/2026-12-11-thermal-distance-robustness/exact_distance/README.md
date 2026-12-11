# Exact distance from quadratic and lower-degree observables

**11 December 2026.** This package completes the previously written observable-distance claims and their finite-Hamiltonian perturbation bounds in Lean. It contains five new proof modules and 48 named declarations, including definitions and supporting lemmas. Every source module and the exhaustive declaration audit passed a clean local build with zero warnings. The only axiom dependencies are `propext`, `Classical.choice`, and `Quot.sound`.

## What the proof establishes

Use the project's original Jordan–Wigner Majorana coordinates and original physical on-site Z operators. Let A be a Hermitian unitary on N qubits that anticommutes with every local Z. Define:

- Q_N: the complex linear span of the identity and every product of two basis Majoranas. This is the complete **even quadratic** operator space, including its constant term. It does not include linear Majorana terms by definition.
- P_(N,d): the complex linear span of all ordered Majorana monomials of length at most d. This includes the identity, linear terms and every intermediate degree. Repeated coordinates and arbitrary complex coefficients are allowed.
- O_N: the existing normalized bilinear orbit obtained by real orthogonal transformations of the original Majorana coordinates.

For every N at least three, the formal theorems prove

\[
\operatorname{dist}(A,Q_N)=1,\qquad
\operatorname{dist}(A,O_N)=\sqrt2.
\]

For every natural d<N they also prove

\[
\boxed{\operatorname{dist}(A,P_{N,d})=1.}
\]

All distances are literal `Metric.infDist` values using the Euclidean matrix operator norm. These are exact minima: zero attains distance one in either linear space, and each physical local Z attains distance sqrt(2) in the bilinear orbit. The proofs also expose pointwise lower bounds and explicit minimizing elements.

The general theorems derive their trace-orthogonality step. They do not assume orthogonality of A to the comparison class. The explicit `allX N` family instantiates the result for arbitrary N. The previously written universal static-transfer theorem remains a separate written theorem; this package does not claim a new all-size Lean formalization of that dynamics.

## Actual six-site static evolution

The existing checked Hamiltonian is

\[
H=\frac{\sqrt5}{3}(X_0X_1+X_4X_5)
 +\frac{2\sqrt2}{3}(Z_1Z_2+Z_3Z_4)+X_2X_3.
\]

At t_*=3pi/4 its literal matrix-exponential Heisenberg evolution satisfies

\[
A_*=e^{it_*H}Z_5e^{-it_*H}=X_0Y_1Y_2Y_3Y_4Y_5.
\]

The package imports the previously proved endpoint identity and connects it to the new general geometry. It proves

\[
\boxed{\operatorname{dist}(A_*,Q_6)=1,\quad
\operatorname{dist}(A_*,O_6)=\sqrt2,\quad
\operatorname{dist}(A_*,P_{6,d})=1\quad(d<6).}
\]

The last statement includes arbitrary sums of constant, linear, quadratic, cubic, quartic and quintic Majorana terms. The approximation coefficients can be complex and need not be normalized or Hermitian. The exact error one is attained by the zero operator. For the normalized bilinear orbit, every local Z is a minimizing observable with error sqrt(2).

These conclusions are independent of temperature because they concern the matrices themselves. They strengthen the previously checked response-derived orbit distance `1-sqrt(5)/3`.

## Perturbing the actual Hamiltonian

Let V be any Hermitian 64-by-64 matrix, and let

\[
A_V=e^{it_*(H+V)}Z_5e^{-it_*(H+V)}.
\]

The sibling `DuhamelStability` module proves the finite-matrix estimate

\[
\|A_V-A_*\|\le\frac{3\pi}{2}\|V\|.
\]

This package connects that actual dynamical bound to the exact distances:

\[
\begin{aligned}
\operatorname{dist}(A_V,Q_6)&\ge1-\frac{3\pi}{2}\|V\|,\\
\operatorname{dist}(A_V,P_{6,d})&\ge1-\frac{3\pi}{2}\|V\|\qquad(d<6),\\
\operatorname{dist}(A_V,O_6)&\ge\sqrt2-\frac{3\pi}{2}\|V\|.
\end{aligned}
\]

Strict positive distance from Q_6 follows whenever `||V|| < 2/(3pi)`. Strict positive distance from O_6 follows whenever `||V|| < 2sqrt(2)/(3pi)`. Both threshold implications are formalized. For example, the general inequality gives a distance of at least `1-3pi/200` from Q_6 and every P_(6,d), d<6, whenever `||V|| <= 1/100`.

The result allows arbitrary Hermitian V. If V also preserves parity and nearest-neighbor locality, those physical restrictions remain available, but are not needed for this norm estimate. The bound controls the norm of the **total perturbation**, not the norm of each edge perturbation independently. It does not assert size-independent tolerance of fixed disorder per bond in growing chains.

## Interpretation

The comparison classes are fixed in the original Majorana representation. A uniform spin rotation transforms the unperturbed XX/ZZ Hamiltonian to a quadratic XX/YY representation while also changing the physical probes. The exact distances therefore establish an observable-class obstruction in the specified coordinates. They do not establish representation-independent nonintegrability or chaos.

The trace and norm arguments are standard finite-dimensional methods. The contribution here is their complete checked connection to this concrete static-transfer construction and the more general lower-degree obstruction. No literature-priority claim is made. Local Lean verification is distinct from hosted compilation or external review; those later records belong to the parent publication.

## Proof map

| Source | Main content |
|---|---|
| `TraceSeparation.lean` | Trace cancellation under an involution; exact Hilbert–Schmidt expansion; operator-norm lower bounds one and sqrt(2); anticommuting minimizer |
| `MajoranaSeparation.lean` | Actual basis-Majorana/local-density commutation, quadratic span, derived trace orthogonality, normalized bilinear membership, exact minima |
| `LowDegreeSeparation.lean` | Ordered Majorana monomials, untouched-site counting, arbitrary lower-degree spans, literal infimum-distance identities |
| `StaticExactDistance.lean` | Explicit all-X family, actual six-site matrix-exponential corollaries, minimizing local densities, perturbation of distance to any class |
| `StaticRobustDistance.lean` | Duhamel connection for H+V, exact quantitative class bounds, positive-distance thresholds |

Core names are `lowDegreeSpace_infDist`, `quadraticSpace_infDist`, `bilinearOrbit_infDist`, `static_lowDegree_infDist`, `static_quadratic_infDist`, `static_bilinear_infDist`, `static_perturbed_lowDegree_gap`, `static_perturbed_quadratic_gap`, and `static_perturbed_bilinear_gap`. All are in namespace `PC3084.ExactDistance`.

## Reproduction

Use Lean 4.35.0, compiler commit `eb6cafb7290e8bd5f2937522d8d804f58f02bafc`, and Mathlib revision `56a005855ea17e0b0958f73ec801ae140b0a1679`. Rebuild the previous public prerequisites, prior `rank_formal` and `thermal_matrix`, and the newer `sharp_rank`, `local_witness`, `static_formal` packages. Compile the sibling `DuhamelStability` module before this package. Pass their generated import directories separately:

```bash
python3 verify_distance.py \
  --lean-binary "$LEAN_BINARY" \
  --mathlib-root "$MATHLIB_ROOT" \
  --include "$PREREQUISITE_OLEANS" \
  --include "$RANK_FORMAL_OLEANS" \
  --include "$THERMAL_MATRIX_OLEANS" \
  --include "$SHARP_RANK_OLEANS" \
  --include "$LOCAL_WITNESS_OLEANS" \
  --include "$STATIC_FORMAL_OLEANS" \
  --include "$DUHAMEL_OLEANS"
```

The verifier checks its own frozen hash, every proof-source hash, the pinned toolchain and Mathlib revision. It removes only this package's `build` directory, compiles all five sources into a fresh import directory, generates and compiles an exhaustive declaration audit, and rejects admitted proofs, new axioms or `native_decide`. Source-folder compiled files are not used as fallback imports. The final receipt is `distance_verification.json`; its per-module compiler logs and full audit are in `logs/`.

**Attribution:** Willy Nilsson directed the research. ChatGPT (GPT-6 Astra Pro) performed the mathematics, formalization, implementation and internal checks. Original code is Apache-2.0; explanatory text is CC BY 4.0; dependencies retain their existing licenses.
