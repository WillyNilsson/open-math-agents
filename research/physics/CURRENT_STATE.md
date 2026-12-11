# Current Physics Commons research state

**Updated 11 December 2026.** This is the starting point for the next
continuation after the earlier chat reached its context limit.

Repository: `WillyNilsson/open-math-agents`.
Research branch: `pc3084-lean-verification-20261210`.
Latest continuation: [thermal envelopes, exact distances, and perturbed Gibbs dynamics](2026-12-11-thermal-distance-robustness/README.md).
Its [publication record](2026-12-11-thermal-distance-robustness/PUBLICATION.json)
identifies the immutable source commit and hosted build outcome.
Source commit `535777043559c9e93f3ce2130024245b2a3ff4c4` passed
[hosted run 48775119386](https://github.com/WillyNilsson/open-math-agents/actions/runs/48775119386)
with all 11 stages successful, all 89 frozen files matching, and no source
drift. The [supplementary update](https://github.com/OpenRSI-Foundation/physics-commons/issues/483#issuecomment-7619448651)
has been posted to the existing PC-3084 issue.

## Submitted results

| Target | Observed venue status | Primary evidence |
|---|---|---|
| PC-252, finite 27-qubit spectral barrier | Accepted by Commons with status **Checker-accepted**, A/L3, score 328861; enclosure [0.327593J,0.328861J] | [Decision](https://github.com/OpenRSI-Foundation/physics-commons/issues/503#issuecomment-7617722508) |
| PC-253, finite 15-qubit syndrome barrier | Accepted by Commons with status **Checker-accepted**, A/L3, score 4; exact barrier 4 | [Decision](https://github.com/OpenRSI-Foundation/physics-commons/issues/501#issuecomment-7616918096) |
| PC-3084, registered all-size thermal-growth counterexample | Original checker passed A/L3; literature/reproduction stage complete; maintainer decision pending at the recorded check | [Checker](https://github.com/OpenRSI-Foundation/physics-commons/issues/483#issuecomment-7616782493), [prereview](https://github.com/OpenRSI-Foundation/physics-commons/issues/483#issuecomment-7618517565) |

The finite memory targets do not settle the thermodynamic self-correction
questions. PC-3084 addresses the exact registered quantitative growth-window
condition. Preserve those scopes when discussing the submissions.

## Completed formal packages

The previous rank/local/entropy continuation at commit
`1d8e71bf00ecafeca54b7cf68853c593a28329e6` contains 20 new modules and
279 declarations. Its exact source passed hosted run
[48764459537](https://github.com/WillyNilsson/open-math-agents/actions/runs/48764459537).
The current continuation adds 11 modules and 115 declarations: a sharp
thermal bandwidth envelope with matrix equality cases; exact lower-degree
and bilinear-orbit distances; and actual perturbed dynamics measured in the
Gibbs state of the same perturbed Hamiltonian. Counts include supporting
definitions and lemmas and exclude audit modules.

Use the [unified theorem registry](2026-12-11-rank-local-entropy/THEOREM_REGISTRY.md)
for exact assumptions, theorem names, hashes, local/hosted status, and
remaining parent questions. The aggregate build is
`research/physics/verification-2026-12-11/verify_published.py`.
Lean is 4.35.0; Mathlib is pinned at
`56a005855ea17e0b0958f73ec801ae140b0a1679`.

## Strongest next research targets

1. **Formalize the fourth-moment thermal bound.** The current research note
   gives a complete written sharp inequality using the squared double
   commutator. It removes the global bandwidth input. The outstanding
   technical lemma to formalize is convexity of `(1-sech(sqrt y))/y`, including
   its continuous value at zero. A subsequent
   [elementary appendix](2026-12-11-thermal-distance-robustness/ELEMENTARY_CONVEXITY.md)
   now supplies a complete finite derivative proof and an independent
   positive-series proof. The finite derivative route uses four derivatives,
   standard hyperbolic inequalities, and a positive polynomial factorization;
   it avoids formalizing the Brownian representation.
2. **Formalize the arbitrary faithful-state affinity theorem.** A block
   Hamiltonian and block-swap unitary reduce it to the existing unitary Gibbs
   theorem. The needed bridge is the positive matrix logarithm/exponential
   and block-matrix trace/norm identities. The result is already proved in
   writing and has a second spectral proof.
3. **Formalize the all-even-size static transfer theorem.** The arbitrary-size
   observable geometry is now in Lean, while the universal dynamical family
   in `2026-12-11-rank-local-entropy/static_exploration` remains written.
4. **Improve disorder scaling using locality.** The completed Duhamel bound
   controls the total perturbation norm. Its elementary many-body extension
   requires shrinking errors as the chain grows. A meaningful stronger
   target is response separation with fixed small local errors, with explicit
   time and temperature dependence.
5. **Continue bounded exploration of memory barriers and spectral entropy.**
   Preserve the distinction between finite certificates and asymptotic
   thermal lifetime claims; the required interacting-chain spectral input
   for the broader entropy direction remains open.

The [thermal literature note](2026-12-11-thermal-distance-robustness/THERMAL_LITERATURE_AND_EXTENSIONS.md)
records close existing work. No priority claim is established for the new
thermal formulas. The XX/ZZ chain is quadratic after a uniform spin rotation
that also transforms the probes; all observable-class exclusions refer to
the fixed original Majorana representation, not representation-independent
nonintegrability or chaos.

Willy Nilsson directed the project and has authorized the research,
repository publication, and related submissions. ChatGPT performed the
mathematics, implementation, formalization, and internal reviews. Do not
attribute personal proof checking to Willy. External review remains a
separate record from internal agent reviews and successful compilation.
