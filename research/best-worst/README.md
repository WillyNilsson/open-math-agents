# Five-option best–worst choices

A sharp pentagon inequality, a five-option counterexample to combining local tests, and an explicit full list of constraints for cyclically invariant data. Research note and exact verifiers, 30 November 2026.

## Recovering the ranking population

[Identification theorem and proof](IDENTIFICATION.md). For five or more options, every distribution supported on up to three rankings is uniquely determined by its best–worst data, even against alternatives of unrestricted support. Four ranking types can already be indistinguishable on all menus. The four-option threshold is eleven. The finite counterexamples can be checked with `python3 check_identification.py`.

## The pentagon experiment

Label five alternatives 0 through 4 in cyclic order. On every offered menu, a participant reports its highest and lowest alternatives under a strict ranking. Participants can have any population distribution over the 120 rankings. Assume that every menu with two, three, or four options gives equal probability to all possible ordered best–worst pairs on that menu. On the five-option menu, what proportion can pick two **neighbors** of the pentagon?

**The achievable proportions are exactly the interval from 3/10 to 7/10.** This holds without any symmetry assumption on the population or full-menu data. The condition on smaller menus is a condition on observed best–worst responses, so four-option rankings may have a nonuniform distribution even when this condition holds.

Here is an elementary certificate. Average a population over the five rotations, five reflections, and reversal of its rankings. The smaller menus stay uniform, and the probability of neighboring extrema stays the same. This averaging makes the population uniform within each of eight ranking orbits. For an orbit let A and B be the probabilities of best–worst pair (0,1) on menus {0,1,2} and {0,1,3}, respectively. Let C and D be the probabilities of (0,1) and (0,2) on {0,1,2,3}. Let E be one if the ranking puts neighbors first and last, and zero otherwise. Set

    U = 9/20 + A − (3/2)B + 6C − 2D.

The eight possible rows give U ≥ E. The last column specifies an attaining population. Spread each mass equally over all rankings in that orbit.

| Ranking | Orbit size | 20A | 20B | 20C | 20D | E | U − E | Population mass |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 01234 | 10 | 2 | 2 | 2 | 0 | 1 | 0 | 1/10 |
| 01243 | 20 | 2 | 2 | 1 | 3 | 0 | 2/5 | 0 |
| 01324 | 20 | 4 | 2 | 2 | 1 | 1 | 0 | 1/3 |
| 01342 | 20 | 4 | 2 | 1 | 2 | 0 | 3/5 | 0 |
| 01423 | 10 | 2 | 2 | 0 | 4 | 0 | 0 | 7/30 |
| 02314 | 20 | 4 | 6 | 3 | 1 | 1 | 0 | 4/15 |
| 02341 | 10 | 4 | 6 | 4 | 0 | 1 | 2/5 | 0 |
| 02413 | 10 | 4 | 6 | 0 | 2 | 0 | 0 | 1/15 |

Under uniform proper menus the expectation of U equals 9/20 + 1/6 − 1/4 + 1/2 − 1/6 = 7/10. The table's population has uniform proper-menu responses and achieves this bound, as direct counting verifies. Relabeling each alternative j as 2j modulo 5 exchanges all edges and diagonals, giving the lower endpoint and its matching bound. Mixing the two populations gives all intermediate values. More generally the orbit inequality provides an observable upper bound for arbitrary proper-menu data by averaging the four cell frequencies over the indicated label and rank symmetries.

## Six- and seven-option cycles

For six or seven alternatives on a cycle, keep the same experiment: every proper menu has uniform ordered best–worst probabilities, and the outcome of interest is the probability that the two full-menu extrema are neighbors. The exact intervals are [11/40, 21/40] for six and [298/1215, 16837/40020] for seven. These intervals apply to every ranking population. Symmetrizing over rotations, reflections, and reversal preserves the constraints and the objective, so the optimization admits an equivalent formulation with one weight per ranking orbit. There are 38 orbits for six alternatives and 192 for seven.

For each endpoint the corresponding JSON file gives an attaining population and a supporting inequality. Each variable in a supporting inequality is the sum of probabilities over one orbit of a proper-menu response cell. Its coefficient is checked against every ranking orbit, and its aggregate under the stipulated uniform frequencies is checked to equal the endpoint. Mixtures fill each interval. All certificate checks use exact rational arithmetic.

## A failure invisible on every smaller menu

Take every proper menu to be uniform. In the five-option menu give each ordered neighboring pair probability 2/25 and each ordered diagonal pair probability 1/50. This defines positive, normalized frequencies and gives a neighboring pair with probability 4/5, exceeding 7/10. Every proper-menu frequency agrees with the single, uniform five-option ranking population. The counterexample also satisfies all affine equalities of the unrestricted random ranking model. Indeed, denoting the full observation tables of the upper and lower endpoint populations by H and L, the example is (5/4)H − (1/4)L. Symmetry makes each ordered edge equally likely and each ordered diagonal equally likely in both endpoint populations.

All best–worst Block–Marschak inequalities are strictly satisfied. Fix an ordered pair (a,b) and write q for its full-menu probability. For a deleted set of size r, drawn from the other three labels, the best–worst Block–Marschak polynomial is the alternating sum of the observed pair probabilities obtained by restoring subsets of the deleted set. For r = 0, 1, 2, 3 its values here are q, 1/12 − q, q, 1/4 − q, respectively. Both possible q values lie strictly between 0 and 1/12. Thus even adding exact four-option rationalizability and all affine equalities to those inequalities fails on five alternatives.

## All cyclically invariant five-option data

Suppose rotating all labels by one preserves every observed cell, with no restrictions on the individual menus beyond this symmetry. Neither reflection invariance nor uniform proper menus is assumed here. For this case, cyclic_five.json gives a complete affine membership test with 498 irredundant facet inequalities and affine dimension 17. The file lists 17 selected cell frequencies and a leading constant 1 as the coordinate vector t. An input table is in the model exactly when its 160 cells equal the supplied linear reconstruction of t and every listed facet row h satisfies h·t ≥ 0. The key 012:20 means best 2 and worst 0 on menu {0,1,2}. Each vertex in the data file is given as 5t, so entries are integers.

To see completeness, average any generating population over its five rotations. It is then uniform within each of 24 ranking orbits. Conversely each mixture of the 24 orbit averages is attainable. Form the 18-by-24 homogeneous coordinate matrix V, scaling by five. Direct elimination gives row rank 18, including the constant coordinate. A facet contains 17 affinely independent orbit points, giving 17 linearly independent homogeneous columns I. If G is a 24-by-6 basis matrix for the nullspace of V, an evaluation vector w across the 24 orbit points comes from a linear functional on the coordinates exactly when its product with G is zero. When the 17 indices in I have zero evaluations, the potential nonzero values lie on the seven complementary indices T.

For such a set T the seven signed six-by-six minors of G restricted to T give a relation among its rows. If they are all zero, the 17 columns on I are dependent. Otherwise the relation is unique up to scaling. This follows also from the fact that the nullity of the rows on T equals the dimension of the space of linear functionals annihilating the columns on I, namely 18 minus the rank of V restricted to I. Whenever the nonzero entries of the relation agree in sign, I lies in a supporting facet. Iterating over all 346,104 choices of I and deduplicating by support checks completeness. The resulting counts by number of orbit points off the facet are 4 with two, 8 with three, 54 with four, 96 with five, 176 with six and 160 with seven. Their sum is 498. The checker verifies the supplied integer facet coefficients, every reconstruction coefficient and every possible complementary minor.

## Reproducing and applying the results

Run from this directory.

    python3 pentagon_check.py
    python3 check_larger_cycles.py
    python3 verify_facets.py
    python3 test_cyclic_data.py example_table.json
    lean Pentagon.lean

Pentagon.lean independently checks the upper inequality on every one of the 120 rankings, all 160 observed probabilities of the 600-unit endpoint population, and equality in every cell for two disjoint four-type ranking populations. It compiles with Lean 4.6.1 alone. Its proofs use ordinary kernel reduction. The extension from finite checks to mixtures and the symmetry argument are given above.

Among the Python programs, only verify_facets.py needs SymPy. The other programs use the Python standard library. The 160 observed probabilities in an input JSON object can be strings, such as "1/6", to preserve exact values. Supply all keys listed in cyclic_five.json. Use test_cyclic_data.py for data to which cyclic symmetry applies.

## Background and scope

Marley and Louviere formulated the general problem of expressing random ranking consistency in the observed best–worst probabilities. Doignon gave the four-option solution, with 144 facet inequalities, and disproved sufficiency of the Block–Marschak restrictions in general. Colonius subsequently examined four-option representations. Mallahi-Karai and Salamat give a dimension formula for unrestricted numbers of options. The 498-facet result presented here assumes invariance under cyclic relabeling. The full unrestricted five-option inequality description is a separate question. The pentagon bound and counterexample use the unrestricted model. All new results in this note are research calculations pending external review.

- A. A. J. Marley and J. J. Louviere, 2005, [Some probabilistic models of best, worst, and best–worst choices](https://www.sciencedirect.com/science/article/pii/S0022249605000441).
- A. A. J. Marley and J. J. Louviere, 2006, [DIMACS open problem](https://archive.dimacs.rutgers.edu/Workshops/RandomUtility/marley.pdf).
- J.-P. Doignon, 2023, [The best-worst-choice polytope on four alternatives](https://doi.org/10.1016/j.jmp.2023.102769).
- H. Colonius, 2024, [A technical note on finite best-worst random utility model representations](https://arxiv.org/abs/2408.08165).
- K. Mallahi-Karai and M. Salamat, 2026, [On the Dimension of the Best-Worst Choice Polytope](https://arxiv.org/abs/2608.25558).
