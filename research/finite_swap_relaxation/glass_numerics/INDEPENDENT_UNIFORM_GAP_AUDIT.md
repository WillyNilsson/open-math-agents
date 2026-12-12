# Independent audit of the uniform finite-swap comparison theorem

11 December 2026. Audited by the empty-interval witness and numerical branch against `../glass_uniform/UNIFORM_GAP_COMPARISON.md`. This is a separate proof review within the research package, not external peer review or proof-assistant verification.

## Finding

No fatal gap was found in the complete finite-graph comparison or in its stated infinite-volume corollary. The audit specifically checked the basis argument, deletion of singleton sets, graph generality, and the cylinder-function transfer. No modification of the comparison manuscript was needed.

## High-risk points checked

1. **The two-site comparison.** The edge operator is a sum of rank-one terms of strengths one and `2 epsilon`; their normalized overlap squared is `c/2`. The stated trace, determinant, and eigenvalues follow. The displayed `u` is the normalized component of the two-site stationary vector orthogonal to `|00>`, so the projector has exactly the required kernel. Reversing the orientation leaves this projector invariant.

2. **Reservoir and rates.** Reversing the reversible similarity transform gives the quoted pair resampling rates. The comparator reservoir is the ordinary heat-bath operator divided by `2-c`. Since `lambda_minus<=1`, the original reservoir dominates its required multiple. Pure exchanges plus a reservoir already make each finite connected graph irreducible; adding facilitating flips preserves that property. Additive edge clocks are stated explicitly, so no unproved degree-independent OR-clock extension is being used.

3. **The centered basis.** The products `D_A`, including the empty product, form a tensor-product basis. If a linear combination of nonempty centered products vanishes, independence of that uncentered basis forces every coefficient to vanish. Their number is exactly the dimension of the centered space. The identity `L phi_A=sum_B M_AB phi_B` represents the action by the transpose of `M` on coefficient columns; transposition preserves its spectrum. Thus using row bounds on `M` is valid.

4. **Generator identities and constants.** Each cut edge adds an outside vertex at coefficient `R` and removes the inside vertex at coefficient `r`. Internal edges preserve the empty-set indicator. The constants cancel because `r=Rq`. The reservoir identity also has the correct mean cancellation. Multiple edges producing the same subset change add their nonnegative coefficients.

5. **Singleton deletion.** When deletion leaves the empty set, the corresponding centered function is zero and its off-diagonal matrix term is absent. The manuscript correctly uses an upper bound on the weighted row sum; retaining that omitted positive term would only make the upper bound larger. There is no missing constant-direction eigenvalue in the centered matrix. The same check applies to the reservoir singleton.

6. **Graph-wide estimate.** Every nonempty proper subset of a connected graph has a cut edge. The full vertex set contains the reservoir. After square-root weighting, these supply at least one negative contribution of magnitude `delta_c` to every row. Additional cut edges only improve the estimate. Gershgorin applies to the weighted matrix despite the original empty-set basis being nonorthogonal, since the argument uses similarity and spectrum rather than an orthonormal-basis norm estimate.

7. **Infinite-volume scope.** A cylinder function can be embedded in a finite connected subgraph with an extra reservoir vertex outside its support. That reservoir has exactly zero energy on the function, its product variance is unchanged, and the finite edge energies are a subset of the full nonnegative energy. The Poincare inequality therefore transfers correctly to cylinders and then to the closure of their Dirichlet form. Uniformly bounded degree supports the stated bounded-rate graphical construction. The all-empty absorbing configuration is not overlooked: it has product-measure probability zero, and the manuscript correctly makes no convergence claim from it or uniqueness claim across all invariant measures.

## Joint-regime consequence

Combining this package's bound `gap >= epsilon c^2/[4(1+2 epsilon)]` with the independently derived witness lower bound on count IAT gives, for `0<c<1`, `c<=epsilon<=1`, and `Nc>=4`,

\[
\frac{\epsilon c^2}{12}\le\gamma\le20\epsilon c^2,
\qquad
\frac{1}{20\epsilon c^2}\le\tau_K\le\frac{12}{\epsilon c^2}.
\]

The direction of the inverse-gap inequality was checked: `tau_K<=1/gap`, so a lower bound on `tau_K` gives an upper bound on the gap. These constants do not assert exact asymptotic prefactors. This corollary has been added to the witness manuscript with an explicit reference to the comparison proof in the same package and without a priority claim.
