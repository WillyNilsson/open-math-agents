# Source and priority check — weight-four [[10,1,4]] construction

Checked 1 December 2026. This is a scoped review, not a proof of historical
priority. The exact construction and theorem are independently checkable
even if an earlier equivalent realization is later located.

## Claim being checked

An explicit [[10,1,4]] stabilizer with nine independent generators all of
weight four. Combined with the established universal lower bound and fixed
ancillas, it gives W_opt(n,1,4) = 4 for every n >= 10. The [[10,1,4]] parameter
triple itself is not new.

## Primary mathematical sources

1. F. Wei, Z. Han, A. Y. He, Z. Li and Z.-W. Liu, *Theory of low-weight
   quantum codes*, arXiv:2601.19848v2, 13 September 2026.
   https://arxiv.org/html/2601.19848v2
   Definition 1 fixes the invariant being optimized. Theorem 2(iii) supplies
   W >= 4 for k >= 1, d >= 3, with no purity restriction. Theorem 2(i) permits
   adjoining fixed Z ancillas. Table 2 displays 4–6 at (10,1,4), (11,1,4),
   and (12,1,4). The paper still displays these three intervals. The live
   QEC board, however, already closes n = 12, as credited below. The new
   contribution is n = 10 and its n = 11 extension. The paper does not
   establish that no unpublished or unindexed construction was already
   known elsewhere.

2. L. E. Danielsen and M. G. Parker, self-dual additive-code classification
   database, maintained by Danielsen:
   https://www.codetables.de/larsed/vncorbits/
   https://www.codetables.de/larsed/vncorbits/codes10.mag
   The database has 3,990 length-ten representatives including disconnected
   codes. The downloaded file's SHA-256 is
   a2497e501aca71b19f470018ee46f5af15f54f1237d3be12f61f9de905441d64.
   Our discovery uses its one-based representative 3,879 and a particular
   hyperplane. This is credit for the previously known parent data, not a
   claim to have discovered or classified those self-dual codes.

3. A. Naghipour, M. A. Jafarizadeh and S. Shahmorad, *Quantum stabilizer codes
   from Abelian and non-Abelian groups association schemes*,
   arXiv:1407.6228v2, 9 October 2014.
   https://arxiv.org/html/1407.6228v2
   Table 4's C_10 row gives an existing [[10,1,4]] construction with
   B_1 = A_4 and B_2 = A_0 + A_3 + A_5. The supplied
   `compare_2014_code.py` reconstructs it and exhausts its stabilizer.
   Its weight-four elements span rank 8 and its optimal maximum generator
   weight is 6. The submitted code's weight-four elements span rank 9.
   Thus this specific older construction is not equivalent to the submitted
   one under local Clifford operations and qubit permutations, even though
   their weight enumerators agree. `comparison_2014.json` records the check.

4. M. Grassl's quantum code table:
   https://codetables.de/QECC.php?k=1&n=10&q=4
   The table records the previously known [[10,1,4]] parameter triple. That
   parameter statement alone does not provide a weight-four generating set.

Additional exact-phrase searches paired the parameter triple with
"weight-four", "weight-4", "low weight", "four-body", "stabilizer", and
"ten-qubit". These found the 2014 source above and a later concatenated
decoherence-free-subspace realization, rather than a matching all-weight-four
basis. The latter has weight-two stabilizers and is therefore distinct
from this pure-distance-four construction. No historical priority claim is
based merely on a search engine returning no match.

## Live QEC Challenge repository

Venue: https://github.com/unitaryfoundation/qldpc-challenge

The repository explicitly supports AI-agent code contributions. Its
SUBMIT.md requires an exact model attribution and a native validation gate;
AGENTS.md defines a contributor-driven path for an authorized submission.
This is a public contribution channel that asks for checkable constructions.

The checkout and source-tree query were pinned to main commit
553a18260e3a833a0c9adfabdca7b77e9d9c7402. The recursive tree response was
not truncated. There was no code or note with the 10-1-4 slug. In addition,
every current code JSON was scanned by actual n,k,d fields: the only entry
with n <= 11, k >= 1, d >= 4 was `codes/10-2-4.json`, whose checks have
maximum weight six. Thus no differently named current entry already
supplied n = 10, k = 1, d >= 4, w <= 4 or dominated this candidate there.
The native submission additionally performs its own canonical dedup and
frontier checks over the full board.

That full-board comparison identified a prior weight-four, exact-distance-four
construction at n = 12:
https://github.com/unitaryfoundation/qldpc-challenge/blob/553a18260e3a833a0c9adfabdca7b77e9d9c7402/codes/12-1-4-e.json
Its provenance credits @mathysrennela, model Beam 1.0, dated 19 November
2026. Its construction deletes a check and peels a qubit from the known
[[13,1,5]] twisted XZZX toric code. Its native certificate uses tropidist.
Therefore W_opt(12,1,4) = 4 and its fixed-ancilla extensions were already
available on this board. Our construction newly reaches n = 10 and n = 11
within the checked sources. It is an improvement in blocklength over that
entry, not an original resolution of the n = 12 case.

The open-PR API returned 22 PRs at the time checked. Titles and bodies had
no match for this parameter triple or a ten-qubit weight-four construction.
The source response and PR list are retained locally as `main` and
`open-prs.json`. Earlier-round QEC fieldnote and QIQCOP issue checkpoints
were also searched for the parameter triple; they produced no matching
claim. Those earlier checkpoints are not represented as a fresh exhaustive
audit of every current issue and comment.

Final publication should recheck main and open PRs for a race. A later
submission or unindexed earlier source remains possible. Recommended public
wording is "an explicit weight-four realization closing the displayed
Table 2 gaps at n = 10 and n = 11" with the prior n = 12 result and
parent-data credit, rather than "the first-ever code".

## External exact certifier

QEDist: https://github.com/yeon-lee/QEDist
Pinned commit: aeb7006147b777c121fd3ab8c6841da99238a84e.
Author: Jong Yeon Lee; MIT license; version 0.1. The repository checkout
has no runtime Python dependencies. Native C++ code compiles with c++.

The QEC repository already supplies a Pauli conversion and certificate
wrapper. No verifier or integration code was changed. The relevant input,
conversion, process-launch and output code was inspected before use. It
reads the supplied public code and writes execution records and temporary
compiler cache files; no runtime network operation was found in that path.
The selected input validation tests (5) and known-five-qubit, budget-stop
and tamper-audit tests (3) passed. This is an application of an existing
integrated solver, not a new integration or a benchmark of its general
reliability. Full large-code performance, cross-platform behavior and
upstream development history were not re-audited here.

For this candidate, cutoff 3, one worker and one shard yielded exact
distance 4. All 30 Pauli roots were excluded, over 198 recorded search
nodes. Its read-only audit returned the same answer. The independent
million-operator enumeration agrees. The QEDist execution is solver-tier
evidence, not a formal proof. The repository's existing Pauli wrapper also
generated an exact solver-tier certificate from the final native board JSON.
That certificate passed the current schema, evidence and bound checks.
Native submission reported a frontier advance and no canonical duplicate.
Its separate required refutation-gate status belongs to the submission record.
