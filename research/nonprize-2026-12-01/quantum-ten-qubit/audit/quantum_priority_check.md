# Bounded priority check: the ten-qubit weight-five obstruction

Checked 1 December 2026 by a separate AI research/audit agent. This is a bounded prior-art check, not a historical-priority certification or external expert review.

## Claim checked

No binary `[[10,2,d≥4]]` stabilizer code has a generating set whose elements all have Pauli weight at most five. With the known weight-six construction, this gives `W_opt(10,2,4)=6`.

## Finding

No exact matching result was found in the sources and searches below. The narrow candidate addition is the equality-case obstruction using the five weight-two elements of the shadow coset, their disjoint supports, and the symplectic logical quotient. The shadow-enumerator identity, the general shadow-packing method, and the weight-six upper-bound construction are prior work and must be attributed.

## Checked sources and nearby results

1. **QIQCOP issue and pull-request bodies.** Read all 174 issue/PR titles and bodies returned by GitHub's `state=all` endpoint (two pages, newest issue 174). Searched the ten-qubit parameters, low-weight terms, and weight-five terms. No ten-qubit match. The nearby results are [issue 110](https://github.com/Naixu-Guo/quantum-open-problems/issues/110) and [PR 111](https://github.com/Naixu-Guo/quantum-open-problems/pull/111), both beginning with `[[11,3,3]]`. PR 111 also states the remaining distance-three entries of Wei et al.'s Table II; it does not claim the distance-four entry `[[10,2,4]]`. All issue comments were not globally scanned. The current repository tree observed was `9f2ab61a11a7f5b4feda75e1ce68cc4cf8d6af79`.

2. **QEC Challenge fieldnotes.** Downloaded and keyword-scanned all 117 Markdown files under `fieldnotes/` in commit `c3c33d988930b8cd73d767dc5f21d41ec3344e75` of [unitaryfoundation/qldpc-challenge](https://github.com/unitaryfoundation/qldpc-challenge/tree/c3c33d988930b8cd73d767dc5f21d41ec3344e75/fieldnotes). Total text: 728,504 characters; zero download errors. No `10,2,4`/`10-2-4` match and no matching optimal-weight proof. Generic weight-five hits concerned other codes, logical-operator weights, or constructions.

3. **QEC Challenge's exact code note.** The current [`notes/10-2-4.md`](https://github.com/unitaryfoundation/qldpc-challenge/blob/main/notes/10-2-4.md) and [public code record](https://qecchallenge.com/codes/10-2-4.html) describe the Grassl additive-table weight-six construction. They provide no impossibility result for weight-five generating bases. This is an upper-bound witness, not prior proof of optimality. The note originally used a logical witness plus the external distance table; the present research package separately enumerates every Pauli word of weights one through four and checks centralizer membership to establish distance.

4. **Wei et al., Theory of low-weight quantum codes.** [arXiv:2601.19848v2](https://arxiv.org/html/2601.19848v2), 13 September 2026. Table II leaves `W_opt(10,2,4)` at `5–6`; Appendix J supplies the known upper-bound code. This was checked by the main research agent and cross-referenced during this review.

5. **Yuxuan Zhang, Optimal check weight for two-logical-qubit codes of lengths eleven and twelve.** [Landing page](https://yuxuanzhang1995.github.io/agentic-research/lowweight-two-logical-distance-four/), [17 November 2026 manuscript](https://yuxuanzhang1995.github.io/assets/pdf/agentic/lowweight-two-logical-distance-four-v1.pdf). The title and main theorem resolve lengths eleven and twelve, both at five. Its equations (13)–(14) already contain the ten-qubit enumerator identity used here. The paper applies that identity to exclude weight at most four at length ten. The new candidate step excludes the weight-five equality case. The parent agent and quantum research agent checked the full equations; this reviewer checked the identity independently by exact arithmetic.

6. **Twisted Fourier Analysis of Quantum Weight Enumerators.** [arXiv:2610.37894](https://borowiecki.dev/pdf/2610.37894), 27 October 2026. The quantum research agent inspected Section VII.A and the result table: the shadow-coset packing discussion concerns pure distance-five codes, including exclusion of `[[17,6,5]]`; a later binary-shadow example concerns `[[14,3,5]]`. It did not find a `[[10,2,4]]` result. This related method should be cited without presenting shadow packing as newly invented.

7. **Wang et al., Check-weight-constrained quantum codes: Bounds and examples.** [arXiv:2601.15446](https://arxiv.org/abs/2601.15446), [HTML v1](https://arxiv.org/html/2601.15446v1), 21 January 2026. arXiv currently lists only v1. The checked finite-bound discussion uses LP bounds; no explicit `[[10,2,4]]` weight-five obstruction was found in the targeted text lookup. This was a targeted check, not a separate rederivation of every plotted numerical bound.

8. **Targeted current web searches.** Exact ten-qubit parameter searches with weight, shadow, weight-five, and optimal-check-weight phrases, including QIQCOP-domain and repository restrictions, found the Grassl/QEC construction and the nearby works above, without an exact matching impossibility theorem. Unindexed and unpublished work remain outside this check.

## Files recording this check

The accompanying `qiqcop-scan.json` and `qec-fieldnote-scan.json` preserve the scan summaries, source commit, file list and match metadata. Raw fetched third-party pages were research inputs and are not redistributed in this contribution package. The exact source URLs and pinned commits above identify the inspected material.

## Appropriate claim language

“We obtained a complete proof candidate for `W_opt(10,2,4)=6`, with exact arithmetic checks and independent internal AI audits. We found no matching result in the specific public sources checked as of 1 December 2026. The new candidate contribution is the equality-case argument extending Zhang's known shadow identity. Historical novelty and external expert acceptance remain unverified.”

No external submission or communication was made during this check.
