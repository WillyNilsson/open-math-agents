# Sharp thermal matrix overlap bounds

This package proves a finite-dimensional matrix theorem for the **actual normalized Gibbs density** of an arbitrary Hermitian Hamiltonian. It also proves the optimal universal commutator-norm bound for unitary probes, with an explicit two-dimensional matrix that attains equality.

The statements concern finite matrices. They do not require a quadratic, Gaussian, local, or integrable Hamiltonian, and they make no claim to solve a thermodynamic-limit or many-body chaos problem. Formal verification establishes the statements below; it does not by itself establish their novelty in the literature.

## The moment theorem

Let the Hilbert space have any finite, nonzero dimension. Let `H` be any complex Hermitian matrix, let `D` be any complex matrix, and let `β` be any real number. Define

\[
Z=\operatorname{Tr}(e^{-\beta H}),\qquad
\rho=Z^{-1}e^{-\beta H},\qquad K=\sqrt\rho.
\]

The implementation defines `Z` using the real part of the trace, proves that it is positive, proves normalization of `ρ`, and identifies `K` with the canonical positive square root provided by continuous functional calculus. Thus these are derived properties of the matrix exponential, rather than assumptions about an abstract density or energy basis.

Set

\[
Q=\operatorname{Re}\operatorname{Tr}(K D^\dagger K D),
\]

\[
R=\frac12\operatorname{Re}\operatorname{Tr}
  \bigl(\rho(D^\dagger D+DD^\dagger)\bigr),\qquad
V=\frac12\operatorname{Re}\operatorname{Tr}
  \bigl(\rho(C^\dagger C+CC^\dagger)\bigr),\quad C=HD-DH.
\]

For `R > 0`, the main theorem is

\[
\boxed{\quad
\frac{R}{\cosh\!\left(\frac{|\beta|}{2}\sqrt{V/R}\right)}
\;\le\;Q\;\le\;R.
\quad}
\]

`ThermalMatrix.gibbs_trace_moment_bounds` is the complete density-and-trace formulation. It contains the actual matrix commutator, matrix exponential, partition function, and canonical square root. The helper `matrix_gibbs_moment_lower_of_pos` states the positive-response case directly.

**Zero response is a separate case.** If `R = 0`, the proved nonnegativity and upper bound give `Q = 0`. The unconditional Lean statement is valid too: Lean's total real division defines division by zero as zero, and the lower expression reduces to zero because its numerator is `R`. The ratio `V/R` should not be interpreted as a physical normalized moment at `R = 0`.

There is no Hermiticity, normality, or unitarity hypothesis on `D` in this theorem. Degenerate spectra are allowed. The ordinary positive-temperature interpretation is `β = 1/T`, but the formal result also covers `β = 0` and negative real inverse temperatures.

## The unitary operator-norm theorem

For any unitary matrix `U`, the same actual Gibbs density satisfies

\[
\boxed{\quad
\operatorname{sech}\!\left(\frac{|\beta|}{2}\,\|HU-UH\|\right)
\;\le\;
\operatorname{Re}\operatorname{Tr}(\sqrt\rho\,U^\dagger\sqrt\rho\,U)
\;\le\;1.
\quad}
\]

Here `‖·‖` is the Euclidean operator norm, not an entrywise matrix norm. The main Lean declaration is `ThermalMatrix.gibbs_unitary_trace_bounds`.

The proof derives `R = 1` from both unitary identities and `Tr ρ = 1`. It then derives `V ≤ ‖[H,U]‖²` using two Hilbert–Schmidt product inequalities and the identity `‖√ρ‖HS² = 1`. Substituting these into the proved moment theorem gives the result. No energy-bandwidth bound or assumed normalization of the response appears in the final hypotheses.

## Exact sharpness

The package constructs actual matrices indexed by `Bool`:

\[
H=\begin{pmatrix}-\kappa/2&0\\0&\kappa/2\end{pmatrix},\qquad
U=\begin{pmatrix}0&1\\1&0\end{pmatrix}.
\]

It proves that `H` is Hermitian, `U` is unitary, and

\[
R=1,\qquad V=\kappa^2,\qquad
\|[H,U]\|=|\kappa|,\qquad
Q=\operatorname{sech}(\beta\kappa/2).
\]

These identities hold for every real `β` and `κ`. Consequently both lower bounds above are attained. In particular, a universal lower bound depending only on inverse temperature and the commutator norm cannot improve the stated value for every finite Hermitian `H` and unitary `U`.

The relevant declarations are `two_level_canonical_trace_saturates`, `two_level_commutator_norm`, and `two_level_operator_norm_saturates`. The norm computation uses the exact matrix identity `[H,U]†[H,U] = κ² I` and the C-star identity for the Euclidean operator norm.

## How the proof connects scalar and matrix statements

In an energy eigenbasis, write `p_i = exp(-β E_i)/Z` and `d_ij = |D_ij|²`. Direct matrix calculations establish

\[
Q=\sum_{i,j}\sqrt{p_i p_j}\,d_{ij},\qquad
R=\sum_{i,j}\frac{p_i+p_j}{2}\,d_{ij},
\]

\[
V=\sum_{i,j}\frac{p_i+p_j}{2}(E_i-E_j)^2d_{ij}.
\]

The Boltzmann identity

\[
\sqrt{p_i p_j}
=\frac{p_i+p_j}{2}\,
\operatorname{sech}\!\left(\frac{\beta(E_i-E_j)}2\right)
\]

then expresses `Q/R` as a weighted average. The sibling scalar package proves convexity of `y ↦ sech(√y)` on the nonnegative real line by calculus and applies finite Jensen's inequality. That scalar convexity is proved, not assumed.

This package proves every remaining matrix step: the diagonal trace formulas, exponential and square-root formulas, invariance under unitary change of basis, application of the finite Hermitian spectral theorem, and the identification of the spectral moment with the actual commutator trace. It finally rewrites the result back to the original matrices. The unitary norm corollary adds the Hilbert–Schmidt comparison described above.

## Source map

| File | Role |
| --- | --- |
| `DiagonalThermalMatrix.lean` | Direct diagonal trace, Hilbert–Schmidt, commutator, exponential, and positive-square-root identities |
| `UnitaryThermalMatrix.lean` | Unitary conjugation preserves the relevant traces, moments, positivity, and exponential |
| `GibbsMatrixBound.lean` | Actual normalized Gibbs matrices, arbitrary-Hermitian spectral transport, and full moment theorem |
| `ThermalUnitaryBound.lean` | Universal unitary commutator-norm lower bound and upper bound of one |
| `ThermalMatrixSharpness.lean` | Explicit two-level matrices, exact response and moment, exact commutator norm, and equality |
| `dependencies/TraceBound.lean` | Unchanged published Hilbert–Schmidt matrix inequalities; provenance recorded separately |
| `../thermal_formal/ThermalScalar.lean` | Scalar curvature, convexity, and Jensen proof |
| `../thermal_formal/ThermalGibbs.lean` | Boltzmann weights, scalar thermal moment theorem, and scalar equality example |

All new declarations are in namespace `ThermalMatrix`. The five matrix files contain **89 named declarations**, including definitions and supporting lemmas. This is an audit inventory, not a count of separate research results. The complete verification also audits the 48 scalar-package declarations and the 10 unchanged `TraceBound` declarations, for **147 declarations** total.

## Reproduce the verification

The verified pins are:

- Lean `4.35.0`, compiler commit `eb6cafb7290e8bd5f2937522d8d804f58f02bafc`.
- Mathlib commit `56a005855ea17e0b0958f73ec801ae140b0a1679`.
- The exact unchanged scalar and `TraceBound` dependency hashes are checked by the runner.

After obtaining this Lean toolchain and a cached checkout of that Mathlib commit, run:

```bash
python3 verify_thermal_matrix.py \
  --lean-binary /path/to/lean-4.35.0/bin/lean \
  --mathlib-root /path/to/mathlib \
  --thermal-root ../thermal_formal
```

The `--thermal-root` argument defaults to the sibling `thermal_formal` directory. `--trace-source` can point to the unchanged public dependency instead of the bundled copy. No network access or private checker is used by this runner.

The runner deletes its own previous project outputs, sets `LEAN_NUM_THREADS=1`, invokes `lean -j1`, and compiles the eight source modules in dependency order into `build/lib/lean`. It excludes source directories and previously built project libraries from `LEAN_PATH`, so the proof does not depend on old project `.olean` files. External Mathlib and its package caches are reused.

It inventories every named definition, lemma, theorem, abbreviation, and named instance, including declarations preceded by same-line attributes. It rejects `sorry`, `admit`, `axiom`, and `native_decide` tokens in code, compiles `#print axioms` for the whole inventory, checks that no declaration was missed, and detects source changes during the run. The accepted foundational axioms are exactly `propext`, `Classical.choice`, and `Quot.sound`.

Evidence is written to:

- `thermal_matrix_verification.json`: complete commands, source and output hashes, compilation outcomes, declaration inventory, and axiom dependencies.
- `ThermalMatrixAxiomAudit.lean` and `.log`: the complete generated audit and Lean's output.
- `logs/`: fresh full compilation logs for all eight source modules.
- `model_scope.json`: machine-readable statement scope and exclusions.
- `artifact_manifest.json`: final artifact hashes.

The complete build and axiom audit passed. All eight source compilation logs were empty: there were no errors or warnings.

## Provenance and credit

The scalar argument continues the previously published thermal-overlap note linked in the sibling `thermal_formal/README.md`. The unchanged `TraceBound` source and its public repository location are recorded in `dependencies/provenance.json`. Mathlib supplies the finite Hermitian spectral theorem, continuous functional calculus, and matrix exponential APIs used by the bridge.

Willy Nilsson directed the research. ChatGPT performed the mathematics, formalization, and internal checks. Original formal code is Apache-2.0; original explanatory text is CC BY 4.0. Dependencies retain their existing licenses. Two other agents independently reviewed the core matrix bridge; the final review also covers the unitary norm corollary, exact sharpness, and successful verification receipt.
