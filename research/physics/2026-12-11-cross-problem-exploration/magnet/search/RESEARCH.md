# Problem 98: coherent zero-sum corrections and a bounded search

**The required ground-state theorem at `(g,h)=(0.63,0.09)` remains open in this work.** We obtained exact local operator identities and tested an enlarged certificate family. Every target candidate tested had a negative local eigenvalue. The final result is exploratory progress, with no improvement of the previously published positive endpoint `g=.615790` at `h=.09`.

## The physical target and the prior family

For `T_i=S_{i,1}+S_{i,2}` and the triplet projector `Q_i=T_i²/2`, write

\[
(H-E_D)/J=D+gB+hV,\qquad D=\sum_iQ_i,\qquad E_D=-3NJ/8.
\]

The registered target is an exact certificate on all sufficiently large even periodic boxes, including unequal periods. The normalized physical orbit maps a single `Q_i` to `D`, a directed planar triangle `T_i·S_{j,a}` to `B/2`, and a vertical `T_i·T_j` exchange to `V`.

[Issue 505](https://github.com/OpenRSI-Foundation/physics-commons/issues/505) reports a uniform certificate through `.615790` and an exact ceiling below `.615793683086` for a specified family with its twenty-spin parent frozen. We use its [immutable proof and input revision](https://github.com/DTitovAI/physics-commons-research/blob/aa5f23e340e59e99b2567847d2fab73d1ba887b1/problem-98-four-dimer/proof.md). That ceiling concerns a local proof family, not the physical phase boundary.

Our final variable family retains all old free corrections: eight independent dimer charges, 15 face occupation values, eight face exchanges, 24 spectator-conditioned face exchanges, and 15 independent four-triplet occupation differences. It adds 16 coherent or formerly frozen directions and the coupling shift, for 87 variables. The exact column layout is in `variable_layout.json`.

## Exact operator progress

In the pinned bulk's declared dimer order, define

\[
P=Q_5(T_3\cdot T_4)(T_6\cdot S_{2,1}),\qquad
R=P-Q_0(T_2\cdot T_1)(T_4\cdot S_{3,1}).
\]

The physical symmetry `gamma(x,y,z)=(y,1−x,1−z)` maps the positive seed to the negative seed. Thus `R=P−gamma(P)` has an exactly zero complete symmetry/translation orbit. This identity is established before passage to any finite torus. Its 14-site support has spans `(3,3,1)`, so it embeds injectively for every period at least four. A disjoint spectator `Q` annihilates the local singlet product in each seed. Spin addition and disjoint support give `||R||≤4`.

Its 576 rational Pauli coefficients include 432 words with support on five dimers in the pattern `(1,1,1,1,2)`. These are absent from single exchanges with scalar occupation spectators and from ungated two-exchange products. The direction has actual occupation coherence: it fails to commute with `Q_2,Q_3`. In addition, freeing a previously fixed controlled-triangle coefficient legitimately enlarges the variable family even though its Pauli words already appeared in the frozen parent.

`verify_zero_orbit.py` reconstructs the rational dictionary independently. `verify_selected_directions.py` verifies all 16 selected directions: zero orbit, finite periodic support, spectator-projector vacuum annihilation, and preservation of the passive occupations `Q_1,Q_4,Q_7` used by the numerical blocks. Both use only the Python standard library and reject `python -O`. These are exact identity checks; they do not prove positivity.

## What the numerical experiment found

Three initial alternative cells had cut-relaxation ceilings below `.63`; none improved the prior endpoint. Pricing coherent differences against the old 71-ray functional produced four directions that made those 71 necessary tests feasible at `.63`. Rechecking actual local spectra produced negative directions, showing why the initial ray relaxation was insufficient.

We then retained the complete old correction family, removed coefficient bounds, and adaptively priced 98 gated-product differences and 60 controlled-triangle differences against each updated separating functional. Three rounds added four directions each. Deterministic seeds and all solver parameters are recorded in the JSON reports.

| Stage in the final run | Variables | Necessary rays | Numerical necessary ceiling |
|---|---:|---:|---:|
| Four initial additions, after spectral cuts | 75 | 187 | .6240010461812212 |
| First adaptive addition and cuts | 79 | 247 | .6237608271889707 |
| Second adaptive addition and cuts | 83 | 337 | .628299974145646 |
| Third adaptive addition and cuts | 87 | 367 | **.628501705626766** |

The last target candidate had a local minimum eigenvalue `−.2121447002162823`; the largest eigensolver residual in that pass was `1.3196757075498294e−8`. The next fixed-target LP was infeasible. The final unbounded necessary-ray ceiling uses 87 nonnegative multipliers with cancellation residual `1.5215035828464174e−11`.

The rise in a necessary ceiling shows that a richer variable family can evade earlier functionals. It is **not a certified physical stability improvement**. The resulting floating separation also is **not an exact rational obstruction** to this family. The finite constraints, active multipliers, all 38 active new spectral vectors, and provenance for the 49 active published integer rays are saved. They permit a compact audit without rerunning the eigensolver; the complete search can also be rerun from pinned inputs.

## Reproducibility and limits

An independent normalization comparison detected an early NumPy `sqrt(int8)` calculation that had silently produced `float16`. The affected outputs were invalidated and excluded from this packet. Corrected code explicitly converts to `float64`. Independent two-spin constructions then agreed within `4.44e−16`, the full published-ray feature comparison within `1.62e−14`, and the old family ceiling was recovered inside its published exact enclosure. The rational orbit identities were unaffected by this correction.

No enormous sparse-matrix cache or third-party source tree is included. `input_manifest.json` pins every external input by repository, commit, path, Git blob SHA, and SHA256; `fetch_inputs.py` validates both original and prepared bytes. The sole preparation edit changes one local import. The complete Apache license accompanies the manifest. NumPy/BLAS differences and degenerate eigenspaces can change later cut vectors despite fixed seeds, so the recorded hashes and exact arithmetic checks are the stable fingerprints.

The closest physical precedents are the [Chen–Büttner projection construction](https://arxiv.org/abs/cond-mat/0201003) and [Vlaar–Corboz's numerical study of the alternating stack](https://arxiv.org/abs/2302.07894). Neither turns these failed local searches into a phase-boundary statement. A new complete result would still require an actual positive local decomposition at `.63,.09`, followed by exact coefficient and all-volume verification. The present packet supplies reproducible ingredients and identifies a richer coherent search space; it does not supply that missing certificate.
