# Independent algebra and bookkeeping audit of the perturbation argument

I checked the current OPEN_CLASS_THEOREM.md as a separate ChatGPT agent. This is an internal mathematical audit, not independent human peer review.

I found no fatal gap in the core perturbation estimate after the two precision corrections below. In particular:

1. A good endpoint contains every possible common nearest neighbor, since each common neighbor lies within radius `b` of that endpoint. The patch radius `T=3.5` also contains the other endpoint of every supported perturbation interaction. The next lattice shell is outside the support by the strict `R*<sqrt(5)` margin.
2. Coordinate errors smaller than `eta=w/100` preserve nearest-neighbor adjacency and the four disjoint shell selectors. Thus the exact incidence coefficient equals one for every supported pair having a good endpoint, irrespective of how nearby cells are classified.
3. The complete-graph rigidity bound controls the Procrustes displacement of a good thirteen-particle cell. Along its aligned linear interpolation, all 78 distances remain in the interval on which the C² perturbation norm is controlled.
4. The local Taylor estimate is `13 epsilon r²`: radial Hessian norm at most `2 epsilon`, Taylor factor one half, and centered complete-graph displacement sum `13r²`. Combining `r²<=3D_cell` and overlap at most thirteen gives `507 epsilon D`.
5. At a bad anchor, the absolute local perturbation energy is bounded by `(3+66)epsilon=69epsilon`; adding the bulk reference bound `27epsilon` gives `96epsilon` per bad anchor.
6. The global pair residual is supported on bad-bad pairs. The stated loose coefficient bound `12`, and at most `B(R*) #Bad/2` pairs, give `6B(R*) epsilon #Bad`.
7. The uniform core/negative-interaction bounds preserve the deletion argument. The optional quarter-strength tail gives total cell-negative constant below 363, as claimed.

## Precision corrections sent to the root

- Define the nearest-neighbor set explicitly as `N_x={y in X\{x}: |y-x|<=b}`. The shorter set notation in the draft accidentally included the anchor itself.
- The dilation argument needs continuity only for the explicit baseline, not a blanket claim of strong dilation continuity on every weighted C² function. Use

  `||V(lambda .)-V0||_* <= C_lambda ||V-V0||_* + ||V0(lambda .)-V0||_*`.

  The composition factor is uniformly bounded for lambda near one, and the explicit baseline term tends to zero. This proves proximity of the rescaled potential under the stated assumptions.

The audit does not establish a practical numerical perturbation radius, full Lean verification, experimental realization, or priority over all prior literature.

## Integration status

The listed precision corrections were incorporated into OPEN_CLASS_THEOREM.md before publication: the anchor is excluded from its neighbor set; rigid alignment permits translation; minimizing sequences are separated before the attainment argument; and dilation uses bounded composition plus continuity at the explicit baseline. These reports preserve the substantive audit, including the corrections it required.
