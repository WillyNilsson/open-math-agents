# The exhaustive reduction at thirteen alternatives

A Slater order minimizes the number of backward comparisons. A Slater winner heads such an order. A Banks winner heads an inclusion-maximal transitive set. The theorem below is the exhaustion argument used by the programs. Its combination with the computation decides the thirteen-candidate case.

## Degree and extensions

Assume there is a tournament T on 13 alternatives in which the Banks and Slater winner sets are disjoint. Every Slater winner x beats at least six opponents: otherwise moving x from first to last would improve its optimal ranking. If every Slater winner beat exactly six, rotate the first vertex to the end of an optimal order. The resulting order is still optimal, so its first vertex is also balanced. Repetition shows that all thirteen alternatives are Slater winners. The Banks set is nonempty, contradicting disjointness. Fix a Slater winner x with outdegree d≥7.

Write A for the alternatives x beats and I for those it loses to; k=12−d. For y∈I put L(y)={a∈A:a beats y}. Each of these masks must be nonempty because a candidate beating x and everyone x beats would improve an x-first optimum by swapping places with x. As proved in the order-11 and order-12 notes, x is a Banks winner precisely if a transitive subset of A hits every L(y). Since two or fewer nonempty sets always have a transitive transversal (select at most two vertices), k≥3. Only d=7,8,9 remain.

First take the complete list of twelve-candidate tournaments with any Slater outsider (a Slater winner outside the Banks set). Add a thirteenth vertex in every one of the 4096 possible ways. Compute the full Slater and Banks winner sets on each extension. If the extension sweep has no disjoint instance, the remaining hypothetical T has the following property: every twelve-candidate induced subtournament has all its Slater winners in its Banks set.

## The last candidate is forced

Fix an optimum beginning at x, and let y be its last vertex. Deleting y leaves an optimum on T−y beginning at x. The last vertex contributes the same cost, its outdegree, to every order to which it is appended. In particular every Slater winner of T−y is a Slater winner of T.

Removing a vertex from A cannot create a transitive transversal of the k masks. Removing an incoming vertex with a redundant mask constraint also leaves x outside Banks. Either deletion would leave a twelve-candidate Slater outsider. We are outside the extension case, so y must be an incoming vertex whose constraint is essential. Thus some transitive S⊂A hits all masks L(z) for z≠y and misses L(y). Enlarge S, if desired, to an inclusion-maximal transitive subset of A. It still misses L(y), because x would otherwise have a Banks witness.

The vertex y itself is a Banks winner in every orientation on I. The set ranked y, then x, then the transitive S proves it. A candidate from A cannot be prepended because x beats it, and any other incoming z is beaten by a member of S. Extending this chain to a maximal transitive subset keeps y first. Thus y is outside the Slater set of T. Moving y from last to first in our optimum would change its backward cost from its outdegree to its indegree. Therefore y beats fewer than six opponents. It already beats x and d−|L(y)| alternatives in A. We obtain |L(y)|≥d−4.

Every Slater winner w of T−y must be beaten by y. By the extension reduction, w is a Banks winner of T−y. If w beat y, its old Banks witness would still have a maximal transitive extension headed by w in the full tournament, because y could not be added above w. Since appending y preserves the optimality of any optimal order of T−y, w would be a common winner in T. In particular, a candidate in L(y) cannot head any optimal ranking of T−y.

## The reduced ranking check

List all nonisomorphic tournaments on A and all sorted multisets of k nonempty masks. A multiset is viable only if each maximal transitive subset of A is missed by at least one mask. A mask y is essential exactly when it is the unique mask missing some such subset. This condition uses only the graph on A and the masks.

Consider each order σ of the incoming vertices whose last member y is essential and satisfies |L(y)|≥d−4. Remove y, leaving σ′. Compute the best order of A∪{x}∪(I−{y}) among orders that induce σ′ on I−{y}. This optimization omits all internal comparisons of I−{y}, because these contribute the same value to every ranking in this constrained class, whatever the actual orientation on I.

A globally optimal ranking with these properties supplies a restricted optimum of T−y starting at x. Every tied optimum inducing σ′ is also globally optimal on T−y. Therefore the restricted optimum must admit x first and cannot admit any element of L(y) first. If these necessary conditions fail for all eligible σ, the mask multiset can be excluded regardless of the internal tournament on I. Any multiset surviving in at least one orientation is tested by complete, exact tournament DP, optionally using the transitive-I prefilter proved in the order-12 note.

The simple implementation in source/main.cpp checks these necessary conditions and calls the exact solver. The four-shard second run additionally uses the following necessary condition in source/tail_main.cpp. In any competitor inducing σ on I, let R be the set after y. It lies in A∪{x}. For each possible R, the earlier candidates form an optimal σ′-constrained prefix on (A∪{x})−R, followed by y, and the tail R has the ordinary optimal cost on that small induced set. All comparisons across these parts have fixed directions. If this decomposition gives a lower cost than the proposed y-last order, it excludes the candidate. A tie with an x-first competitor and nonempty R⊂A places an outgoing neighbor last in an optimum and returns the tournament to the already checked extension class. For a specified σ′ the recurrence uses the subset of A∪{x} and the index of the first remaining incoming vertex as its state. This accounts for every ranking respecting σ′.

## A faster enumeration for three incoming vertices

When k=3, the three nonempty masks are pairwise disjoint: a common element in two of them and any element of the third would give a two-element transitive transversal. Moreover every triple taking one element from each mask forms a directed three-cycle. Fixing two elements determines both comparisons of every element in the third mask. Varying these elements in turn shows that the three masks are homogeneous cyclic blocks, with all comparisons directed from block 1 to block 2, from block 2 to block 3, and from block 3 to block 1. Conversely these conditions suffice to forbid a transitive transversal.

Here d=9. The eligible last block has at least five elements, so it is unique. For the two other blocks pick their minimum labels u and v in their directed order u→v. Every member of the large block lies in the set of vertices w with v→w→u. Enumerate its subsets of size at least five, then all nonempty subsets of the common out-neighborhood and common in-neighborhood of the large block whose minimum labels are u and v, respectively, and whose edges are uniformly directed from the first to the second subset. This construction enumerates every admissible multiset. source/nine.cpp runs the full solver on all of them.

## From one order to the global minimum

Adding a candidate who loses every pairwise vote preserves both winner sets exactly. In any optimal ranking the additional candidate is last, and every old maximal transitive set acquires it at the end. Thus exclusion at order 13 also excludes every smaller order. The independently verified published construction at order 14 supplies the upper bound.
