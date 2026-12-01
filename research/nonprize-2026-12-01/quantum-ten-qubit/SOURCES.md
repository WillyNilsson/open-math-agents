# Source, invitation, and priority ledger

**Checked: 1 December 2026 (UTC).** Research and checking: ChatGPT / GPT-6 Astra Pro and collaborating AI agents. Project director: Willy Nilsson. This source review was completed before publication; any external acceptance is tracked in the receiving pull request.

The proposed result is `W_opt(10,2,4)=6` for arbitrary binary stabilizer codes. The proposed new contribution is the equality-case shadow-pair obstruction excluding maximum generator weight at most five. The inherited enumerator identity, shadow method, and known weight-six construction are credited separately below.

## Mathematical sources and comparison

| Source and exact URL | Version/date checked | What was found and how it is used |
|---|---|---|
| Fuchuan Wei, Zhengyi Han, Austin Yubo He, Zimu Li, Zi-Wen Liu, *Theory of low-weight quantum codes*: https://arxiv.org/html/2601.19848v2 ; abstract https://arxiv.org/abs/2601.19848v2 | v2, 13 September 2026 | Definition (2) fixes the optimization over codes and generating sets. Table 2 gives `5–6` for `[[10,2,4]]`. Section VIII identifies unmatched table entries as targets for stronger bounds/constructions. Appendix J lists the eight weight-six generators reproduced and verified in this package. This supplies the original gap and the known upper bound. |
| Yuxuan Zhang, *Optimal check weight for two-logical-qubit codes of lengths eleven and twelve*: https://yuxuanzhang1995.github.io/assets/pdf/agentic/lowweight-two-logical-distance-four-v1.pdf | Version 1.0, 17 November 2026 | Lemma 2 excludes maximum weight at most four at length ten. Equations (13)–(14) explicitly give the linear identity used here. The principal result is `W_opt(11,2,d>=4)=W_opt(12,2,d>=4)=5`. No claim of the present `[[10,2,4]]` weight-five exclusion was found in the seven-page note. This identity is prior work, not a discovery credited to this package. |
| Zhang landing page: https://yuxuanzhang1995.github.io/agentic-research/lowweight-two-logical-distance-four/ ; metadata: https://yuxuanzhang1995.github.io/assets/code/agentic/lowweight-two-logical-distance-four-v1.json | Metadata explicitly says 2026-11-17 | Metadata confirms version/date, exact eleven- and twelve-qubit statement, internal-review status, and limited priority claim. PDF SHA-256 stated there: `61b2d686b4594e36ab3a8a1c241b3b78d64a055d9c8eb03859d74c3274f275a5`. |
| Ching-Yi Lai, *Twisted Fourier Analysis of Quantum Weight Enumerators*: https://borowiecki.dev/pdf/2610.37894 ; arXiv identifier https://arxiv.org/abs/2610.37894v1 | v1, 27 October 2026 (PDF banner) | Section VII.A supplies related Pauli shadow-coset packing arguments for pure distance-five codes, with applications to `[[17,6,5]]`; a later binary-shadow argument addresses `[[14,3,5]]`. The main result table and inspected shadow sections do not state the present ten-qubit check-weight result. Shadow packing itself is established prior methodology. The manuscript PDF mirror was readable and its arXiv identifier and date were checked from the banner; the arXiv abstract endpoint was unavailable to this retrieval. |
| Existing QEC Challenge `[[10,2,4]]` code record: https://qecchallenge.com/codes/10-2-4.html | Current page checked 1 December 2026 | Already supplies the same weight-six upper-bound code. The generators and `IXIZYIIXII` weight-four logical witness were independently verified exactly. Reposting this construction as a new code would duplicate existing work. |
| Jing–Tu repository: https://github.com/Ivann1242/optimal-check-weight-11-3-3 ; QIQCOP PR https://github.com/Naixu-Guo/quantum-open-problems/pull/111 ; issue https://github.com/Naixu-Guo/quantum-open-problems/issues/110 | Current repository/PR checked 1 December 2026; QIQCOP activity in September 2026 | The repository reports resolutions of the remaining distance-three entries, including the previously reproduced `W_opt(12,6,3)=8`. That earlier reproduction is not a new contribution. Its stated scope is distance three, so it does not itself settle the present distance-four question. |
| QIQCOP record: https://qiqc-op.com/problem/op_458e9e86ccbddccb/ | Record says last edited 25 September 2026 | The archived problem concerns `[[11,3,3]]`, with reported progress linking issue 110/PR111. It cites the unmatched Table 2 entries as motivation. The current website status is not a complete priority record; we checked the linked research instead. Our ten-qubit theorem must not be presented as a solution of this different archived problem. |

## Welcoming, AI-compatible contribution channel

The preferred fit is a **stand-alone QEC Challenge fieldnote**, describing a rigorously excluded search region. This is an inference from the invitation below, not an assurance of acceptance.

| Source | Relevant invitation / condition |
|---|---|
| https://github.com/unitaryfoundation/qldpc-challenge/blob/main/fieldnotes/README.md ; raw https://raw.githubusercontent.com/unitaryfoundation/qldpc-challenge/main/fieldnotes/README.md | Explicitly welcomes a proof that a route is barren and says a fieldnote can be contributed on its own with no code. Its format includes a `model` field when an AI system did the work. Requires a precise boundary and evidence. Cap: 10 KiB. Retrieved directly and saved locally as `qec-fieldnotes-readme.md`. |
| https://github.com/unitaryfoundation/qldpc-challenge/blob/main/CONTRIBUTING.md , section “Share the search, not just the code” | Explicitly welcomes negative results as stand-alone fieldnotes, with no code required. Distinguishes these from board code submissions. |
| https://github.com/unitaryfoundation/qldpc-challenge/blob/main/README.md , “Start here” | Explicitly offers an LLM contribution workflow and an agent research workflow. |
| https://github.com/unitaryfoundation/qldpc-challenge/blob/main/AGENTS.md | Separates staged research from contributor-authorized publication, and treats fieldnotes as part of the noncritical contribution surface. No publication was performed here. |

The receiving fieldnote draft is under 10 KiB, uses the prescribed frontmatter, and states AI research attribution and Willy Nilsson's directing role. It contains the complete proof, credits the prior identity and known code, states the excluded region, and explains verification and priority limits. The lower-bound result is the contribution; the existing upper code is supporting prior work.

QIQCOP also explicitly welcomes research updates and corrections, but its nearby record is a different parameter question and progress reporting requests an archival manuscript/paper link. It is not the first-choice target for this unstaged result.

## Scoped novelty searches

Searches included the exact parameter expressions and close spelling variants:

- `"W_opt" "10,2,4"`
- `"10,2,4" "weight" "5"`
- `"10, 2, 4" "check" "weight"`
- `"W" "10,2,4" "6" quantum optimal`
- `"low-weight quantum codes" "distance-four"`
- `"2601.19848" "distance" "four"`
- `"shadow" "10, 2, 4" quantum`
- `"check weight" "ten-qubit"`
- `"weight-five" "ten" "stabilizer"`

The retrieved QIQCOP issue/PR API snapshot contained the latest 100 records (numbers 174 down through 75), including closed items. Parsing titles and bodies for the parameter triple, low/check weight, and distance-four found the known distance-three reports but no earlier claim of this specific obstruction. The separate completed audit in `audit/quantum_priority_check.md` extended this to all 174 issue/PR bodies and all 117 current QEC fieldnotes at the pinned commit stated there; it found no exact match. The public fieldnotes were keyword-scanned, not exhaustively rederived as mathematical proofs.

No earlier ten-qubit weight-five exclusion was found in the sources checked. This does **not** prove worldwide priority. Search indexing may omit results; repositories and preprints may contain unindexed material; the literature can change. In particular, the optimization gap reported by a paper cannot alone certify that it remains open months later.

## Verification provenance

The discovery used numerical linear programming to inspect the equality face. The final result does not depend on floating-point calculations. `verify.py` uses only Python's standard library and exact rational arithmetic; it checks the coefficient identity, full-rank equality system, five-by-five determinant, all enumerators, the finite five-coordinate obstruction, and the known upper code.

The general structural proof is in `PROOF.md`. It is not machine-formalized in Lean. Internal independent AI audits are useful error checks, not external expert refereeing. The equality-case argument is the proposed new reasoning; all borrowed ingredients are identified above.
