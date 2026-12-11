# Bounded audit of the final adaptive ray obstruction

**11 December 2026. Status: `NO_EXACT_SEPARATOR`.** The final saved relaxation has 367 rows and 87 variables. Its free-coefficient numerical ceiling is 0.628501705626766, below the target 0.63 by approximately 0.001498294373234. That ceiling remains numerical. This audit performs no new optimization search and does not rationalize a floating feature matrix into a purported proof.

## What was checked and prepared

The saved dual has exactly 87 entries greater than 10⁻¹⁰: 49 previously published integer rays and 38 newly saved floating spectral rays. All 38 required new vectors are present in `adaptive_active_spectral_rays.npz`. The active 87-by-87 matrix has numerical 2-norm condition estimate about 6,650.2; its smallest positive multiplier is about 8.98×10⁻⁵. The saved cancellation residual is 1.52×10⁻¹¹. These numbers make a later rational reconstruction plausible, but do not prove that the rounded rays retain a positive exact dual.

The audit independently reconstructs the magnetization-sector state ordering and the published parity expansions. It defines actual integer-coordinate ray proposals in the explicit rational dimer basis below, checks their nonzero norms, and records their integer-array hashes. For the new rays, it rounds coordinates after converting out of the normalized basis. Floating values choose these integer vectors; the resulting vectors themselves are exact objects. Their operator expectations have **not** been recomputed exactly.

The compact JSON records all 87 active indices, original keys, kind/mask/parity, dimensions, state-order hashes, integer-ray hashes, exact squared norms and exact triplet-weighted norms. No large duplicate vector archive is needed: the audit script deterministically reconstructs the proposals from the hashed inputs.

The input and script fingerprints are in `active_selection_audit.json`. The script reads only the existing files, writes its own JSON, and imports no candidate matrix-reconstruction code. It does use NumPy to select array entries and propose rounded integer coordinates.

## Exact basis and row normalization

For each complete dimer use the integer columns of

\[
U=\begin{pmatrix}
0&1&0&0\\
1&0&1&0\\
-1&0&1&0\\
0&0&0&1
\end{pmatrix}.
\]

Codes 0 and 2 have column norm squared two; codes 1 and 3 have norm squared one. The columns are mutually orthogonal. Singleton spins use the usual physical basis. If a global state code s contains z_s dimer codes equal to 0 or 2, define

\[
b_s=2^{-\lfloor z_s/2\rfloor}\bigotimes_i U_{s_i}
\quad\text{(including the singleton basis factors)},
\qquad
\langle b_s,b_t\rangle=\delta_{st}n_s,
\quad n_s=1+(z_s\bmod2).
\]

Thus b_s is a rational, generally unnormalized physical spin vector. The normalized basis is e_s=b_s/√n_s. This distinction matters: the adaptive spectral vectors are coefficients in the e_s basis, and simply declaring those floats rational does not remove the square roots from the matrix entries.

For a published ray, the audit expands its original integer parity coordinates to the full state list, including the spin-flip sign of each singlet. It retains those exact integer coefficients w_s. The original expectation normalization is

\[
\nu_i=\frac1f\sum_s n_s w_s^2 d_s>0,
\]

where f is the number of complete dimers and d_s is the number of occupied triplet dimers. This matches the published-ray normalization by mean local triplet number.

For a new saved normalized vector v, the proposed integer coefficients are

\[
w_s=\operatorname{round}\!\left(2^{24}\frac{v_s}{\sqrt{n_s}}\right),
\qquad \nu_i=2^{48}.
\]

The rounding is only a way to choose a test vector. A future proof must use the recorded integers and exact physical operators, not the pre-rounding vector or a tolerance comparison. The normalizer need only be positive; a test ray need not remain an eigenvector or have exact unit norm.

## Operator reconstruction still required

Let the local operator in either fragment be

\[
A(z)=A_0+\sum_{j=0}^{86} z_j A_j.
\]

The variable order inspected in `full_family_search.py` and the saved adaptive directions is:

| Columns | Operators |
|---|---|
| 0–7 | Bulk site charges Q_i−Q_8; zero in the seam |
| 8–22 | Fifteen four-dimer face-occupation patterns, with the declared bulk/seam signs and factors |
| 23–30 | Eight face exchanges |
| 31–54 | Twenty-four exchanges conditioned on their face spectator occupations |
| 55–69 | Fifteen independent internal four-dimer occupation differences |
| 70 | The coupling shift δ=g−153951/250000 |
| 71–86 | The sixteen directions in `adaptive_selected_directions.json`, in that order |

The extra twelve adaptive definitions are appended after the four original added directions. Each row must use the appropriate bulk or seam physical embedding. The fixed bulk A₀ contains both the pinned parent's rational Pauli operator and the conditional corrections encoded in `prior_bulk.json`; the seam baseline is zero.

The prior exact `LocalPencil` construction is a usable starting point for the inherited parent: its integer matrix divided by its declared denominator is the **Gram matrix**

\[
G_{j,st}=\langle b_s,A_j b_t\rangle,
\]

not the normalized e-basis matrix and not the coordinate-action matrix. The latter is N⁻¹G_j, with N=diag(n_s). The floating cache is obtained after dividing rows and columns by √n_s. The exact cache was not preserved in the numerical search outputs.

Fresh reconstruction must also include the ordered occupancy-conditioned exchanges from `prior_bulk.json`. The numerical code gates the source state, so the factor ordering must be retained. Assuming every individual gate commutes with its exchange would be an unjustified shortcut; Hermiticity should be checked for the declared aggregate. The new products can be constructed with exact rational single-spin transitions or by their exact physical Pauli expansions. If one computes a product through restricted intermediate sectors, preservation of those sectors must be established; a compression of a product is not generally the product of its compressions.

For each proposed integer ray w_i, compute the actual rational row and baseline

\[
F_{ij}=\frac{w_i^{\mathsf T}G_j w_i}{\nu_i},
\qquad
b_i=\frac{w_i^{\mathsf T}G_0 w_i}{\nu_i}.
\]

This is the missing mathematical data. The saved `adaptive_ray_constraints.npz` and cached CSR bases contain only floating approximations. Converting their binary values to `Fraction`, or rounding their entries to convenient denominators, would not establish these equalities.

Exact quadratic forms also need overflow-safe arithmetic. The published integer rays can have large coefficients, and the inherited rational matrices have large common denominators. An unchecked NumPy `int64` matrix product can silently wrap. Use arbitrary precision or separately verified bounds and chunked exact accumulation.

## Exact separating certificate to seek

PSD of the local operators implies b_i+F_i·z≥0 on every actual test vector. A sufficient finite separating certificate consists of exact rational weights λ_i satisfying

\[
\lambda_i\ge0,
\qquad
\sum_i\lambda_i F_{ij}=
\begin{cases}-1,&j=70,\\0,&j\ne70,\end{cases}
\]

and the exact rational inequality

\[
\frac{153951}{250000}+\sum_i\lambda_i b_i
<\frac{63}{100}.
\]

The sign is important: the cancellation vector is **−e₇₀**, because the resulting necessary inequality is δ≤∑λ_i b_i. The active numerical solution has 87 rays for 87 equations, but invertibility and nonnegativity must be checked again after true rational row reconstruction. The numerical inverse condition and positive multiplier margin are evidence for feasibility of this later step, not a certificate of it.

This would rule out the stated enlarged affine decomposition family with unrestricted real coefficients. It would not rule out the physical dimer ground state or every local sum-of-squares strategy. Completeness of the tested spin sectors is not necessary for this separating direction: individual physical test vectors already yield necessary inequalities. Their actual expectation values are necessary.

## Precise additional artifacts needed

Completion requires an exact implementation and its resulting data:

1. The actual rational 87-by-87 expectation matrix and 87 baselines reconstructed from the pinned physical operator inputs and the chosen integer vectors, with state/basis/normalization identities checked.
2. Exact nonnegative multipliers solving the cancellation equations, and an exact rational ceiling below 63/100.
3. A verifier that reproduces the rows or checks independently certified exact row data, checks all source hashes, and uses overflow-safe arithmetic.

The present audit stops before those steps. It does not publish approximate rows as exact and performs no additional direction, ray, coefficient or eigensolver search.

## Reproduce the bounded audit

```bash
python -B audit_active_selection.py --input-dir ../../magnet/search
```

Run this command from this audit directory after fetching the pinned inputs with `magnet/search/fetch_inputs.py`, as described in the optional search guide. The output is deliberately labeled `NO_EXACT_SEPARATOR` and records `exact_operator_expectations_recomputed: false`, `exact_dual_cancellation_verified: false`, and `exact_upper_bound_verified: false`.
