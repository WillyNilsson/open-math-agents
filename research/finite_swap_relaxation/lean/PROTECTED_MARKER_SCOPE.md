# Protected-marker deterministic formalization

Research and formalization: ChatGPT. Project direction: Willy Nilsson.

## Actual recursion

The source works with Boolean configurations on the full integer lattice, `IntegerConfiguration := ℤ → Bool`. It defines the deletion recursion itself:

\[
a_0(\eta,i)=\eta_i,\qquad
a_{s+1}(\eta,i)=a_s(\eta,i)\land\neg a_s(\eta,i-(s+1)).
\]

The radius is defined recursively by `R_0=0`, `R_(s+1)=R_s+s+1`; the theorem `protectedMarker_radius_twice` proves `2 R_s=s(s+1)`.

## Deterministic isolation module

`FiniteSwap/ProtectedMarker.lean` establishes the following statements directly from this recursion:

- Marks can only be removed. A mark present at a later level was present at every earlier level and in the original configuration.
- Distinct level-`s` marks have integer distance greater than `s`.
- The output at `i` depends only on the original input in `[i-R_s,i]`.
- Initial discrepancies confined to `[a,b]` can only reach `[a,b+R_s]`.
- An initially occupied site whose preceding `s` original sites are all zero survives through level `s`.
- A common zero buffer of length `ell` prevents a discrepancy from entering the entire right exterior during the first `ell` levels.
- Two configurations with arbitrary differences inside `[a,b]`, a common occupied left endpoint, and empty adjacent buffers of length `ell=b-a` agree everywhere at level `ell`. Equality then persists at all later levels.

The main global isolation declaration is `protectedMarker_isolation`. The hypotheses concern the actual two configurations; no reduced automaton, assumed independence, or sampled certificate replaces the recursion.

Its contrapositive, `protectedMarker_discrepancy_buffer_seed`, says that a discrepancy surviving through a level at least `ell` forces an original occupied site in one of the adjacent buffers. This is the deterministic input used by the seed-count argument.

## Interval growth and the pivotal seed bound

`FiniteSwap/ProtectedMarkerSeeds.lean` begins at the interval `[-1,0]`, selecting the occupied facilitator at `-1`. A `ProtectedSeedBlock` records a finite set of selected source seeds, their containing interval, its common occupied left endpoint, and inclusion of the birth location.

Whenever the block's span is no greater than the target cutoff, the isolation contrapositive supplies an original occupied seed outside the current interval. Inserting that seed increases the selected cardinality by one, and enlarging to the new convex hull at most doubles the span. These facts are proved in `protectedMarker_seed_block_grow`; they are not assumed as numerical bounds on an abstract sequence.

Iteration gives `k+1` distinct original seeds within span at most `2^k`. This proves a finite-support bound for every pivotal birth when `2^k≤s`. The source then truncates an arbitrary original configuration to the occupied sites of `[-R_s,R_s]`. The causal theorem proves that a pivotal discrepancy survives this truncation, so the finite-support argument applies without a finite-support premise on the original configuration.

The main declaration is:

```lean
theorem protectedMarker_pivotal_seed_bound (s : ℕ) (hs : 1 ≤ s)
    (eta : IntegerConfiguration) (hfac : eta (-1) = true)
    (hdiff : protectedMarker s eta ≠
      protectedMarker s (Function.update eta 0 true)) :
    Nat.log2 s + 2 ≤ (protectedMarkerWindowSeeds s eta).card
```

Here `protectedMarkerWindowSeeds s eta` is the actual finite set of original occupied sites in `[-R_s,R_s]`. The added site is not counted among the source seeds when `eta 0=false`, as separately proved by `protectedMarker_birth_not_source_seed`. The seed bound itself needs no extra empty-source premise: a nonempty source would make its update unchanged and contradict the assumed pivotal discrepancy.

This gives the lower threshold `floor(log₂ s)+2` for every cutoff `s≥1`, with no assumption that a pivotal pattern contains an inclusion-minimal pivotal subpattern. The proof permits added original occupied sites to change pivotality in either direction.

## Scope

These modules address the arbitrary-cutoff deterministic part of the protected-marker argument: actual recursion, isolation, nearby-seed necessity, distinct-seed interval growth, causal truncation, and the logarithmic lower bound.

They do not yet formalize the sharpness construction attaining the bound, the Bernoulli union-bound probability, the renewal identities, conditional outside-anchor estimates, covariance estimates, or the Dirichlet-form comparison proving the algebraic physical crossover theorem. Those analytic and probabilistic statements require separate formal developments. No claim that the full weak-swap crossover proof is already in Lean follows merely from the deterministic modules.

## Verification

Both modules compiled locally with exit code 0 and no warnings under pinned Lean 4.35.0 and mathlib `56a005855ea17e0b0958f73ec801ae140b0a1679`.

| Source | SHA256 | Elapsed seconds |
| --- | --- | ---: |
| `FiniteSwap/ProtectedMarker.lean` | `d2a3f2f566a0541eec8753e6cfc3246ef0130c663fadf32dc4c49d6e4cb3c054` | 96.35 |
| `FiniteSwap/ProtectedMarkerSeeds.lean` | `7953711b70409719f453941483afaeec8bab563402e3a6070e30eadd9fd3d0bf` | 60.84 |

The modules add 23 proved theorem declarations, five definitions, one structure, and the integer-configuration abbreviation. Exact-source `.compile.json`, `.compile.log`, and `.olean` files accompany the sources. The main sources contain no `sorry`, `admit`, new axiom declaration, `unsafe`, or `native_decide`.

The separate `ProtectedMarkerAudit.lean` file compiled successfully and checked the axiom dependencies of the isolation, buffer-seed, actual interval-growth, truncation, and final seed-bound theorems. Isolation depends only on `propext` and `Quot.sound`; the other four audited statements depend only on `propext`, `Classical.choice`, and `Quot.sound`. No `sorryAx` or research-specific axiom appears. The audit source SHA256 is `a8a12a8d933df4c5b8540003849c93d2b6d374f27863484fba0f357228943e16` and its compiler log records the complete output.

An independent semantic review by the finite-cutoff agent passed without a model mismatch or indexing issue. It checks both buffers and all exterior sites, distinct-seed growth, causal truncation, the `Nat.log2` index, the absence of an explicit empty-source premise, and the final exact occupied-window set. That separate review is `INDEPENDENT_PROTECTED_MARKER_LEAN_REVIEW.md`, SHA256 `59ffd1a56d224b3992a2ad783e0fa87582ac6fad2c22790462fbdb1d6e0ac84b`.

The project root tracks integrated build and CI evidence separately; the individual local checks and independent review are not a claim that final integrated CI has already passed.
