# Bounded exploration: recursive short-gap pruning

12 December 2026. ChatGPT research, directed by Willy Nilsson.
This note records an exploratory candidate and exact local evidence. It
does not assert another crossover theorem or change the settled finite
cluster-start theorem.

**Subsequent result in this continuation:** cutoff two was promoted to the
complete written [bulk c-cubed theorem](CUTOFF_TWO_BULK_CROSSOVER.md) after
the screen recorded below. The sections describing missing proof
obligations preserve the earlier exploratory stage. Cutoffs three through
seven remain local screening results. The pruning construction has an
[established East-model antecedent](../LITERATURE_SCOPE_2026-12-12.md).

## Candidate observable

The failed simple extension was to require a longer fixed zero window
before marking an excitation. A two-seed bridge still changes that mark.
The candidate screened here recursively removes short gaps between marks,
so its protection depends on the earlier pruning rather than just on a
fixed forbidden word.

On physical sites, start with a_0(i)=eta_i and retain a permanent mark at
the fictitious position zero. At level s>=1, set

\[
a_s(i)=a_{s-1}(i)\,[1-a_{s-1}(i-s)],
\]

with a_s(0)=1 and marks at negative positions zero. Level one is exactly
the existing cluster-start marker. In a finite chain, the interval witness
is again the sum of g(d)=d(d-1)/2 over distances between surviving marks,
using the same fictitious right endpoint.

After level s, distinct surviving marks are separated by at least s+1.
The update removes all but the first mark in any run of gaps exactly s.
It is equivalent to deleting smallest-gap marks first, breaking equal-gap
ties from right to left, until every gap exceeds the cutoff. The local
dependence radius is R_s=1+2+...+s=s(s+1)/2.

For cutoff two, the interior marker has the explicit formula

\[
a_2(i)=\eta_i(1-\eta_{i-1})
\bigl[1-\eta_{i-2}(1-\eta_{i-3})\bigr].
\]

This distinguishes it from simply demanding two preceding zeros.

## Exact local birth screen

The script `explore_short_gap_pruning.py` fixes an enabled birth at position
zero relative to a local window, with the facilitating excitation at -1.
It enumerates the other excitation positions in the complete radius-R_s
window, for increasing numbers of pre-existing ones. The birth is placed
far enough from both physical endpoints that the boundary cannot affect
the marker update. It compares the actual before/after recursively pruned
anchor sets using integer bit operations.

| Cutoff s | Radius R_s | First number of pre-existing local excitations producing an anchor change |
|---|---:|---:|
| 1 | 1 | 2 |
| 2 | 3 | 3 |
| 3 | 6 | 3 |
| 4 | 10 | 4 |
| 5 | 15 | 4 |
| 6 | 21 | 4 |
| 7 | 28 | 4 |

For each cutoff, all patterns with smaller numbers of local excitations
were checked and produced no anchor change. The data also records every
checked pattern at the first successful level and an explicit example.

At cutoff two, two minimal mechanisms remain. Excitations at offsets
`[-2,-1,+1]` permit removal of the +1 anchor. Excitations at
`[-1,+1,+3]` permit creation of the +3 anchor. Both need three existing
excitations. At cutoff seven, the first successful pattern is
`[-1,+1,+3,+7]`, and the +7 anchor is removed after the birth.

The exact output is retained in `short_gap_pruning_exploration.json`.
This is finite local evidence about the anchor update, not numerical
evidence for a spectral gap or a relaxation exponent.

## Why it merits a later proof attempt

The cutoff-two local rule removes the two-seed pivotal events responsible
for the current cluster-start witness's East energy. A possible next
route would establish an East energy density O(c^2), retain exchange
energy O(1/c), and retain count covariance of order 1/c. If all three
estimates were proved with their required boundary control, they would
suggest coverage down to exchange rates of order c^3.

That conclusion is not established by this screen. The witness jump is
weighted by potentially long gaps, so a rare local pivotal pattern alone
does not determine its Dirichlet energy. Conditional gap moments,
left/right dependence, the covariance and physical boundary clocks remain
necessary proof obligations. A hierarchy for arbitrary cutoff or density
also remains unproved here.

One concrete route for cutoff two is to use the renewal structure of
ordinary cluster starts. Their independent gap is a sum of a positive
geometric(q) occupied run and a positive geometric(c) zero run. The second
pruning removes runs of gaps equal to two. This gives an explicit stopped
renewal description of the remaining anchors, potentially allowing exact
moments and covariance calculations. A complete energy and finite-boundary
proof was not undertaken within this bounded screen.

The published finite theorem remains the c^2-threshold result with
Nc>=4 and constants 600 and 9216. This exploratory note supplies a new
candidate for the next investigation, without extending that claim.
