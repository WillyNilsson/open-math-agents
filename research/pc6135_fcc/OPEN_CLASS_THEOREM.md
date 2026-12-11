# An open finite-range perturbation theorem for the engineered FCC potential

Date: 11 December 2026. Mathematical derivation: ChatGPT. This is a new written argument for independent checking. It does not report external acceptance or a full Lean formalization.

## Abstract

The exact shell-stationarity assumption in the original construction can be removed. A weighted thirteen-particle FCC cell has zero force at every vertex whenever the FCC bulk dilation derivative vanishes. This identity turns arbitrary small finite-range radial perturbations into a quadratic local error, which is controlled by an explicit complete-graph coercivity bound and the existing global topology gap. After calibrating a unique nearby lattice scale, the result gives a relative open class of smooth finite-range pair potentials with finite-cluster FCC crystallization and the same subextensive-energy stability conclusions. The perturbation radius has a terminating mathematical prescription but has not been evaluated, and no practically useful numerical radius is asserted. This is a written theorem for independent review, not a claim of official resolution of PC-6135.

## Result

Fix a rational `0 < w <= 1/100` and the explicit finite-range baseline `V0` in the current manuscript. Put `a=1-w`, `b=1+w`, and `R*=221/100`, so `supp(V0)` ends at `87/40=2.175 < R* < sqrt(5)`.

There is a positive, in-principle computable constant `epsilon0(w)` with the following property. Let `U` be smooth on `(0,infinity)` and satisfy:

1. `U(r)>=800` for `0<r<=a`;
2. `U(r)=0` for `r>=R*`;
3. `||U-V0||_{C^2([a,R*])} <= epsilon0(w)`;
4. the single zero-pressure relation

   `6 U'(1)+3 sqrt(2) U'(sqrt(2))+12 sqrt(3) U'(sqrt(3))+12 U'(2)=0`.

Define

`e_U=6U(1)+3U(sqrt(2))+12U(sqrt(3))+6U(2)`.

Then every finite `a`-separated configuration satisfies

`E_U(X) >= |X| e_U + D(X)/2`,

with the SAME geometric defect `D` as in the original construction. Consequently all of the finite-range crystallization conclusions survive: stability, finite attainment, `e_N-Ne_U=O(N^(2/3))`, FCC particle-centered local limits, the almost-every-particle FCC local law, and the arbitrary `o(N)`-excess extension without an input separation assumption.

The zero-pressure condition is removed by a unique small dilation of the reference lattice. More precisely, a sufficiently small weighted `C^2` neighborhood of `V0`, within smooth potentials supported below `11/5=2.20`, crystallizes to a scaled FCC lattice `lambda(U) Lambda`. Individual shell derivatives and values may vary freely in this neighborhood. This is a relative open set in a fixed finite-range function space; arbitrary long-range perturbations are not claimed.

## 1. The weighted thirteen-particle cell

Let `S` be the twelve unit roots of FCC, and let `P={0} union S`. Assign the following weights to the complete graph on these thirteen points:

| Edge type | Number per cell | Weight |
|---|---:|---:|
| Center to root | 12 | 1/4 |
| Root to root at distance 1 | 24 | 1/8 |
| Root to root at distance sqrt(2) | 12 | 1/4 |
| Root to root at distance sqrt(3) | 24 | 1/2 |
| Root to opposite root at distance 2 | 6 | 1 |

For a radial function `W`, write `F_W(z)` for this weighted pair energy when all thirteen labeled points `P` are displaced to `z`. This energy is invariant under translating every point; one may put the actual central particle at the origin before evaluation. At the exact reference cell,

`F_W(P)=6W(1)+3W(sqrt(2))+12W(sqrt(3))+6W(2)=e_W`.

All pair weights are positive. The shell counts are finite identities for the cuboctahedron.

### Exact stationarity from one scalar condition

At any root `p`, the sums of `p-q` over other roots at distances `1,sqrt(2),sqrt(3),2` are respectively

`2p, 2p, 6p, 2p`.

The center's gradient vanishes by inversion symmetry. The gradient at a root is

`[ W'(1)/2 + sqrt(2) W'(sqrt(2))/4 + sqrt(3) W'(sqrt(3)) + W'(2) ] p`.

The bracket is precisely one twelfth of the FCC dilation derivative. Thus `F_W` is stationary at the entire finite cell whenever `e_W'(1)=0`. Individual shell derivatives need not vanish.

This stationarity is the essential new identity. It makes the perturbation error quadratic in local deformation, rather than linear.

## 2. Explicit local defect control modulo rigid motions

For thirteen labeled actual points `y_i`, use the translation-plus-rotation Procrustes distance

`r^2 = min_{t in R^3, Q in O(3)} sum_{i=0}^{12} |y_i-t-Qp_i|^2`.

The weighted cell energy is translation and rotation invariant, so this is the appropriate norm for the Taylor argument. The reference center is not held fixed in this minimization. After an optimal rigid alignment, write `y_i=p_i+u_i`. The displacement list is centered, `sum_i u_i=0`, and `P^T U` is symmetric. For the FCC reference, `sum_i p_i=0` and `P^T P=4I`.

The direct complete-graph identity

`sum_{i<j}[(p_i-p_j).(u_i-u_j)]^2`

`= 13 sum_i(p_i.u_i)^2 + (sum_i p_i.u_i)^2 + tr(P^TP U^TU) + tr[(P^TU)^2]`

therefore bounds the left side below by `4r^2`. Let `S_ij=|y_i-y_j|^2-|p_i-p_j|^2`. The nonlinear remainder obeys

`(sum_{i<j}|u_i-u_j|^4)^(1/2) <= sqrt(26)r^2`,

because `sum_{i<j}|u_i-u_j|^2=13r^2` and each squared difference is at most `2r^2`. Thus

`(sum_{i<j}S_ij^2)^(1/2) >= 4r-sqrt(26)r^2 >= (15/4)r`

whenever `r<=w/4<=1/400`.

For an `a`-separated configuration, let `N_x={y in X\{x}: a<=|y-x|<=b}`. The existing spherical-code bound gives `|N_x|<=12`, and the defect has the exact nonnegative decomposition

`d_x=(12-|N_x|)/2 + (1/2)sum_{y in N_x} (|x-y|-1)^2/w^2 + (1/2)sum_{b<|x-y|<=R1} P_w(|x-y|)`.

If the cell's Procrustes distance is `r<=w/4`, every pair length differs from its reference length by at most `sqrt(2)r<=w/2<=1/200`. A reference unit pair stays in `[a,b]`, and its quadratic well contribution is at least `(t^2-1)^2/40`. For the other three reference lengths, factor `(t^2-k)^2` out of `P_w(t)`. The respective remaining coefficients are bounded below by

- `k=2`: `(77/200)^2(119/200)^2(39/40)^2(79/40)^2(119/40)^2`;
- `k=3`: `(137/200)^2(69/200)^2(39/40)^4(79/40)^2`;
- `k=4`: `(197/200)^2(19/200)^2(39/40)^4(79/40)^2`.

All three rational numbers exceed `1/40`. These estimates follow from `|t^2-k|<=801/40000<1/40`, the nonvanishing squared-radius gaps, and `b<=1.01`, `R1=2.1`. Their exact checks and the expanded rigidity identity are given in [COERCIVITY.md](COERCIVITY.md).

Summing defects over the thirteen particles counts every internal pair twice with factor one half, and every dropped contribution is nonnegative. Hence, with `D_cell=sum_i d_{y_i}(X)`,

`D_cell >= (1/40)sum_{i<j}S_ij^2 >= (45/128)r^2 >= r^2/3`.

The explicit local conclusion is

`r^2 <= (128/45)D_cell <= 3D_cell`.

This controls the whole cell using all 78 complete-graph distances. Nearest-neighbor strains alone are insufficient: the isolated FCC star has one non-rigid infinitesimal mode, which the farther-shell penalties remove. There is no uncomputed constant in this local coercivity estimate; the remaining uncomputed constant is the global topology-recognition gap below.

## 3. Good patches and a finite defect gap

Fix `T=7/2`, which lies strictly between the FCC shell radii `sqrt(12)` and `sqrt(13)`. Set `eta=w/100`. A matching with Euclidean error less than `eta` at each particle and with the reference center fixed gives an admissible rigid alignment, so the translation-plus-rotation Procrustes distance is at most `sqrt(12)eta < w/4`.

Call an anchor good if the configuration in `B(x,T)` matches the FCC patch in that ball, up to an orthogonal map, with Euclidean error at each matched particle strictly less than `eta`, and there are no particles in the closed annulus `[T-2eta,T+2eta]` about the anchor. The matching sends the origin to the anchor. The exact FCC patch is good because its radial shell gap around `T` is much larger than `eta`.

This is an open local condition. The existing compactness/zero-defect rigidity argument, with for example `S=4(T+2)+4=26`, supplies a positive `delta` such that every bad anchor obeys

`sum_p (1-|p-x|/S)_+ d_p(X) >= delta`.

Consequently

`#Bad <= K_bad D(X)`, where `K_bad=B(S)/delta`.

The proof is the compact finite-configuration argument in the baseline manuscript: truncate at `S+R1`, use the finitely many compact separated cardinality strata, and minimize the continuous weighted defect on the closed bad subset. Truncation does not remove any interaction of a positive-weight center. If the weighted defect is zero, every center strictly inside `S` has zero defect. For a strict radius margin, take the baseline observation radius `R=T+1=4.5`: paths generating every FCC point through radius `5.5` have length less than `22`, and their unit neighbors lie below radius `23`. Star propagation and the covering-radius exclusion therefore give exact FCC through radius `4.5`, well beyond `T+2eta`, contradicting badness. Empty bad sets may be assigned any positive gap.

For rational parameters this is a finite real-algebraic decision problem, since the finite FCC coordinates are algebraic, orthogonal matrices have polynomial equations, the cutoff and `g_w` are piecewise algebraic, and cardinalities are bounded by packing. Searching dyadic positive lower bounds terminates. The present note does not claim that this large quantifier-elimination computation has been run.

## 4. Exact global bookkeeping for the perturbation

Put `W=U-V0`. Define a bounded shell selector `beta(r)` taking the values `1/8,1/4,1/2,1` on disjoint small neighborhoods of `1,sqrt(2),sqrt(3),2`, respectively, and zero elsewhere. Use `[a,b]` as the first neighborhood; the others may be `[sqrt(k)-w,sqrt(k)+w]`. No smoothness of this bookkeeping function is needed.

For EVERY anchor, including bad ones, set

`L_W(x)=(1/4)sum_{y in N_x}W(|x-y|) + sum_{{y,z} subset N_x} beta(|y-z|)W(|y-z|)`.

Summing over anchors gives the exact pair identity

`sum_x L_W(x)=sum_{{y,z} subset X} c_yz W(|y-z|)`,

where

`c_yz=(1/2)1_{[a,b]}(|y-z|) + beta(|y-z|) # (N_y intersect N_z)`.

For FCC, common-nearest-neighbor counts at the four shells are respectively `4,4,2,1`. Hence every corresponding coefficient is one:

`1/2+(1/8)*4=1`, `(1/4)*4=1`, `(1/2)*2=1`, and `1*1=1`.

If `y` is a good anchor and `W(|y-z|)` is nonzero, the same statement holds exactly for the perturbed configuration. Its good patch labels `z` by one of the first four FCC shells, because `R*+eta<sqrt(5)`. All common nearest neighbors lie within `b` of `y`, hence are included in its good patch. The small error preserves the nearest-neighbor adjacency tests and the shell selectors. Thus `c_yz=1` whenever either endpoint is good.

The difference between `E_W(X)` and `sum_x L_W(x)` is consequently supported on pairs with bad endpoints. Since `#N_x<=12`, one has `0<=c_yz<=12.5` and hence `|1-c_yz|<=12`. The number of supported bad-bad unordered pairs is at most `B(R*) #Bad/2`. Therefore

`|E_W(X)-sum_xL_W(x)| <= 6 B(R*) ||W||_infinity #Bad`.

This estimate deliberately uses a slightly loose coefficient bound. It does not need a global reference lattice, coherent grain orientation, or a decomposition into connected crystal domains.

## 5. The perturbation is controlled by the original defect

At every good anchor, `L_W(x)` is the fixed weighted thirteen-point energy from Section 1. Both `U` and `V0` have zero FCC pressure, so `W` does too. After optimal translation-plus-rotation alignment, Taylor expansion at `P` has no linear term. Along the straight interpolation segment all edge lengths remain in `[a,R*]`: their distance from a reference shell radius is at most `sqrt(2)r<=w/2`. The radial Hessian norm is at most `2||W||_{C^2}`, every cell coefficient is at most one, and `sum_{i<j}|u_i-u_j|^2=13r^2`. Including the Taylor factor one half gives

`|L_W(x)-e_W| <= 13 ||W||_{C^2} r^2 <= 39 ||W||_{C^2} D_cell(X)`.

Each particle belongs to its own star and at most twelve neighboring stars. Therefore the sum over good anchors is bounded by

`507 ||W||_{C^2} D(X)`.

At a bad anchor,

`|L_W(x)| <= (12/4+66)||W||_infinity =69||W||_infinity`,

while `|e_W|<=27||W||_infinity`. Combining bad cells and the bookkeeping residual yields

`|E_W(X)-|X|e_W| <= C ||W||_{C^2} D(X)`,

where one sufficient constant is

`C=507 + [96+6B(R*)] K_bad`.

Since the baseline satisfies `E_V0(X)>=-6|X|+D(X)`, choose

`epsilon0 <= min(1/100,1/(2C))`.

Then

`E_U(X)>=|X|(-6+e_W)+D(X)/2=|X|e_U+D(X)/2`.

This is the desired bulk inequality, with no unspecified stress-cancellation remainder.

## 6. Removing separation, finite attainment, and the limit

For arbitrary configurations, the negative incident interaction is bounded by

`[343+1331 epsilon0] M <363 M`,

where `M` is the maximum occupancy of a half-unit cube. The baseline negative well contributes at most `343M`; the perturbation has magnitude at most `epsilon0` on `[a,R*]` and reaches only cube offsets of sup norm at most five, giving at most `11^3=1331` cells. Distances below `a` have positive energy by the core assumption.

The original deletion argument therefore applies with cost at least 74 per removed particle. It yields

`E_U(X)-|X|e_U >= D(Y)/2+(74-e_U)|X\Y|`

for a separated remainder `Y`. Since `e_U=-6+O(epsilon0)<0`, this proves stability and all of the arbitrary-excess conclusions of the current manuscript.

To prove attainment, first obtain uniform separation of a minimizing sequence itself, not only of a deleted remainder. Stability makes `e_N` finite. If `E_U(X)<=e_N+1`, moving any particle `x` to infinity gives `e_N<=E_U(X)-L_x`, hence `L_x<=1`. With current maximum cube occupancy `M>=2`, the updated negative bound gives `L_x>=800(M-1)-KM>437M-800>=74`, a contradiction. Thus `M=1`. Any pair at distance at most `a` would then give an endpoint `L_x>=800-K>437>1`, also a contradiction. Every such near-minimizer is therefore uniformly `a`-separated.

Finite-range attainment now follows by component induction. A minimizing sequence either stays bounded after translation, when separation and continuity give a limiting minimizer, or splits into smaller components. By induction the component minima are attained; placing them farther apart than the interaction range realizes their summed energy exactly. This is the finite-range argument in the existing corollary, with its compactness prerequisites made explicit.

For the upper bound, all FCC shell energies are now allowed to have either sign. Replace the old statement that adding lattice points cannot increase the energy by the bound on the absolute incident lattice energy. An `m^3` FCC patch has energy `m^3e_U+O(m^2)`, and adding the remaining `O(m^2)` sites changes energy by at most `O(m^2)`, because there are only finitely many interacting lattice neighbors. Thus `e_N-Ne_U=O(N^(2/3))`. The existing local compactness, bad-anchor, and deletion arguments give every claimed FCC conclusion.

## 7. A genuinely open class after dilation

Let the input potential `V` be smooth and supported in `[0,Rin]`, `Rin=11/5`. Define the weighted difference norm

`||V-V0||_* = max_{k=0,1,2} sup_{r>0} min(1,r^(12+k)) |(V-V0)^(k)(r)|`.

The baseline is `800r^-12` near zero, so its dilation orbit `lambda -> V0(lambda r)` is continuous in this weighted norm. Dilation operators are uniformly bounded in the norm for `lambda` near one. Explicitly,

`||V(lambda .)-V0||_* <= C_lambda ||V-V0||_* + ||V0(lambda .)-V0||_*`,

where `C_lambda=max(1,lambda^2,lambda^-12)` is bounded near one. The triangle inequality therefore makes `V(lambda r)-V0(r)` small when both `||V-V0||_*` and `|lambda-1|` are small. No assertion of uniform dilation continuity for an arbitrary bounded family of weighted `C^2` perturbations is needed. This also avoids the false assertion that `V0(lambda r)-V0(r)` is uniformly bounded in the ordinary unweighted norm near zero.

The FCC energy under dilation is

`e_V(lambda)=6V(lambda)+3V(sqrt(2)lambda)+12V(sqrt(3)lambda)+6V(2lambda)`

for `lambda` sufficiently close to one. At the baseline,

`e_V0'(1)=0`,

`e_V0''(1)=6V0''(1)+6V0''(sqrt(2))+36V0''(sqrt(3))+24V0''(2)>0`.

Every sufficiently small weighted perturbation has a unique nearby zero of `e_V'(lambda)`, by strict positivity of the second derivative in a fixed neighborhood and the intermediate value theorem. Put `U(r)=V(lambda r)`. For sufficiently small input radius, `Rin/lambda<R*`, `U-V0` is arbitrarily small in the weighted norm, and its ordinary `C^2([a,R*])` norm is at most `a^-14||U-V0||_*`.

The core is preserved whenever `delta=||U-V0||_*` satisfies

`delta <=800(1-a^12)`,

because for `r<=a`, `U(r)>=(800-delta)r^-12>=800`.

Thus all normalized hypotheses hold throughout a sufficiently small weighted open ball in the fixed-support smooth function space. Transforming coordinates back gives the limiting lattice `lambda(V) Lambda`. This proves openness with freely varying short-range shell derivatives, not merely a cone of shell-preserving nonnegative additions.

### Explicit balanced-slope example

Let smooth disjoint bumps `chi_1,chi_2` be supported in small neighborhoods of `1,sqrt(2)` and take value one at those centers. Define

`W_t(r)=t[(r-1)chi_1(r)-sqrt(2)(r-sqrt(2))chi_2(r)]`.

Then every shell value is unchanged, while

`W_t'(1)=t`, `W_t'(sqrt(2))=-sqrt(2)t`.

The total pressure is exactly `6t+3sqrt(2)(-sqrt(2)t)=0`. For small nonzero `t`, the new theorem therefore gives unit-spaced FCC crystallization even though two individual shell slopes are nonzero. This example lies outside the original shell-stationary construction and demonstrates the cancellation directly.

## 8. Optional strictly attractive infinite tail

The existing flat-shell attractive tail can be added to any normalized `U` above. To retain a positive defect coefficient, use coefficients satisfying half the previous defect-absorption cap. To retain the deletion cost 74 with `epsilon0<=.01`, also cap the tail pointwise by `(1/4)(1+r)^-6`. The cell negative-interaction estimate is then at most

`343+1331*.01+(1/4)*(439913/1215-343)<363`.

The tail consumes at most `D/4`, leaving `E>=Ne+D/4`. It is strictly negative beyond its lower cutoff, giving strict binding and finite attainment by the earlier argument. The same local crystallization and subextensive-excess conclusions follow. This corollary is open in the short-range part; it does not prove arbitrary perturbation stability of the infinite tail.

## Scope

The argument establishes a full written crystallization theorem for a nonempty relative open class of smooth finite-range pair interactions, modulo dilation, conditional only on the already audited baseline defect/rigidity theorem and its external spherical-code input. It materially removes the previous requirement that each FCC shell be an individual stationary point. It does not solve the scoped planar Lennard-Jones checker, establish a numerical practical perturbation radius, demonstrate experimental realization, or prove that the result is new relative to all prior literature. The finite compactness constants have computable prescriptions, but they have not been evaluated.
