# Verification status at initial publication

The written statements in the two research notes include complete lower and upper arguments in their specified model classes. They have not yet been independently peer reviewed. No novelty priority or acceptance is asserted.

## Numerical diagnostics

The ring workflow passed, including 585 exhaustive short words at N=4, 73 independent direct-matrix comparisons, 3,000 thermal word comparisons, maximal witness contrast for N=4,6,8,10,12, and four example signed graphs. The isospectral single-probe workflow passed for m=1,2,3,4,5,8,11,16, including 3,200 thermal arbitrary-word comparisons. These are floating-point diagnostics, not proofs of universal quantifiers.

## Formalization scope

The initial public package is the analytic proofs and reproducible scripts. Companion Lean formalization is maintained separately. At this snapshot the actual ring finite-matrix word, cut-gauge, support and matching witness proofs, the finite thermal algebra, the Fourier cancellation, and the finite-dimensional reachable-space arguments have formalization targets. Earlier independent finite-correlation compression and four-point matrix modules passed compilation and axiom audits (235 and 248 declarations including dependencies respectively); that does not verify the new physical hierarchy. The new ring and Fourier build corrections are pending at the initial publication snapshot. Do not equate the complete written proof with a completed Lean audit.

The public scripts are independent of any benchmark checker or gated input. See log.md for the development and limitations.

## Update: verified Fourier and word-dimension modules

The private clean-build and axiom-audit workflow 48788483684 (source commit b657757322484c82264d38d0b847c73e19223d18) passed, auditing 260 declarations including the 248-declaration inherited baseline. In particular `shifted_harmonic`, `shifted_fourier_features`, `first_harmonic_difference` and `finite_word_equivalence` compiled and used only propext, Classical.choice and Quot.sound. Exact copies of the three source modules and pinned dependency files are included in lean/. To reproduce the subset, run `cd lean && lake build`. The extracted public subproject has not separately undergone CI. The physical selector-to-polynomial bridge and the complete ring and thermal statements are still written proofs, not fully Lean-verified. The optimal thermal contrast diagnostic additionally passed 231 cases (maximum absolute error 1.16e-14).

## Update: full infinite-temperature ring hierarchy verified

The actual finite matrix theorem `PhysicsResearch.Hierarchy.exact_ring_hierarchy`, including `probe_evolution` and `ring_witness_operator`, passed the pinned private build and axiom audit at cc64101dd2babcfbcfc77fd7f1e3b27b09132e19, workflow 48796943290. The audit covered 319 declarations including inherited dependencies and found only propext, Classical.choice and Quot.sound. Exact source copies are included in lean/. The extracted public subproject has not separately undergone CI. The exact general graph, sharp thermal optimum and single-probe physical assembly remain written proofs, not fully Lean verified. This supersedes the earlier pending ring status.
