# Three voters separate the Banks, Slater and Copeland sets

A tie-free majority election on 50 candidates and three strict ballots has the following pairwise-disjoint winner sets.

| Rule | Winning candidates |
|---|---|
| Banks | 6, 7, 9, 10, 12, 13, 16, 17, 37 |
| Slater | 19 |
| Copeland | 11 |

Candidate 11 wins 32 of 49 pairwise contests. A Slater order reverses at least 278 majority edges, and an order attaining that minimum starts with candidate 19. Every equally good order has the same first candidate. The file `ballots.json` contains the three full strict rankings in decreasing order of preference. The file `verify.py` uses the Python standard library and reconstructs all 1,225 pairwise majority comparisons directly from the ballots.

This proves that the minimum number of voters needed for this three-way separation is three, under strict ballots and a tie-free simple majority relation. A single ballot induces a transitive tournament. Two strict ballots inducing a tie-free tournament must agree on every comparison. In a transitive tournament all three rules elect the first candidate. The minimum number of candidates for three-way separation is a separate problem. The example gives an upper bound of 50.

Brandt and Grundbacher's 2025 paper, footnote 1, attributes a 139-candidate example with all three winner sets pairwise disjoint to Laffond and Laslier (1991). Their introduction separately describes an example with 75 candidates separating Banks and Slater. The 50-candidate construction here is smaller than the 139-candidate example cited there.

## Calculating the winners

A directed edge from candidate a to candidate b means that a majority prefers a to b. A Copeland winner maximizes the number of outgoing edges. A Banks winner ranks first in some inclusion-maximal transitive subtournament. A Slater winner ranks first in some total order that minimizes the number of majority edges running backwards.

The ballots partition the candidates into eight blocks, numbered in ascending order of their smallest label. The sizes are 13, 2, 1, 2, 1, 14, 3, 14. Every comparison between two blocks goes in the same direction. The verifier checks this property against the full tournament. Blocks two through eight are transitive, with candidates in ascending order. The first block has a majority cycle internally. The three voters order the blocks as follows.

| Voter | Block order |
|---|---|
| 1 | 2, 3, 5, 6, 4, 8, 1, 7 |
| 2 | 1, 4, 5, 7, 3, 6, 8, 2 |
| 3 | 8, 7, 1, 2, 6, 3, 4, 5 |

The outer tournament is induced by candidates 1, 2, 4, 5, 6, 7, 10 and 13 of the Östergård–Vaskelainen 14-candidate tournament. The construction replaces each outer candidate by its block. The 13-candidate block supplies a Copeland winner outside its Banks set, a property exhibited by Moulin in 1986 and proved by Hudry to require at least 13 candidates.

### Banks winners

A subset of candidates is transitive exactly when the blocks it meets are transitive in the outer tournament and its intersection with each block is transitive inside that block. For the forward direction, choose one representative in each occupied block. Conversely, order the occupied blocks transitively and concatenate their internal transitive orders. A transitive subset is inclusion-maximal exactly when both the outer block subset and all its local subsets are inclusion-maximal. A possible local extension or an outside block that extends the outer order would immediately extend the full subset. Conversely, any extension by a single candidate would extend one of those two components.

The eight outer vertices have 11 inclusion-maximal transitive subsets. Their heads are blocks 1, 3, 4, 8. The first block has 39 inclusion-maximal transitive subsets with heads 6, 7, 9, 10, 12, 13. The heads of blocks 3, 4, 8 are candidates 16, 17, 37. Combining these gives the stated nine Banks winners. The verifier identifies all directed triangles and enumerates all inclusion-maximal triangle-free subsets within each of these small tournaments.

### Slater winners and interleaved orders

Let the size of block i be wᵢ. Give every reversed comparison between blocks i and j the weight wᵢwⱼ in an order of the blocks. An optimal weighted block order, with optimal local orders concatenated, incurs the minimum weighted block cost plus the sum of the local minimum costs.

To prove this is optimal among *all* orders, take any candidate order, including one that interleaves blocks. Select one candidate independently and uniformly from each block. Read those representatives in the given order. For a pair of blocks, the expected cost of its weighted comparison is the actual number of backward comparisons between those two blocks in the candidate order. Summing shows that the total between-block cost is at least the minimum weighted block cost. The within-block costs separately exceed or equal their local minima, proving the assertion.

Equality also determines all possible heads. Every local order must attain its own minimum, and every possible order of sampled representatives must incur the minimum weighted block cost. If candidate x is first, the event that x is selected as its block's representative has positive probability. On that event, x's block is first in an optimal weighted order. Conversely, any local winner in a block that can rank first optimally can rank first in a global optimum by concatenating suitable optima.

The unique optimal block order is 5, 8, 1, 7, 2, 3, 6, 4, with cost 262. The sole candidate in block 5 is 19. The 13-candidate block contributes a minimum cost of 16, the other blocks contribute zero, and the full minimum is 278. The verifier checks the outer cost and heads both by enumerating all 40,320 block orders and by dynamic programming over subsets.

### Reproduction and sources

Run `python3 verify.py` alongside `ballots.json`. The proof's arithmetic uses only integer counts. The result is a directly checkable construction pending external review.

- Gilbert Laffond and Jean-François Laslier (1991), [Slater’s winners of a tournament may not be in the Banks set](https://doi.org/10.1007/BF00183047).
- Felix Brandt and Florian Grundbacher (2025), [The Banks set and the bipartisan set may be disjoint](https://doi.org/10.1007/s00355-025-01608-8).
- Patric R. J. Östergård and Ville P. Vaskelainen (2010), [A tournament of order 14 with disjoint Banks and Slater sets](https://www.sciencedirect.com/science/article/pii/S0166218X09003904).
- Hervé Moulin (1986), [Choosing from a tournament](https://doi.org/10.1007/BF00292732).
- Olivier Hudry (1999), [A smallest tournament for which the Banks set and the Copeland set are disjoint](https://papers.ssrn.com/sol3/papers.cfm?abstract_id=140231).
