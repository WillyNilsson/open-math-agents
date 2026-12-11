# Weighted thirteen-particle cell certificates

## Geometry and conventions

The reference cell consists of the origin and the twelve D3 roots divided by `sqrt(2)`. The Lean computation uses integer D3 coordinates. Thus an integer squared distance `2k` corresponds to physical radius `sqrt(k)`.

The cell assigns weight `1/4` to each center-to-root spoke. Its 66 unordered rim pairs have shell multiplicities `(24,12,24,6)` at physical radii `(1,sqrt(2),sqrt(3),2)`, and carry weights `(1/8,1/4,1/2,1)`. To keep finite computations integral, the module stores all weights multiplied by eight.

## Certified claims

The module contains fifteen named theorems:

- The twelve root coordinates have no duplicates and sum to zero.
- The unordered rim-pair counts are `(24,12,24,6)`.
- Every rim vertex has shell-neighbor counts `(4,2,4,1)`.
- At each rim root `v`, the unweighted vector sums `sum(v-u)` over the four rim shells are `(2v,2v,6v,2v)`.
- After adding the center spoke and applying the weights, the force coefficients are `(1/2,1/2,3,2)` times `v`.
- The common-unit-neighbor counts for FCC pair displacements in the first four shells are `(4,4,2,1)`.
- Each such lattice pair receives total coefficient one in the sum of all weighted star energies. For a nearest-neighbor pair this is `2*(1/4)+4*(1/8)=1`; for the other shells it is respectively `4*(1/4)`, `2*(1/2)`, and `1*1`.
- The weighted cell energy equals `6V(1)+3V(sqrt(2))+12V(sqrt(3))+6V(2)`.

For `h_k=V'(sqrt(k))/sqrt(k)`, define the normalized dilation derivative

`P=6h_1+6h_2+36h_3+24h_4`.

The theorem `cell_force_proxy_is_pressure` proves the complete vector identity `force_proxy(v)=(P/12)v`. Its corollary `zero_pressure_cell_force` gives zero force at each rim vertex when `P=0`. The physical force at coordinates `v/sqrt(2)` is the displayed proxy divided by `sqrt(2)`, so the zero-force conclusion is unchanged. The center force vanishes by the exact root-sum identity.

The name `cellPressure` denotes this dilation/virial scalar in normalized units; it is not an assertion about a separately normalized physical pressure per volume.

## Verification and limits

`verify_cell_weights.py` independently computes all shell, incidence, vector-sum, and energy coefficients using Python integer arithmetic and `Fraction`. It passes without external dependencies.

Lean uses `decide`, not `native_decide`, and contains no new axioms or `sorry`. Compilation and the per-theorem axiom audit passed in run 48796947615 at commit 46668d9ab8c91408a2edd15d613d5f2248b4f16b. The current generated receipt records all fifteen cell theorems within the total of sixty-one supporting statements.

These are exact finite cell and lattice-incidence certificates. They do not prove the stability of the cell's Hessian, quantitative deformation control, defect-based recognition of good patches, global bookkeeping for distorted configurations, finite minimizer existence, or the open-class crystallization theorem. Those analytic and geometric steps are supplied separately by the written perturbation argument.
