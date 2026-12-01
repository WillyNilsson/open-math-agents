# Scoped extract from the archived independent AI audit

The research archive was reviewed on 1 December 2026 by the separate `lotto_family` AI research agent. It reviewed the mathematical proof and `membership_certificate.py`, and reported no gap in the private-point reduction or membership-count SAT correspondence. It did not rerun searches or certificate checking; the recorded DRAT-trim and witness checks came from the primary AI agent. This is internal review by a separate AI agent, not external expert review or Cairn verification.

The extract below retains the audit of the reduction and small auxiliary encoding. Wording referring to the redundant large direct certificate has been removed. The original audit is identified by SHA-256 `016f9d427fbe59ae634aeab6214b76ac344dc6aea13df284c0282d11f37f3d85`. No fresh mathematical test is claimed by this packaging step.

## Reduction to the auxiliary impossibility

The normalization preserves covering and terminates. An unused point can replace one occurrence of a point with degree at least two because 45 incidences cannot occupy at most 24 points with degree at most one. The replaced point remains used, so each step strictly increases the number of used points. The proof correctly transfers any newly uncovered six-set back to an old uncovered six-set.

After normalization, the private-point bound is `p ≥ 2·25 − 45 = 5`. If every block had at most one private point, there would be exactly five private points, one per block. Those five points and any distinct sixth point meet each block at most twice. Thus some block R has two private points.

For every four-subset D outside R, adjoining those two private points gives a six-set that R cannot cover. Every other block has the same intersection with this six-set as with D, because neither private point belongs to it. Consequently, the other four blocks restricted to the 16-point complement cover all its four-subsets with at least three matches. Padding their sizes to nine is possible and preserves this property. This produces the auxiliary covering excluded by the small certificate. R need not be isolated; the argument only requires its two selected private points.

## SAT correspondence

All ordered block families are represented by their full set of membership masks, including mask zero. Nonzero populations are at most k; a covering has at most `draw−1` unused points. These domain bounds exclude no covering.

The unary implications force each mask's true variables to be an initial segment. The total-count and per-block cardinality equalities therefore impose exactly the required population and block sizes. Conversely, every valid integer population vector corresponds to an actual labeled family by creating distinct points of each type.

The recursive enumerator considers every nonnegative draw-count vector with the prescribed total and all block intersections below `match`. Its allowance update prevents inadmissible intersections without removing any admissible branch. The shared `counts` array is reset on returning from each nontrivial recursive level; an early return at `left == 0` introduces no stale later counts.

For every enumerated vector, the added clause states precisely that at least one requested type multiplicity is unavailable. A skipped vector contains a multiplicity above the corresponding domain and cannot occur in any represented family. These clauses exclude exactly the uncovered draws. The same reasoning applies to `(16,9,3,4,4)` without symmetry or construction restrictions.

The correspondence relies on PySAT's stated sequential-counter equality encoding contract, while the supplied DRUP file was independently checked against its resulting CNF. This is correctly described in `PROOF.md` as a computer-assisted proof rather than a proof-assistant formalization.
