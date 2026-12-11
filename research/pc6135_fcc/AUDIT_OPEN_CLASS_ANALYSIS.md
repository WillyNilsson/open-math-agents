# Independent AI audit of the open finite-range perturbation argument

Date: 11 December 2026. Reviewer: a separate ChatGPT agent from the main perturbation derivation. This is not human peer review.

## Verdict

I found no fatal mathematical gap in the weighted-cell perturbation route in `OPEN_CLASS_THEOREM.md`, subject to the explicit corrections below and the previously stated baseline defect/rigidity theorem. The extension supports an actual relative open neighborhood of smooth finite-range pair potentials, after allowing the equilibrium lattice spacing to adjust. It permits nonzero individual FCC shell slopes and varying shell values.

The proof uses the earlier compactness gap to recognize good local FCC patches. It does not evaluate that gap numerically. Its openness conclusion is an existence theorem for a positive perturbation radius, with a computable prescription, rather than a practically sized numerical tolerance.

## Corrections and clarifications required

1. Define the nearest-neighbor set with the center excluded:

   `N_x = {y in X \ {x}: a <= |y-x| <= b}`.

   Without that exclusion, the literal notation includes the center and the counts in the pair decomposition are wrong.

2. Keep the alignment convention consistent. The explicit estimate proved in `COERCIVITY.md` is

   `dist_affine_rigid(cell,FCC)^2 <= 3 D_cell`

   for distance at most `w/4`. It allows translation and rotation of the entire thirteen-point list. The local energy is translation invariant, so this is sufficient for its Taylor estimate. If the proof instead insists on fixing the center during alignment, a safe consequence is a larger constant `42`, using the fact that rooting an optimally translated thirteen-point displacement multiplies its squared norm by at most fourteen.

3. State why minimizing sequences are separated before using finite-range component induction. For `E(X)<=e_N+1`, moving any one particle to infinity gives `L_x<=1`. The updated negative-interaction occupancy bound then repeats the original proof of uniform `a`-separation. Deletion proves stability first, so the infimum is finite when this argument is used.

4. The weighted-norm dilation argument needs continuity at the baseline and a uniform bound on composition by nearby dilations. It does not need strong continuity of dilation at every function in the weighted supremum space, which can fail for oscillatory functions near zero. The relevant estimate is

   `||V(lambda .)-V0||_* <= C(lambda)||V-V0||_* + ||V0(lambda .)-V0||_*`,

   where `C(lambda)` stays bounded near one and the final term tends to zero because the fixed smooth baseline is exactly `800 r^-12` near zero and compactly supported away from infinity.

## Steps checked

### Local stationarity

The thirteen-point weighted energy equals the FCC per-particle perturbation energy. At every rim point its gradient is radial with coefficient

`W'(1)/2 + sqrt(2) W'(sqrt(2))/4 + sqrt(3) W'(sqrt(3)) + W'(2)`.

This is one twelfth of the derivative of the FCC bulk energy under dilation. Consequently zero pressure kills all finite-cell first derivatives, not merely the derivative along one particular deformation. The center gradient vanishes by inversion symmetry.

### Local coercivity

The exact complete-graph rigidity identity yields gap four in unit-neighbor coordinates, after optimal affine rigid alignment. The squared-distance Taylor remainder is bounded by `sqrt(26) r^2`. Rational coefficient estimates for the baseline barrier then give

`D_cell >= (45/128) r^2 >= r^2/3`

for `r<=w/4`. The standard-library verifier checks the finite identities and constants.

The isolated star's nearest-neighbor rigidity rank is only 32. Its extra infinitesimal mode is removed by the farther-shell penalties. The proof must use the full cell defect, as proposed, rather than replacing it by nearest-neighbor strain alone.

### Good patches and the compact gap

A complete patch through radius `T=3.5`, with an empty closed boundary annulus and a strict coordinate matching tolerance, is an open local condition. Its complement is closed on each compact separated finite-configuration space. The radial boundary lies between FCC shells, so exact FCC patches satisfy the condition. The local zero-defect rigidity radius `S=26` reaches beyond the entire patch and its boundary buffer, giving the required contradiction if a bad anchor had zero weighted defect.

The tolerance can be chosen small enough both to keep the thirteen-point alignment error below `w/4` and to preserve every nearest-neighbor adjacency and shell selector. The common-neighbor bookkeeping does not require globally coherent grain orientations.

### Global pair bookkeeping

The common-neighbor counts `4,4,2,1` at the four shells give coefficient exactly one for every supported pair having a good endpoint. All common neighbors of that pair lie in the good endpoint's nearest-neighbor ball and therefore in its labelled patch. A support cutoff strictly below `sqrt(5)` ensures that the second endpoint is assigned to one of the first four shells. The numerical margin from `R*=2.21` to `sqrt(5)` is positive and the matching tolerance can be made smaller than it.

Coefficient discrepancies consequently occur only on bad-bad pairs. Their number is bounded by packing, and their coefficients are uniformly bounded. This is a genuine identity-plus-error estimate, with no missing boundary flux or unproved global elastic estimate.

With the affine local constant above, the following sufficient constant is available:

`C = 507 + [96+6 B(R*)] K_bad`.

The numbers come from a `39 epsilon D_cell` good-cell Taylor bound, at most thirteenfold overlap of stars, a `96 epsilon` bad-cell bound, and a `6 epsilon B(R*) #Bad` pair mismatch bound.

### Core, separation and finite attainment

The baseline negative well costs at most `343M` per particle under maximum cell occupancy `M`. The finite-range perturbation costs at most another `1331 epsilon M`. With `epsilon<=.01`, their sum is less than `363M`, so the core bound of 800 retains the deletion cost of at least 74.

The finite-range attainment induction is valid after uniform separation is established for minimizing sequences. If a sequence splits into several bounded-distance classes, the interactions between those classes vanish. Inductively attained component minima can then be placed beyond the finite interaction range. There is no need to assert strict binding in this version.

Allowing positive FCC shell energies changes the arbitrary-particle-number upper bound, but not its order: each additional lattice site has bounded absolute incident energy, and only `O(N^(2/3))` sites need to be added to a cubic-size patch.

### Dilation and openness

The reference bulk dilation energy has strictly positive second derivative at one. Its nearest-neighbor contribution alone is `12/w^2`; the remaining shell curvatures are nonnegative. Small weighted `C^2` perturbations preserve strict monotonicity of the first derivative in a fixed neighborhood and its opposite endpoint signs. Thus there is a unique nearby zero-pressure scale, and that scale tends to one with the perturbation.

The normalized interaction remains supported below 2.21 if the unnormalized support is below 2.20 and the scale is sufficiently near one. The weighted core estimate

`delta <= 800(1-a^12)`

implies the normalized repulsion remains at least 800 on `r<=a`. These are open conditions with positive margins at the baseline. The pressure relation therefore does not impose a codimension-one restriction on the original, unnormalized potential family.

## Exact strength and remaining limits

The argument establishes a written crystallization theorem for a nonempty relative open class of finite-range smooth radial pair potentials, modulo dilation, provided the previously audited baseline and its external spherical-code theorem are accepted. It extends to arbitrary configurations with subextensive excess energy using the existing deletion argument.

It does not prove arbitrary long-range perturbation stability, compute a practical numerical perturbation radius, establish experimental realization or novelty, or formalize the full continuous theorem in Lean. These scope statements should remain explicit in publication and submission materials.

## Targeted audit of the baseline rigidity and compactness dependency

A further adversarial pass checked the exact dependency used by the new good-patch gap: zero defect forces an FCC star; adjacent perfect stars determine the same lattice; a sufficiently large zero-defect ball determines the complete smaller FCC patch; and finite-window compactness turns this into a positive gap for bad patches. I found no hole requiring a weaker conclusion.

### Endpoints of the attractive interval

The zero of the barrier at `b=1+w` does not permit an extra particle there. At a zero-defect center the spherical-code cap and the nonnegative defect decomposition force exactly twelve neighbors in the **closed** interval `[a,b]`, and every one has distance exactly one. A particle at distance `b` would therefore either displace a unit neighbor, leaving positive defect, or become a thirteenth neighbor, violating the cap. The same observation excludes a particle at distance `a`.

To constrain the mutual distances of a center's twelve neighbors, zero defect is needed at those neighbors as well as at the center. That hypothesis is present. Their mutual distances are at most two; the endpoint argument and the interior barrier zeros leave exactly `1,sqrt(2),sqrt(3),2`. Neither the endpoint `R1=2.1` nor the zero at `sqrt(5)` can occur between two unit neighbors.

### Completeness of the Gram classification

After scaling by `sqrt(2)`, all twelve vectors have squared norm two and integer mutual inner products. Their span is three-dimensional: on a circle, pairwise angles at least sixty degrees permit at most six vectors.

For three independent vectors, an inner product of plus or minus two would make two proportional, so the off-diagonal entries lie in `{-1,0,1}`. The positive determinant is consequently 4, 6 or 8. The map sending any other vector to its three inner products with this basis is injective, and Cauchy-Schwarz confines those integers to `[-2,2]`. Thus the finite norm-equation counts genuinely bound the number of real vectors; they are not merely a search over a presumed lattice.

Determinants six and eight permit fewer than twelve vectors. For determinant four, the two displayed integral basis types both generate `D3`, with covolume two. Integral pairings put every remaining root in the dual `D3*`. Its half-integer coset has squared norms congruent to `3/4` modulo one and cannot contain a squared-norm-two root. This leaves exactly the twelve integral `D3` roots. No root-sign, non-lattice embedding, or omitted independent-basis case was found.

### Agreement and propagation of adjacent stars

At adjacent centers zero and `(1,1,0)` in the unscaled coordinates, the two shared neighbors displayed in the manuscript belong to both actual nearest-neighbor stars. Together with the displacement back to zero, their three displacement vectors generate the first `D3` lattice. They also belong to the second star's generated lattice. Both lattices have covolume two, so the inclusion is equality. This excludes a hidden alternative orientation across a perfect bond.

There is sufficient radius margin for the new topology gap. With `S=26`, a vanishing weighted defect implies zero individual defects at all particles strictly inside radius 26. Take the smaller observation radius `R=T+1=4.5`. Every FCC point within `R+1=5.5` has a unit-step basis path of length less than `4(R+1)=22`. All path vertices lie within radius 22, and all their unit neighbors lie within radius 23. Thus every star used in classification and propagation is covered strictly inside the zero-defect ball. No zero-defect assertion at the boundary radius 26 is needed.

The FCC covering radius is at most `1/sqrt(2)<a`. After all lattice points within radius 5.5 have been generated, any additional actual point inside radius 4.5 would lie within distance less than `a` of an already generated lattice point. Separation excludes it. The resulting exact FCC patch extends beyond the entire good-patch ball and its closed boundary annulus, since `T+2eta<=3.5002<4.5`.

### Truncation and continuity

Truncating at the closed radius `S+R1` leaves the weighted local defect unchanged. A particle with positive weight lies strictly inside radius `S`; every particle interacting with it through `g_w` lies strictly inside radius `S+R1`. Particles at radius `S` have zero weight. Boundary particles of the outer truncation therefore cannot contribute a missing interaction to a positive-weight center.

For fixed cardinality, the rooted, separated, labelled configurations in this closed ball form a compact set. The minimum separation prevents collisions. The function `g_w` is continuous at `a`, `b`, and `R1`, and the radial weight is continuous and vanishes at `S`, so the finite weighted defect is continuous on that compact set. Packing bounds the number of possible cardinalities, reducing the entire local argument to a finite union of compact spaces.

The good-patch condition is open: a strict matching has a positive error margin, and absence of particles in the closed boundary annulus gives a positive distance margin from both boundaries. This makes the number of particles in the observation ball stable under small coordinate changes. The bad subset is therefore closed. A bad configuration with zero weighted defect would, by the explicit radius argument above, be exact FCC throughout the observation ball and annulus, a contradiction. Its compact minimum is consequently positive.

The analogous closed-transition-interval argument in the tail construction is also valid. A plateau count could change in a limit only through an endpoint; such an endpoint lies in one of the closed transition intervals and remains bad. The nonnegative weighted sum controls every particle needed in the propagation argument with strict radial room.

**Conclusion of the targeted audit:** the global topology-recognition gap used in the perturbation theorem is a valid consequence of the stated baseline geometry. It remains unevaluated numerically, and its geometric spherical-code input remains an external theorem, but no additional conjectural rigidity assumption or weakening of the new open-class conclusion is required by this dependency audit.

## Integration status

All four listed corrections were incorporated into OPEN_CLASS_THEOREM.md before publication. The additional baseline audit below verifies the zero-defect dependency and its strict propagation-radius margin.
