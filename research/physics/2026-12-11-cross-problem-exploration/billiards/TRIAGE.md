# Mathematical physics and nonlinear dynamics: bounded completion scout

**11 December 2026. Outcome: no complete landmark or grand-challenge solution was established.** The most concrete result is an exact obstruction to an unrestricted low-regularity inverse estimate in the proposed route to PC-2815, together with a precise description of what remains to be proved. This is a research note, not a full solution submission.

## Selection and evidence

The supplied catalogue contains 141 high-tier entries: 65 `partially_resolved`, 58 `open`, 15 `disputed`, two `equivalent`, and one `solved`. Its separate `tier_status_counts` metadata describes the complete 1,953-entry source catalogue and must not be used as the counts of this 141-entry selection.

This scout selected entries whose **primary field** is `mathematical_physics` or `nonlinear_dynamics`: 21 entries, comprising 15 mathematical-physics and six nonlinear-dynamics entries. Their statuses are 15 partial, five open, and one disputed. Another 54 entries carry one of these subjects as a secondary field; those overlap the other agents' assignments and were not subjected to a second independent full triage here. Status labels below are the catalogue's labels, not independent certification of either solutions or continued openness.

The exact 21 statements and their supplied source lists are preserved in `selected_statements.json`. The source is [commons_founding.json](https://github.com/OpenRSI-Foundation/openrsi-physics/blob/main/data/commons_founding.json), fetched at blob `d2e87be58171659c87ff0433c083f5bcbcb787f3`. The broader owned-problem snapshot was also inspected for finite benchmarks and known partial submissions. In particular, finite central-configuration enumerations, finite-graph Kuramoto benchmarks, and Thomson configurations do not answer their unrestricted parent problems.

## Ranked shortlist

| Rank | Problem | Why it was promising | Exact boundary of the existing progress | Bounded outcome |
|---|---|---|---|---|
| 1 | PC-2815: C² billiard collar rigidity | A new smooth rigidity claim leaves a sharply identifiable regularity bridge. Geometry, twist-map theory and inverse estimates provide genuinely different routes to test. | The September 2026 preprints start with a C∞ table of positive curvature. The companion removes a leaf-smoothness assumption but retains the smooth boundary. | Positive curvature follows from the existing Mather obstruction. The C²-to-smooth bridge remains. Three proposed routes were examined; exact formulas identify why unrestricted inversion and abstract action-angle theory do not complete it. |
| 2 | PC-613: deterministic, unregularized 3D Coulomb mean-field limit | A recent duality method proves a nearby 2D result and permits a transparent exponent test of whether the 3D force fits. | The exact 3D Coulomb force remains outside the deterministic integrability/regularity threshold; cutoff results retain an N-dependent regularization. | The exponent check blocks a direct application. No new concentration estimate or cutoff-removal argument was obtained. |
| 3 | PC-2808: Pólya counting bound for arbitrary finite-volume domains | An explicit epsilon-loss estimate and complementary-domain counting identity suggest two possible limiting arguments. | The epsilon-loss theorem has a spectral threshold diverging as epsilon tends to zero; its stated regularity class is also narrower than arbitrary finite-volume open sets. | Neither fixing an eigenvalue and taking epsilon to zero nor subtracting counts in a tiling domain supplies the missing bound. No counterexample or full proof was found. |

### Why the Coulomb transfer does not work

For the three-dimensional Coulomb force, |K(x)| is proportional to |x|⁻². Local Lᵖ integrability requires p<3/2. In the inspected deterministic duality theorem the force exponent is p=2d/(d+2γ). At d=3 the necessary inequality p<3/2 becomes γ>1/2, whereas the permitted deterministic threshold is

\[
\gamma<\frac{19-\sqrt{265}}{16}<\frac12.
\]

The source also explicitly identifies the failure of the relevant endpoint negative-Sobolev regularity for the 3D Coulomb kernel. This is an obstruction to that direct transfer, not a nonexistence theorem for the desired mean-field limit. [Duerinckx–Jabin, v3](https://arxiv.org/html/2608.04104v3). A separate 2026 particle result retains a cutoff of order N^{-5/12+σ}; its hypotheses cannot be silently replaced by the exact force. [Feistl-Held–Pickl](https://link.springer.com/article/10.1007/s10955-026-03687-y).

### Why the Pólya limit does not close

The inspected theorem gives an epsilon-loss bound only above a threshold Λ chosen through an expression of the form

\[
\frac{A_\Omega}{\sqrt\Lambda}
\left[\frac\pi2+5n^2\pi\log_2\left(\frac{10\,\mathrm{width}(\Omega)\sqrt\Lambda}{\pi}\right)\right]
=\varepsilon.
\]

Thus Λ diverges as epsilon vanishes. It gives no epsilon-uniform assertion at a fixed eigenvalue. The alternative decomposition inside a tiling domain requires a sufficiently strong lower counting bound on the complementary domain, which is not supplied by the decomposition itself. These are failures of the proposed deductions, not disproofs of Pólya's conjecture. [Jiang–Lin, v4](https://arxiv.org/html/2507.04307v4).

## Disposition of all 21 primary-field entries

| ID | Target as scoped in the supplied statement | Triage decision |
|---|---|---|
| PC-141 | Continuum Yang–Mills existence with a mass gap | No concrete route from the cited partial constructions to the complete axiomatic continuum theory identified in this bounded scout. |
| PC-142 | A genuinely interacting four-dimensional QFT | Finite lattices or lower dimensions would leave the stated target intact; not selected. |
| PC-146 | Continuum color confinement in pure Yang–Mills | Open sibling with a larger construction gap; no complete route identified. |
| PC-572 | Planar Anderson localization at every positive disorder | Small-disorder and all-energy quantifiers prevent a restricted localization result from completing it. |
| PC-573 | 3D Anderson linear mean-square displacement at fixed weak disorder for all large times | A weak-disorder scaling limit would not establish the fixed-disorder, arbitrarily-long-time claim. |
| PC-579 | The sharp 3D γ=1 Lieb–Thirring coefficient | Closely related to PC-2802; improved constants remain partial. No sharp optimizer argument found. |
| PC-588 | BCC crystallization of 3D jellium | Periodic lattice comparisons do not control arbitrary configurations; not selected. |
| PC-606 | QUE for every eigenfunction sequence on negatively curved manifolds | Density-one quantum ergodicity and arithmetic subclasses do not meet the every-sequence claim. |
| PC-613 | Exact 3D Coulomb deterministic mean-field dynamics | Rank 2; direct transfer fails the explicit force-regularity threshold above. |
| PC-681 | Finiteness of planar central configurations for every fixed positive mass vector, N≥5 | Numerical enumerations and generic-mass theorems do not address every exceptional mass vector. |
| PC-684 | A uniform finite limit-cycle bound depending only on polynomial degree | Catalogue labels disputed; no accepted completion inferred from that label. Not selected. |
| PC-1138 | A computable finite upper limit-cycle bound by degree | More than a finite calculation for a chosen vector field is needed; no effective global bound obtained. |
| PC-1140 | Dense Arnold diffusion in the analytic, strictly convex, autonomous setting, for all sufficiently small perturbation scales | The inspected Chen–de la Llave result concerns an a priori unstable setting; it does not supply the stated a priori stable conclusion. |
| PC-1592 | Periodic Reeb orbit for every contact form on every closed contact manifold in dimension≥5 | Results for restricted contact classes cannot be substituted for the universal statement. |
| PC-2802 | Sharp fermionic kinetic-energy constant in every d≥2 | Same sharp-constant obstacle as PC-579, with broader dimensions. |
| PC-2808 | Exact Dirichlet counting bound for every finite-volume Euclidean domain | Rank 3; epsilon-limit and complement-counting routes do not close the gap. |
| PC-2815 | C² convex billiard with a full caustic collar must be an ellipse | Rank 1; pursued in detail in `BIRKHOFF_REDUCTION.md`. |
| PC-3299 | Exact Lieb–Thirring constants for all d≥2 and 0<γ<3/2 | A larger range of exponents makes this less sharply actionable than its γ=1 sibling. |
| PC-5581 | A positive-density failure of C∞ for the quantum UEG energy | Numerical phase competition alone would not prove the required singularity. |
| PC-5946 | Cʳ closing for r≥2, with a periodic orbit through the specified recurrent point | A C¹ perturbation result or an orbit merely near the point would not meet the supplied quantifiers. |
| PC-6135 | Generic-potential zero-temperature crystallization | Special potentials, lattices, or finite clusters do not establish the claimed generic and thermodynamic scope. |

These screening decisions are based on the exact statements and selected primary-source inspections, not on independent complete literature reviews of all 21 fields. The inspected Arnold-diffusion source is [Chen–de la Llave](https://arxiv.org/abs/2103.03847); only its abstract and scope were used.

## Community search and submission status

Read-only GitHub issue searches in `OpenRSI-Foundation/physics-commons` returned no results for the exact strings `"PC-2815"`, `"PC-613"` or `"PC-2808"`. Additional title queries `billiard in:title`, `caustic in:title` and `"Pólya" in:title` returned no matches. A `"Vlasov" in:title` query returned accepted issue [369](https://github.com/OpenRSI-Foundation/physics-commons/issues/369), concerning an Einstein–Vlasov compactness interval and not the exact Coulomb target. The snapshot is preserved in `github_search_snapshot.json`.

This is a bounded repository search, not proof that no relevant submission exists under different terminology or identifiers. The parent-provided `community_progress.json` snapshot contained three accepted high-tier entries, 118, 186 and 3084, rather than a new completion of these three shortlisted problems. No issue, comment, pull request or submission was created by this scout.

## Deliverable and next mathematical step

The finished contribution is the exact circle-resonant derivative

\[
\dot w_j(x)=\frac{6q}{q^2-1}j(q-j)\sin(qx),\qquad
q\ge3,\quad w_0=w_q=0,
\]

for the fixed-endpoint stationary mesh of the actual normalized billiard action. Its largest magnitude grows as 3q/2 while the normalized curvature variation has supremum one and the induced support-function variation has uniformly bounded C² norm. This invalidates an unrestricted, q-uniform low-regularity replacement for the source's smooth mesh estimate. It is not a counterexample to billiard rigidity: the full integrability constraints remove the same resonant tangent directions.

The viable remaining route is to derive and use the simultaneous rational-action constraints at C² regularity before solving the ill-conditioned mesh problem, obtaining an actual gain in regularity of h+h″. The weak-KAM and string-construction results inspected here do not themselves give that gain. The accompanying diagnostic is reproducible and is clearly labeled as formula checking, not formal theorem verification.
