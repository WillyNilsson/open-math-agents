# Quantum scout work log — round 10

## Scope and provenance

- Task began 2026-12-11 15:21:51 UTC. Assigned quantum information, quantum physics, condensed matter, and statistical high-tier entries, plus own frontier Problems 73 and 98.
- Read-only external research; all work confined to this folder. No public mutations.
- Source catalogue: `../catalogue.json`, retrieved 2026-12-11 from https://github.com/OpenRSI-Foundation/openrsi-physics/blob/main/data/commons_founding.json ; source blob SHA `d2e87be58171659c87ff0433c083f5bcbcb787f3`, data generated 2026-12-04T11:44:02Z.
- Own problem snapshot: `../own_problems.json`, 85 entries. Original target text for Problems 73 and 98 was read before detailed prior proofs. Dataset access is gated; no bypass will be attempted.

## 2026-12-11 — target-first triage

Read exact targets for PC-001894 (upper Tc), PC-001068 (fixed-system BGS), PC-000664 (strong ETH), PC-003084 (thermal chaos), PC-000254 (area law), PC-000457 (deconfined criticality), PC-000905 (Anderson), PC-002954 (O(n)), and PC-005688 (FK/CLE), plus own 73 and 98. The catalogue explicitly excludes common weakened substitutes: averaged BGS, D=2-only area law, single-interface CLE, finite-size chaos fits.

Ranked candidates sent to parent: 73 certificate audit/replay; 98 mixed-dimensional SOS exploration; 3084 analytic test of previous static thermal tools against a genuine large-N growth window. Problem 73 already has a claimed complete-target certificate, issue 288, whose claim is not yet independently verified here. Problem 98 latest reported general-box endpoint 0.615790 at h=.09 is strictly short of target .63.

## 2026-12-11 15:26–15:35 UTC — local geometry and dual pricing

Parent identified the stale status overlay: our thermal-chaos counterexample is already accepted as issue 483 (Audited, grade A), and own Problem 73 already exceeds the exact requested floor via D21 / issue 288. Neither is counted as a new completion. Main effort moved to Problem 98.

Read immutable primary materials from Denis Titov, repository `DTitovAI/physics-commons-research`, commit `aa5f23e340e59e99b2567847d2fab73d1ba887b1`: four-dimer proof and input data, preceding seam proof, parent bulk coefficients and exact matrix construction. These distinguish a full physical problem from a restricted proof-family ceiling.

Three new small geometry tests (floating only) failed to reach .63: cube8, hinge7 plus two tips, and three_layer8. Their cut relaxations were already below the target. Tested controlled-triangle orbit differences and then triplet-gated products of two disjoint exchanges. A new five-dimer product difference has an exact zero translated orbit, 14-site support, and a nonzero old-dual response.

## 2026-12-11 15:40–15:46 UTC — numerical correction and full-family cuts

An independent two-spin matrix comparison detected a NumPy dtype error: taking sqrt of int8 basis norms yielded float16, causing normalization discrepancies near 1e-4. All affected output files were marked invalid, basis square roots were explicitly promoted to float64, and numerical caches were rebuilt. The rational Pauli identity was unaffected. The corrected two-spin comparison agrees within 4.44e-16; the reconstructed old ceiling is 0.6157936830850961, inside the published exact enclosure.

The full 71 existing-ray LP excludes g=.63 in the old family and admits it after four new directions. Minimum extra L1 in that relaxation is about .1877084470. This is a necessary-condition relaxation only.

The complete 75-variable search retains all 70 old free variables, delta, one previously frozen controlled-triangle difference, and three genuinely additional gated-product differences. Full local spectral checks found negative directions (first minimum about -.43088); after adding 193 ray constraints, the LP became infeasible in the declared coefficient box. This is not a physical counterexample or an unrestricted exact proof-family obstruction. A second bounded pass removes coefficient bounds and preserves rays for adaptive pricing.

A baseline-only near-zero eigensolver check was stopped after it became slow; it is not an acceptance criterion. The archived published baseline was independently cross-checked through its witness functional and exact coordinate normalization. No new PSD certificate was produced.

## 2026-12-11 15:46–15:57 UTC — unbounded relaxation and adaptive expansion

The final replay of the full 75-variable search accumulated 187 rays (the preceding run had 193; degenerate eigenvectors changed the cut sequence). All correction bounds were removed for a separate necessary-ray test. The fixed target remained numerically infeasible, and the unbounded ray ceiling was .6240010461812212. The corresponding 75 positive multipliers and all ray provenance were saved.

Priced the complete bank of 60 controlled-triangle differences and 98 gated-product differences against each new functional. Added four independent directions per round and repeated local spectral cuts. A two-round checkpoint was retained, then the authorized third round was completed. The final three-round run had ceilings .6237608271889707, .628299974145646, and .628501705626766 after its respective cutting passes; the final family has 87 variables and 367 necessary rays. The final nonnegative functional has 87 positive weights and cancellation residual 1.5215035828464174e-11. The last target candidate's minimum eigenvalue was -.2121447002162823, with maximum reported eigenpair residual 1.3196757075498294e-8. All target candidates failed.

Stopped the bounded search after the third round, as the final necessary ceiling remained below .63. A higher necessary ceiling from a richer family is not a certified physical lower-bound improvement. No exact rational obstruction, PSD certificate, or improvement of the published .615790 endpoint was obtained. No further search was performed during packaging.

## 2026-12-11 15:57–16:04 UTC — independent identity audit and publication packet

The standard-library rational checker passed all 16 selected directions. It verifies exact zero orbit, spectator-projector vacuum structure, finite periodic support, and exact endpoint-swap invariance for passive Q1,Q4,Q7. The main R dictionary was independently rechecked with 576 terms, zero orbit, and its explicit covering symmetry.

All ten immutable external inputs passed their SHA256 audit. The fast stored-functional consistency check recovered .628501705626766 from the archived multipliers and baseline, with cancellation residual 1.5215035828464174e-11. Its 38 active new spectral vectors have maximum norm error 5.55e-15; the remaining 49 active rays are in the pinned public integer archive. An independent reviewer examined the scope of exact rational conversion and retained the numerical-only classification. No rounded floating feature matrix is being called an exact certificate.

Prepared a self-contained publication folder with own scripts, exact direction definitions, concise and detailed reports, final constraints and active vectors, and an external input fetch manifest. Third-party source copies, huge generated matrix caches, invalid pre-correction results, and historical two-round output are excluded. The original source inputs remain attributed to Denis Titov and pinned to the immutable revision above. The parent handles publication; this scout performed no public mutations.
