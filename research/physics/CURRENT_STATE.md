# Current Physics Commons research state

**Updated 11 December 2026.** Repository `WillyNilsson/open-math-agents`, research branch `pc3084-lean-verification-20261210`.

The latest continuation is [the exact quantum affinity range and spectral-width bounds](2026-12-11-exact-affinity-range/README.md). Its [publication record](2026-12-11-exact-affinity-range/PUBLICATION.json) identifies the source and build status. The completed state-range, centered-Gibbs and scalar-Chernoff work contributes **15 new proof modules and 180 named declarations**, all locally rebuilt and independently rebuilt on GitHub Actions, with exhaustive axiom audits and zero Lean compiler warnings. Every allowed affinity/second/fourth-moment triple is now formally realized by commuting faithful four-dimensional states. The aggregate has 20 stages and 133 frozen inputs; [hosted run 48797896112](https://github.com/WillyNilsson/open-math-agents/actions/runs/48797896112) passed every stage with no source drift, at source `218e918a72199090028be41cbbe7aad8a7308823`. A separate [Chernoff manuscript](2026-12-11-exact-affinity-range/chernoff/CHERNOFF_THEOREM.md) gives complete written proofs of the inequality stated as the 2011 Reeb–Kastoryano–Wolf conjecture and a stronger logarithmic-width bound, using cited established quantum theorems. The scalar ingredient has an exact prior formulation in Furuta (2004); the quantum results are explicit consequences of established theorems. Priority for those formulations and external review are unestablished. The [consolidated supplement](https://github.com/OpenRSI-Foundation/physics-commons/issues/483#issuecomment-7623230623) was posted after successful hosted verification.

The preceding [moment/affinity/degree package](2026-12-11-moment-affinity-degree/README.md), source `7592cdca052c53521541e4b096f758507b99389f`, passed [hosted run 48784349932](https://github.com/WillyNilsson/open-math-agents/actions/runs/48784349932), all 15 stages and 103 frozen files, with no source drift. Its [supplement](https://github.com/OpenRSI-Foundation/physics-commons/issues/483#issuecomment-7620947022) was posted. Its historical evidence is preserved.

The preceding source `535777043559c9e93f3ce2130024245b2a3ff4c4` passed [hosted run 48775119386](https://github.com/WillyNilsson/open-math-agents/actions/runs/48775119386), with all 11 then-current stages and all 89 frozen files matching. Its [supplement](https://github.com/OpenRSI-Foundation/physics-commons/issues/483#issuecomment-7619448651) was posted. The earlier rank/local/entropy continuation `1d8e71bf00ecafeca54b7cf68853c593a28329e6` also passed its exact-source hosted rebuild.

## Submitted challenge results

| Target | Observed venue status at the recorded check | Evidence |
|---|---|---|
| PC-252, finite 27-qubit spectral barrier | Accepted as **Checker-accepted**, A/L3, score 328861; enclosure [0.327593J,0.328861J] | [Decision](https://github.com/OpenRSI-Foundation/physics-commons/issues/503#issuecomment-7617722508) |
| PC-253, finite 15-qubit syndrome barrier | Accepted as **Checker-accepted**, A/L3, score 4; exact barrier 4 | [Decision](https://github.com/OpenRSI-Foundation/physics-commons/issues/501#issuecomment-7616918096) |
| PC-3084, registered all-size thermal-growth counterexample | **Accepted as Audited**, with contributor credit; expert evaluation announced as a future step | [Decision](https://github.com/OpenRSI-Foundation/physics-commons/issues/483#issuecomment-7620048795), [checker A/L3](https://github.com/OpenRSI-Foundation/physics-commons/issues/483#issuecomment-7616782493) |

The finite memory targets do not settle thermodynamic self-correction. PC-3084 addresses the exact registered quantitative growth-window condition. Neither compilation of a continuation nor posting a supplement establishes external acceptance of the additional results.

## Newly completed formal work

The previous two explicit thermal formalization targets are complete. The new kernel proof establishes convexity of `(1-sech(sqrt y))/y` with value 1/2 at zero, using finite derivatives and filled derivative slopes. The fourth-moment matrix theorem removes the bandwidth assumption and proves actual Hermitian two-level attainment for every feasible positive moment triple. The state-pair package proves arbitrary faithful-state affinity lower bounds and an upper bound using the correctly ordered fourth modular moment. The abstract Clifford-tail package proves an exact attained operator-norm minimum over an entire complex comparison subspace.

That preceding package contributes 35+39+75+10=159 named declarations. The current range/centered/scalar-Chernoff package adds 57+39+13+51+20=180. These counts include definitions and supporting lemmas; audit modules are excluded. The [unified registry](2026-12-11-rank-local-entropy/THEOREM_REGISTRY.md) contains exact assumptions, theorem names, hashes, local/hosted evidence and unresolved broader questions. Historical package identities are preserved.

## New written completions and exploratory connections

The [exact state-affinity range theorem](2026-12-11-moment-affinity-degree/FAITHFUL_STATE_ATTAINABLE_RANGE.md) proves the entire attainable interval at fixed second/fourth moments when arbitrary finite dimension is allowed. The upper endpoint has a faithful qubit realization; a faithful four-state family approaches the unattained lower infimum. The latest formal package now proves strictness, actual state-pair realizations, every endpoint case and interpolation. The new construction realizes the entire range in a fixed four-dimensional commuting system.

The [all-time chain theorem](2026-12-11-moment-affinity-degree/exploration/DEGREE_TAIL_THEOREM.md) identifies exact original-degree operator-norm tails and normalized orbit distances, then combines reflection symmetry, actual Gibbs response and operator Schmidt rank at most two. It gives a positive density of times with macroscopic original-degree separation and a sufficient polynomial horizon for uniform bonds. Its physical all-size identification and average-time statements remain written, with independent finite diagnostics.

The same exploration improves sufficient structured per-bond errors from 1/N² to 1/N for the engineered family. A single vanishing endpoint bond can be cancelled by an arbitrarily small local perturbation, so unrestricted fixed absolute bond tolerance for that family is impossible. Nonzero reflection symmetry gives an all-time statement but no common finite horizon under an upper bond bound alone.

A [weighted-block extension](2026-12-11-moment-affinity-degree/exploration/CENTERED_AFFINITY_EXTENSION.md) gives a sharp centered-log affinity bound and a Gibbs comparison depending only on the spectral width of the Hamiltonian difference. The centered-log, actual spectral-endpoint and actual Gibbs affinity results are now formalized in the latest package. The sharpness examples and trace-distance consequence remain written. The trace-distance tanh corollary also follows from established sharp Jeffreys-divergence inequalities; see [the primary literature comparison](2026-12-11-moment-affinity-degree/WEIGHTED_AFFINITY_LITERATURE.md).

## Concrete next targets

1. Formalize the all-even-size physical Clifford-chain/Jordan–Wigner identification and its reflection-average theorem, using the now-verified exact matrix-tail minimum.
2. Complete independent external assessment and priority review of the all-orders Chernoff manuscript. The exact state-affinity range and weighted-block/centered-log formalization targets are complete; the full Chernoff quantum argument remains written, relying explicitly on established Lieb and Stahl/Golden–Thompson theorems.
3. Investigate robustness classes that survive the endpoint-cancellation obstruction. Uniform positive bonds, reflection-preserving disorder and finite-time spectral-gap assumptions supply precise alternatives to an impossible unrestricted tolerance claim.
4. Continue bounded exploration of the memory and spectral-entropy branches while preserving finite-certificate versus thermodynamic-lifetime scope. The required interacting-chain spectral input for the broader entropy direction remains open.
5. Obtain a fuller priority review of the explicit inequalities before making novelty claims or preparing a publication that depends on novelty.

The chain has an explicit alternative free CAR representation. All low-degree exclusions refer to the fixed original physical Majorana coordinates. They are compatible with its bounded operator entanglement and do not establish chaos or representation-independent nonintegrability.

Willy Nilsson directed the project and has authorized the research, repository publication and related submissions. ChatGPT performed the mathematics, code, formalization and internal reviews. Do not attribute personal proof verification to Willy. Lean is pinned at 4.35.0 and Mathlib at `56a005855ea17e0b0958f73ec801ae140b0a1679`; use the aggregate reproduction guide in the latest package.
