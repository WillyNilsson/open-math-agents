# All eleven-candidate elections have a common Banks and Slater winner

This is a computer-assisted finite proof. Among eleven-candidate majority tournaments, exactly 877 isomorphism classes have a Slater winner which is outside the Banks set. In each such tournament at least two candidates belong to both winner sets. The 2010 result of Östergård and Vaskelainen identifies 11 as the minimum order for the existence of a Slater winner outside Banks and supplies a 14-candidate tournament with disjoint winner sets. Combining those two results with the computation below gives a lower bound of 12 and an upper bound of 14 for the smallest order with disjoint winner sets.

## The reduction

An election is represented by a tournament. Write u→v when u wins the pairwise contest. A Slater winner can appear first in a linear ordering minimizing the number of backward arcs. A Banks winner can appear first in an inclusion-maximal transitive subtournament. For a potential Slater winner x outside the Banks set, write A for the candidates x beats and I for the candidates which beat x. Set d=|A| and k=|I|.

**Degree bound.** Consider an optimal order beginning with x. Moving x to the end replaces k backward arcs by d backward arcs. Thus d≥k. Also x must be uncovered. Indeed, if y beats x and every vertex x beats, swap the positions of y and x in that optimal order. The arc y→x now agrees with the order. For each vertex between them the combined contribution of its two comparisons with x and y can only decrease or stay the same, since x beating that vertex implies that y beats it. All other contributions are unchanged. This strictly improves the order. Consequently for every y∈I its set L(y)={a∈A:a→y} is nonempty.

**Banks criterion.** The vertex x is a Banks winner exactly when A contains a transitive subset S such that S intersects L(y) for every y∈I. Necessity follows by deleting x from a maximal transitive subset headed by x. If an incoming y were to beat every member of the remaining subset, it could be prepended, contradicting maximality. For sufficiency, enlarge {x}∪S to a maximal transitive set in the finite tournament. Any newly added candidate ranked before x would have to beat x and all members of S. The intersection condition excludes every such candidate. Thus x is still first. The empty subset is allowed and covers the case I=∅. It is equivalent to examine only inclusion-maximal transitive subsets of A because extending a subset preserves all its intersections.

If |I|≤2, select one member from each nonempty L(y). The resulting set has at most two elements, so it is transitive. The Banks criterion would make x a Banks winner. It follows that k≥3. Since d+k=10, every possible outside Slater winner has d=5, 6, or 7.

Fix an isomorphism representative of the tournament on A. The data for the incoming vertices consist of a multiset of k nonempty subsets L(y) of A together with an internal tournament on the k incoming vertices. Incoming vertices can be renamed to put their subset masks in nondecreasing numeric order. Every orientation of their mutual comparisons is subsequently tested, including those between vertices with identical subsets. This represents every rooted tournament of interest at least once. Reject a multiset if some transitive subset of A intersects every L(y), using the Banks criterion above. Equivalently, retain it exactly when for each maximal transitive S in A there exists a y whose subset mask misses S.

## Counts

| Outdegree d | Tournaments on A up to isomorphism | Retained multisets | Rooted records tested | Records with x a Slater winner outside Banks | Disjoint |
|---:|---:|---:|---:|---:|---:|
| 5 | 12 | 25,539 | 26,151,936 | 933 | 0 |
| 6 | 56 | 42,334 | 2,709,376 | 0 | 0 |
| 7 | 456 | 12,890 | 103,120 | 0 | 0 |
| Total | 524 | 80,763 | 28,964,432 | 933 | 0 |

Any counterexample has a Slater winner because the set of rankings is finite. If both winner sets were disjoint, choosing any Slater winner as x would produce a record in this enumeration. None does.

## Independent checks

The small input catalogues are from Brendan McKay. check_catalogues.py independently relabels each representative in every possible way and verifies that their orbits are disjoint and cover every labeled tournament of the corresponding order. Consequently the computations can be reproduced from the included data without access to any external catalogue.

global11.cpp computes the least number D(S) of backward arcs on each subset by choosing its first candidate v and minimizing D(S−{v}) + indegree(v in S). global11_bottom.cpp instead minimizes D(S−{v}) + outdegree(v in S) by choosing the last candidate. From the second recurrence a candidate is first in some optimum exactly when the optimal cost without it plus its indegree equals the global cost. All arithmetic is exact. Even the total number of arcs is only 55, safely below all stored cost sentinels and byte limits. Independent internal orientations are packed into lanes of a 64-byte vector for speed. The two replays give identical counts, and the latter outputs every exceptional record.

check_outsiders.py computes Slater winners by exact scalar subset dynamic programming. It computes Banks winners from inclusion-maximal subsets on which the optimal backward-arc cost is zero. Every one of the 933 printed records contains between two and seven common winners. The resulting histogram by number of common winners 2, 3, 4, 5, 6, 7 is respectively 289, 192, 343, 67, 35, 7. These counts concern rooted records before isomorphism removal.

classify.py repeatedly refines vertex colors by the multiset of colors of outgoing neighbors, then tries every labeling inside unresolved color classes and retains the smallest bit code. This yields 877 isomorphism classes with or without the distinguished root. Color refinement only restricts to isomorphism-invariant partitions. The final permutation step makes classification exact.

## Reproduce

Use Python 3.10+ and a GNU-compatible C++20 compiler supporting 64-byte vector extensions. The supplied results were reproduced with g++ and local CPU tuning. Compile from this directory.

~~~sh
python3 check_catalogues.py
g++ -O3 -std=c++20 -march=native global11.cpp -o scan
g++ -O3 -std=c++20 -march=native global11_bottom.cpp -o bottom
for d in 5 6 7; do
  ./scan "$d" < "tourn$d.txt"
  ./bottom "$d" < "tourn$d.txt" > "bottom-$d.txt"
done
python3 check_outsiders.py
python3 classify.py
~~~

The files global-5, global-6, and global-7 record the first computation. The bottom-*.txt files record the opposite-direction computation, including the 933 exceptions in outgoing adjacency-mask format. Candidate labels 0 to 10 are encoded by bit positions, and x is candidate 10. The exact mathematical result here concerns eleven-candidate tournaments. The general minimum still requires a 12-candidate witness or additional exclusions.

## References

- Östergård and Vaskelainen, A tournament of order 14 with disjoint Banks and Slater sets (2010). https://doi.org/10.1016/j.dam.2009.10.003
- Brandt and coauthors, The Banks set and the bipartisan set may be disjoint (2025), introduction, for the previously reported range. https://doi.org/10.1007/s00355-025-01608-8
- McKay, Combinatorial Data, upper-triangular tournament adjacency encodings. https://users.cecs.anu.edu.au/~bdm/data/digraphs.html

This is an AI-assisted research computation, published for independent review.
