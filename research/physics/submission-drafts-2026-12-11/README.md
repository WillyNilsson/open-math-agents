# Physics Commons submission records

Status recorded 11 December 2026. The original draft files in this directory are retained as preparation history; the live posts linked below are authoritative.

## Submitted

- **PC-252:** [issue 503](https://github.com/OpenRSI-Foundation/physics-commons/issues/503), the certified open-cube spectral barrier. The exact primary input is public at commit `963867d4e4dae71bb12dcd0bde85f8102f5da093`, including the full 32 MiB vector file. The unchanged local checker gives A/L3 with [0.327593J,0.328861J]. The Commons hosted checker has accepted the published certificate at A/L3, score 328861, with `improves_record: true`: [posted external verdict](https://github.com/OpenRSI-Foundation/physics-commons/issues/503#issuecomment-7616900268). Independent recheck, literature comparison and expert review remain pending.
- **PC-253:** [issue 501](https://github.com/OpenRSI-Foundation/physics-commons/issues/501), the exact finite syndrome-barrier result. The released checker passes locally at A/L3 with enclosure [4,4], and the independent Lean proof covers every finite path. The Commons hosted checker has now accepted the exact published input at A/L3, score 4, with `improves_record: true`: [posted external verdict](https://github.com/OpenRSI-Foundation/physics-commons/issues/501#issuecomment-7616151241). Independent recheck, literature comparison and expert review remain pending. This solves the registered finite milestone and leaves the parent thermal-memory question open.
- **PC-3084:** [completion comment on issue 483](https://github.com/OpenRSI-Foundation/physics-commons/issues/483#issuecomment-7615261557). Following the maintainer's clarification, the all-size proof at commit `e4ee7ef9499085cac56f6cb5eaff0f0af7210df6` is the primary registered submission. Earlier and later research packages remain supporting evidence. The maintainer has assembled a byte-identical private input and the original checker has accepted `PC003084.thermalChaosCounterexample` at A/L3, score 1, with exact registered definitions and standard axioms: [posted external verdict](https://github.com/OpenRSI-Foundation/physics-commons/issues/483#issuecomment-7616782493). Independent recheck, literature comparison and expert review follow; no `/recheck` request was needed. Earlier HTTP 429 download failures occurred before proof evaluation and were on their side.

The signed-in browser connection allowed these submissions to be completed. The [new formal-completion supplement](https://github.com/OpenRSI-Foundation/physics-commons/issues/483#issuecomment-7616157313) has also been posted and its complete text verified through the GitHub API. The earlier connector error and browser unavailability described in the original drafts are historical, resolved submission blockers. No new publication permission was required.

## Additional completed research

- [PC-252 spectral certificate](../PC-000252/spectral-barrier-2026-12-11/README.md): a primary rigorous enclosure [0.327593J,0.328861J] for the registered open 27-qubit spectral barrier, with an additional deterministic integer certificate. Both pass the unchanged released checker locally at A/L3. Publication includes the exact primary certificate and its reconstruction data.
- [Three formal theorem families](../PC-003084/continuations/2026-12-11-formal-completions/README.md): a sharp Gibbs matrix-overlap theorem, an actual interacting quench exceeding the quadratic response budget, and a response-continuity/distance theorem. Ten new source modules contain 200 distinct audited declarations, with standard Lean axioms only.

These are mathematical verification and submission statuses. Hosted checker success, expert review, acceptance, and publication priority are distinct outcomes; none is inferred from a local check alone.

## Earlier research packages

- [PC-253 complete finite milestone](../PC-000253/finite-barrier-2026-12-11/README.md)
- [PC-3084 four completed continuations](../PC-003084/continuations/2026-12-11-multiple-completions/README.md)
- [Screened portfolio](../portfolio-exploration-2026-12-11/README.md)
- [Broad exploratory target: uniform Renyi entanglement bounds](../portfolio-exploration-2026-12-11/NEXT_BROAD_TARGET.md)

Willy Nilsson directed the research and authorized publication. ChatGPT performed the mathematics, code, formalization and internal reviews.
