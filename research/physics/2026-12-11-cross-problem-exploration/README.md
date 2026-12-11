# Cross-problem exploration: exact route tests and a new dimer correction

**11 December 2026. No additional landmark or grand-challenge problem is claimed solved in this pass.** The completed outputs are explicit proofs about proposed routes, a fresh finite-matrix Lean certificate, and a new exact operator direction for a frontier ground-state search. These distinguish changes that genuinely escape an earlier obstruction from changes that merely repeat the same method.

The broad screen used the current public catalogue: **141 high-tier entries, comprising 13 landmark and 128 grand-challenge entries; 65 are marked partially resolved**. These are counts of catalogue entries, including related or equivalent formulations, not a claim to have audited 141 research proofs. `catalogue_screen.json` records actual inspection depth: 108 catalogue screens, 22 target reads, 7 target/source reviews, and 4 investigations with calculations. We also investigated the separately listed frontier Problem 98 because its exact completion criterion is particularly clear.

The full source catalogue had 1,953 entries when retrieved, Git blob `d2e87be58171659c87ff0433c083f5bcbcb787f3`. Status labels were checked against community contributions. In particular, the stated Rydberg exposure threshold in Problem 73 already has contributions reporting stronger bounds, and our original PC-3084 thermal-chaos counterexample is already accepted. Neither was counted as a new completion here. Catalogue metadata and AI review labels are not independent scientific validation.

## The five focused investigations

| Target | Approach tested | Completed outcome | Remaining full-target obligation |
|---|---|---|---|
| Frontier Problem 98: 3D orthogonal-dimer ground state | Enlarge a local certificate using the old obstruction to guide new operators | An exact 14-spin, five-dimer-coherence correction outside the old variable family; independent orbit and support checks | A positive local certificate at exactly `(g,h)=(0.63,0.09)` on every required box |
| PC-2815: C² billiard rigidity | String smoothing, weak-KAM regularity and a lower-regularity version of the smooth proof | Exact resonant mesh-response formula and explicit failures of the proposed shortcuts | A regularity gain using the full Euclidean billiard caustic constraints |
| PC-254: area law beyond two dimensions | Extend the two-dimensional proof's geometry and information cancellation | Exact three-family counterexample, missing-information identity and scanner scaling obstruction | New joint-information/geometric estimates for general gapped Hamiltonians in D≥3 |
| PC-1134: mechanical Fourier law | Turn a deterministic driven conductor into an autonomous Hamiltonian one | General energy/ensemble and one-way-coupling obstructions, with a quantitative stabilized-lift test | A thermal autonomous conductor and the required conductivity limit |
| PC-1038: cold dense QCD simulation | Transfer distinguishability bounds to additive-pressure estimation | All-estimator sample lower bound for a precisely specified phase oracle, plus decisive counterexamples to overgeneralization | A hard family inside the stated physical QCD class with the correct access model |

## 1. A genuine enlargement of the magnet certificate family

The public target requires an exact local sum-of-squares certificate at `J′/J=0.63`, `J″/J=0.09`. The latest inspected [community contribution #505](https://github.com/OpenRSI-Foundation/physics-commons/issues/505) reports a general-box endpoint `g=0.615790` and an obstruction for an enlarged but still specified local correction family. Its site review is partial; we did not independently replay its complete Gram certificate.

We first tested three different small mixed-layer cells. Their numerical necessary bounds did not approach the target. We then used the prior separating functional to identify operators to which that obstruction is sensitive. An initially promising controlled-triangle correction was already present with a fixed coefficient in the old parent operator. Releasing that coefficient is a valid enlargement of the *variable* family, although it is not a new operator basis. We subsequently constructed a direction outside the entire inspected variable span.

In the pinned physical indexing, let `T_i` be the total spin of dimer `i`, `Q_i` its triplet projector, and `S_{i,1}` its second spin. Define

\[
P=Q_5(T_3\cdot T_4)(T_6\cdot S_{2,1}),
\qquad
R=P-g(P),\qquad g(x,y,z)=(y,1-x,1-z).
\]

The factors in each seed act on distinct dimers and commute. The operator is Hermitian, SU(2)-invariant, and annihilates the singlet product. The exact physical orbit average of `R` is zero, so adding it changes a local certificate without changing the reconstructed Hamiltonian. This identity holds on every even periodic box whose sides are at least four, including unequal side lengths.

Two independently written rational-arithmetic checkers confirm all 576 Pauli terms, the physical orbit normalization, and the 14-site support. The support spans `(3,3,1)`, proving injectivity on every required box. Of its terms, 432 involve five full dimers. Every variable bulk term of the inspected old family involves at most four, proving that this correction escapes that family's entire variable linear span. Nonzero commutators with two triplet projectors separately show that it cannot be expressed as a function of dimer occupations.

This is a completed exact operator result, **not a positive-semidefinite certificate**. A floating-point necessary-constraint screen at the target passes after adding new directions, but the first candidate then has a lowest local eigenvalue near `−0.431`. We continued with full spectral tests, removed the artificial coefficient bounds, and used the newly exposed failure states to generate further corrections. Three adaptive rounds ended with 87 variables and 367 necessary ray constraints. The final unbounded numerical ray relaxation has a coupling ceiling of approximately `0.6285017056`, below the required `0.63`. Its final target candidate had a negative local eigenvalue near `−0.2121`.

That ceiling is an upper limit reported by a numerical relaxation of this chosen certificate family. It is not an achieved ground-state lower bound, a rigorous exclusion certificate, or a claim that the physical ground state changes there. No tested target candidate passed positivity and no new physical stability endpoint was certified. The optional search report preserves the rejected routes and numerical qualifications in [magnet/RESEARCH.md](magnet/RESEARCH.md).

Read [the independent operator review](independent_review/REVIEW_ZERO_ORBIT.md). The exact data and standalone checker are in `magnet/`. The general idea of using symmetry differences as zero-sum corrections is established; the claim here is an explicitly verified new direction relative to the particular inspected family, not priority for that general method.

## 2. Billiards: the missing regularity is a real mathematical step

The catalogue's target assumes a C² boundary, whereas the inspected smooth-rigidity manuscripts start with substantially stronger boundary regularity. Existing results remove a zero-curvature concern, but do not supply the missing smoothness. A single caustic does not suffice, and the inspected weak-KAM results give finite regularity rather than the needed infinite gain.

We computed the response of the actual normalized billiard action to a high-frequency curvature perturbation. For `q≥3`, fixed endpoint mesh displacements satisfy

\[
\dot w_j(x)=\frac{6q}{q^2-1}j(q-j)\sin(qx).
\]

Its maximum grows as `3q/2`, even though the input variation has supremum one and the induced support-function variation has a uniformly bounded C² norm. In the smooth proof's scaled mesh norm the response grows at least as `3q³/2`. This defeats a proposed uniform unrestricted low-regularity estimate.

Crucially, the full caustic constraints exclude these resonant tangent directions. The calculation does not disprove billiard rigidity. It identifies why the integrability constraints must be used before or together with the inverse step. A separate abstract integrable twist map shows why action-angle theory alone cannot supply the entire bootstrap; it is expressly not a Euclidean billiard counterexample.

The derivation received an independent review and a direct nonlinear-action numerical check, in addition to the symbolic calculation. See [BIRKHOFF_REDUCTION.md](billiards/BIRKHOFF_REDUCTION.md) and [the review](independent_review/REVIEW.md).

## 3. Area laws: our earlier quantum code exposes a missing term

The two-dimensional proof combines two geometrical families using an entropy cancellation. We tested the proposed replacement by three families against the established quantum secret-sharing code used in our earlier black-hole information audit.

For its four-qutrit purification, each family individually has zero mutual information with the exterior, yet the exterior entropy is `log 3`. Thus simply adding a third family invalidates the proposed cancellation. For a pure state on an exterior `B` and `k` families, the exact identity is

\[
2S(B)=\sum_f I(B:A_f)+\operatorname{DTC}(A_1{:}\cdots{:}A_k)
-\operatorname{TC}(A_1{:}\cdots{:}A_k).
\]

The last two quantities measure different forms of multipartite correlation. They coincide for two families, but their difference carries all of the exterior entanglement in the three-family example. A valid higher-dimensional extension would need to control that missing term, obtain stronger joint information bounds, or retain an appropriate two-family construction.

Separately, copying the scanner's row parameter and collar exponent to higher-dimensional cubes makes its own all-depth row condition inconsistent at large scales. This is a failure of that unchanged parameterization, not a theorem against redesigned scanners or an area-law counterexample.

The exact reduced-matrix identities and scalar bookkeeping compile in Lean with all **20 named declarations** audited and no extra axioms beyond the standard three. The entropy interpretation and general dimensional argument remain written proofs. See [AREA_LAW_ROUTE_AUDIT.md](area_law/AREA_LAW_ROUTE_AUDIT.md).

## 4. Heat conduction: preserving trajectories does not preserve thermal energy

The Canestrari–Liverani–Olla result proves a heat-equation limit for a chain driven by a prescribed chaotic force, with a size-dependent fast scale. We tested whether Hamiltonian embeddings could complete the autonomous mechanical target.

A general geometric lemma gives the central problem: a Hamiltonian preserved on a connected invariant isotropic submanifold is constant there. The cotangent zero-section construction therefore reproduces the desired trajectories while failing to identify the original varying thermal energy with the lifted Hamiltonian. That section also has zero ordinary positive-temperature Gibbs probability.

Adding a quadratic momentum term can make the partition function finite, so an unrestricted impossibility claim would be false. But for that stabilized lift, the conditional thermal velocity is a centred Gaussian rather than the prescribed drift, at every mass and temperature. We derived an explicit uniform probability bound for being close to a nonzero prescribed drift. The note also checks exact one-way canonical coupling, ideal clocks, the magnetic Jacobi identity and the order of limits.

These are route obstructions with stated assumptions, not a universal no-go theorem for Hamiltonian heat conduction. Close existing embedding literature is credited. See [HAMILTONIAN_LIFT_AUDIT.md](qcd_and_heat/fourier/HAMILTONIAN_LIFT_AUDIT.md).

## 5. QCD: an oracle lower bound needs an actual physical reduction

For independent hidden Bernoulli phases with exponentially small positive means, we prove an exponential sample lower bound for **every** bounded-budget randomized estimator of additive pressure, using a two-hypothesis affinity argument. It does not merely analyze the sample mean.

Two exact examples show why this cannot be advertised as a QCD completion. A unit complex phase can reveal its exponentially small mean in one sample through its real part. Separately, a local signed product can have exponentially small average sign while its partition function is exactly elementary. The hard oracle must therefore be realized within the stated QCD family, with an access model that includes the information a real algorithm can use. That reduction is absent.

A proposed transfer of our earlier finite-width Chernoff result to Gaussian Hubble-distance likelihoods also fails its domain condition: distinct Gaussian means give an unbounded log-likelihood ratio. Exact Gaussian affinities remain useful conditional diagnostics; they do not settle the physical Hubble tension. See [PHASE_ORACLE.md](qcd_and_heat/PHASE_ORACLE.md).

## Verification, publication and research status

[REPRODUCE.md](REPRODUCE.md) describes the eight-stage bounded replay and the separate optional numerical search. [GitHub Actions run 48818521936](https://github.com/WillyNilsson/open-math-agents/actions/runs/48818521936) passed all eight stages at source commit `c0a6e9fe7e24fc5859b845938b93bf34bf159597`: all 32 frozen files matched, sources remained unchanged, and the fresh Lean build audited all 20 declarations with zero compiler warnings. [The hosted receipt](evidence/hosted_validation.json) and downloaded diagnostic outputs retain the evidence. The optional adaptive numerical search is separate from those eight verification stages.

The source manifest freezes the files used by that replay. Independent AI-agent review is explicitly labeled; it is not human expert review. Known constructions and existing results retain their original attribution. [NEXT_EXPERIMENTS.md](NEXT_EXPERIMENTS.md) gives the surviving completion routes and concrete reasons to stop or redirect each one.

This package is published as exploratory research. It is not submitted as a completed solution of any newly investigated catalogue target. The research log is an activity summary, not a replacement for an original full AI trajectory. The exact completion gates remain visible in the table so that a later continuation can build on the calculations without inheriting an exaggerated status.

ChatGPT performed the research, calculations, code, formalization and internal reviews. Willy Nilsson directed the project. Original code is Apache-2.0 and original explanatory text is CC BY 4.0, consistently with this repository. Third-party inputs retain their own licenses and provenance.
