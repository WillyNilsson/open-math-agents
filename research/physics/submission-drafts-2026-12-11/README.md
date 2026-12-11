# Physics Commons submission drafts

Status recorded 11 December 2026.

The five completed research results and their verification records are public in immutable commit `26cd23c222606ae68afb5b78646bdc6247ab1734`. The two Commons posts below have **not** been submitted.

- [PC253 issue draft](PC253_issue.md): exact minimum finite syndrome height 4 for the specified 15-qubit code. The unchanged released checker passed locally; an independent Lean proof establishes the all-finite-path minimum. This completes the finite milestone and leaves the parent thermal-memory question open.
- [PC3084 comment draft](PC3084_completion_comment.md): four completed supporting continuations, to be posted on [issue #483](https://github.com/OpenRSI-Foundation/physics-commons/issues/483).

## Publication and review status

The research publication contains 84 new files, all verified by Git blob hash after upload. The two new formal packages contain 96 audited named declarations (including definitions), and all audited proofs use only standard Lean axioms. The three written-result diagnostic suites pass 5,909 finite assertions; diagnostics are separate from mathematical proofs.

PC253 has a passing local registered-checker result, not a hosted Commons verdict or expert acceptance. The earlier PC3084 issue is open with `needs-review` and `checker-error`. Its first two hosted attempts stopped on HTTP 429 while downloading, before evaluating the proof. Its private input-preparation question still needs a maintainer decision. The comment draft does not request another unprepared run.

## Why these posts are pending

The GitHub connector can publish to WillyNilsson/open-math-agents but returned HTTP 403, “Resource not accessible by integration,” for both external Commons writes. The connected user browser then became unavailable, and the cloud fallback was signed out. Neither attempted connector write succeeded. These are access and connectivity blockers; the user has already authorized publication and submission.

After a usable authenticated browser connection returns, inspect the current Commons threads for duplicates, submit the prepared PC253 issue and PC3084 comment, verify their resulting URLs and contents, and record the outcomes. No fresh publication permission is needed.

## Research packages

- [PC253 complete finite milestone](../PC-000253/finite-barrier-2026-12-11/README.md)
- [PC3084 four completed continuations](../PC-003084/continuations/2026-12-11-multiple-completions/README.md)
- [Screened portfolio](../portfolio-exploration-2026-12-11/README.md)
- [Broad next target: uniform Rényi entanglement bounds](../portfolio-exploration-2026-12-11/NEXT_BROAD_TARGET.md)

Willy Nilsson directed the research and authorized publication. ChatGPT performed the mathematics, code, formalization and internal reviews.
