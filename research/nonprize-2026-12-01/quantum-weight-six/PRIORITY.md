# Scope, sources, and priority check

Checked 1 December 2026. This is a scoped public-source check, not an
exhaustive historical-priority determination.

## The contribution

This is a generating-basis improvement for the existing QEC Challenge
entry `10-4-3-c`: maximum check weight eight becomes six, with the binary
stabilizer row space and distance unchanged. The revised basis is optimal
for this code and attains the published lower bound for all [[10,4,3]]
stabilizer codes. The accompanying exact rational certificate explicitly
reproduces that known lower bound.

It is not a new underlying quantum code. Original construction credit is
@mathysrennela / Beam 1.0, submitted 19 November 2026. The model performing
this basis optimization and verification is GPT-6 Astra Pro, with
@WillyNilsson as human coordinator.

## Primary sources and the older construction

1. Wei, Han, He, Li and Liu, *Theory of low-weight quantum codes*,
   arXiv:2601.19848v2, 13 September 2026:
   https://arxiv.org/html/2601.19848v2 . Definition 1 fixes the invariant;
   Table 2 displays 6–7 at (10,4,3). Sections V and Appendices G–H describe
   the weight/shadow enumerator approach. The lower bound six is theirs;
   the certificate in this record is an explicit rederivation. Their
   parameter minimum includes non-CSS and degenerate stabilizers.

2. The board's original code and note, pinned to main commit
   `c307b21ebf97ce8dc1c7afe3f07fd581f9083e09`:
   https://github.com/unitaryfoundation/qldpc-challenge/blob/c307b21ebf97ce8dc1c7afe3f07fd581f9083e09/codes/10-4-3-c.json
   https://github.com/unitaryfoundation/qldpc-challenge/blob/c307b21ebf97ce8dc1c7afe3f07fd581f9083e09/notes/10-4-3-c.md
   These already publish the underlying code. Its six listed rows have
   weights 5,8,8,8,8,7. Our enumeration changes the basis to weights
   5,5,6,6,6,6. The existing tropidist certificate already states exact
   distance three, and is preserved because the row space is unchanged.

3. Markus Grassl's independently stored [[10,4,3]] construction:
   https://www.codetables.de/QECC/QECC.php?k=4&n=10&q=4 . Its construction
   is marked last modified 24 June 2005. The six binary rows are retained
   in `compare_grassl.py` and `grassl_comparison.json`. We checked rank six,
   commutation, exact distance three by exhausting all errors of weights
   one through three, and a basis with all six weights equal to six.
   Therefore a much older public code already implies existence. This
   prevents any first-code claim or inference of historical novelty from
   Wei's displayed interval. The local contributor's useful result is the
   explicit basis revision and its auditable verification record.

## Current board and contribution channel

The immutable base above contains 4,142 board entries. The native command
`qldpc targets` loaded the current checkout; staleness could not be
computed because the clone is shallow. The native full-depth staged
submission of the lighter basis reported an exact fingerprint match to
`10-4-3-c` and a frontier advance with no dominators. Accordingly this is
prepared as a revision of that existing entry, not a duplicate slug.

The 23 open PRs returned by the public GitHub API in this check contained
no matching (10,4,3) basis revision in their titles or bodies. This is a
snapshot, not a guarantee against later concurrent work.

The repository's SUBMIT.md and AGENTS.md explicitly welcome checkable AI
contributions under the contributor-driven workflow, require model
attribution and native gates, and classify changes to only codes/notes as
Tier 0. No verifier-critical file is modified here.

The CLI's revision helper compares literal check lists. It would call
this proven change of basis a different code and suggest a suffixed slug.
To avoid publishing a duplicate, the native CLI was used at its full
default depth to validate and write a local staged candidate; its checks
were then applied to the existing code entry, preserving original
construction/date and adding contribution-specific attribution. The
unchanged native gate and prose preflight run on the actual final diff.
The tool limitation is documented, not repaired in this submission.

## Scoped search and excluded duplicates

Exact parameter searches combined (10,4,3) with “weight six”, “weight-6”,
“W_opt”, “optimal”, and the current board slug. Primary hits included
Grassl's stored construction and the existing QEC entry, rather than a
distinct prior paper asserting the exact optimum. This does not establish
priority for the observation, and no such claim is made.

Before selecting this basis revision, current primary-source searches
excluded adjacent cases that are already solved in other public work:

- Yuxuan Zhang, *The optimal check weight of an [[11,3,3]] stabilizer code
  is five*, September 2026:
  https://yuxuanzhang1995.github.io/agentic-research/lowweight-11-3-3/
- Yuxuan Zhang, *Optimal check weight for two-logical-qubit codes of
  lengths eleven and twelve*, 17 November 2026, reporting
  W_opt(11,2,d>=4)=W_opt(12,2,d>=4)=5:
  https://yuxuanzhang1995.github.io/agentic-research/lowweight-two-logical-distance-four/

Those sources were used to avoid duplicated research, not treated as
results of this project. Our earlier merged [[10,1,4]] weight-four result
and the pre-existing Beam [[12,1,4]] weight-four result were also excluded
from the target search.
