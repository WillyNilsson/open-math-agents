# What best–worst surveys can identify

Suppose a survey asks respondents to name the best and worst options on a menu. Each respondent has a strict preference ranking, and the population distribution on rankings is the same across menus. Given the exact joint response probabilities, how many different preference types can the survey reliably recover?

[Read the five-page working paper](Best-worst-rankings.pdf) · [LaTeX source](Best-worst-rankings.tex)

| Number of alternatives | Guarantee against every competing population | First possible failure |
|---|---|---|
| 2 or 3 | Every population is identified, including all weights. | The full menu reveals the whole ranking. |
| 4 | Every population with at most 11 distinct rankings is identified. | The uniform laws on the 12 even and 12 odd rankings agree. |
| 5 or more | Every population with at most 3 distinct rankings is identified. Menus of size at most 4 suffice. | Two populations can have 4 types each, with no ranking in common, and agree on every menu. |

The four-alternative result follows from Doignon's published parity characterization. The proof for larger sets combines four-item restrictions with a fact about binary comparisons. Three distinct strings of comparisons can be separated by two coordinates. Their occupied cells, together with two-comparison probabilities, then determine every remaining comparison within each cell. This proves uniqueness even against a competitor with arbitrarily many types. [Doignon (2023)](https://doi.org/10.1016/j.jmp.2023.102769)

**An indistinguishable pair.** List options in order from favorite to least favorite and give each ranking in a column probability one quarter.

| Population 1 | Population 2 |
|---|---|
| EABCD | EABDC |
| EBADC | EBACD |
| ABDCE | ABCDE |
| BACDE | BADCE |

Every ordered response has the same probability in both columns on all 26 nontrivial menus. The construction extends to any larger alternative set by appending the same fixed alternatives. [Five-item Lean certificate](lean/FiveItems.lean)

**A survey-design consequence.** Every individual four-item menu is necessary to guarantee identification of even two types. For any chosen quartet ABCD, give equal weights to ABCD and BADC in one population, and to ABDC and BACD in another. Append all outsiders in the same fixed order. If any outsider is offered, the worst is fixed and the best reads at most one pair orientation. A proper subset of the quartet also reads at most one orientation. Only the exact quartet distinguishes the populations. With ten options a guaranteed design therefore needs all 210 four-item questions, even when all larger menus are available. [Proof on page 2](Best-worst-rankings.pdf)

## Which survey tables can arise?

Marley and Louviere presented the characterization problem at DIMACS in 2006. Doignon gave the full four-item affine description in 2023. The paper proposes a recursive affine characterization for every finite size. It gives two finite rules for constructing all facet inequalities directly in the observed probabilities. A facet bounds a face of codimension one in the space of feasible probability tables. General procedures for converting a finite vertex set into inequalities have long existed. Here the recursion uses the survey's observed full-menu endpoints and the child model on two fewer items. Whether this meets the structural characterization sought in the literature merits independent review. [Original problem](https://archive.dimacs.rutgers.edu/Workshops/RandomUtility/abstracts.html) · [Doignon's account](https://mathpsych.org/presentation/994)

- [Conditioning on the two endpoints](Endpoints.md) determines the possible remaining survey data for each observed distribution of full-menu reports. A rank test selects exactly the facets. The proof also shows that nonnegativity of each full-menu report defines a facet for every size.
- [Pages 3–4 of the paper](Best-worst-rankings.pdf) give a second construction from the inequalities on two fewer options. It selects minimal positive linear dependences, checks the tight-face dimension, and converts every retained inequality to observable coordinates. These constructions use classical [Cayley-polytope geometry](https://doi.org/10.1007/s100970050003) and [disjunctive programming](https://doi.org/10.1016/S0167-5060(08)70342-X).
- [A facet valid for every size](Segment-facet.md) compares three exact probabilities of consecutive ranking segments. All alternatives are essential to the inequality. At five items the equality face contains 112 of 120 rankings and has affine dimension 84 in a model of dimension 85. [A finite lifting test](Segment-lifting.md) handles a broader family of such inequalities.
- [All observational ambiguities](Kernel.md) gives a basis for all signed changes of ranking frequencies that preserve every response. At five items, 34 explicitly specified changes form a basis even for integer respondent counts. An exact determinant of +1 certifies integer generation. For arbitrary finite sizes the proof combines ranking-deletion spaces with an explicit first-and-last-item calculation. See [prior work on ranking decomposition](https://arxiv.org/abs/1601.00399) and the [prior dimension formula](https://arxiv.org/abs/2608.25558).

Both facet generators reproduce the entire four-item catalog, including its 26 affine equalities and 144 facets. Their outputs were checked against the 24 rankings and the known even–odd indexing. The complete five-item facet catalog has not been generated. The all-size feasibility and kernel arguments are mathematical proofs in the paper and supplements. The exact numerical checks cover the sizes specified below.

## Reproduce the checks

The Lean sources were checked with Lean 4.33.1 and Mathlib revision `0df444a360eaa60ab8c11dca51a86af692955474`. From a built Lake project with those dependencies, run `bash /path/to/this/directory/lean/check.sh`. It recompiles in a fresh temporary directory and compares the axiom reports to the included logs.

| Lean source | Scope |
|---|---|
| [Sparse.lean](lean/Sparse.lean) | A nonnegative distribution mimicking a law supported on up to three states is unique when separating binary features agree in first and second moments and total mass agrees. |
| [FourKernel.lean](lean/FourKernel.lean) | The signed four-item ambiguity is exactly parity. Covers the eleven-type guarantee and sharp twelve-type example. |
| [SparseLocal.lean](lean/SparseLocal.lean) | The four-item tables give the needed comparison moments on arbitrary finite item sets. |
| [RankingIdentification.lean](lean/RankingIdentification.lean) | Instantiates the general theorem on actual strict total rankings, with their induced orders and best–worst report probabilities. |
| [FiveItems.lean](lean/FiveItems.lean) | Two disjoint four-type populations have equal response counts on every subset of five items. |
| [EssentialMenu.lean](lean/EssentialMenu.lean) | Two different two-type populations agree on every offered menu except the designated quartet, with an arbitrary common outside suffix. |

The computational certificates use Python 3 and SymPy. From this directory, run the following commands.

```sh
python facets.py 4 > /tmp/endpoint-facets.jsonl
python circuit_recursion.py --catalog 4 > /tmp/recursive-facets.jsonl
python check_four_catalogs.py /tmp/recursive-facets.jsonl /tmp/endpoint-facets.jsonl
python circuit_recursion.py --check
python certify_five.py
python segment_trades.py
python five_kernel.py
python kernel.py
```

[The four-item catalog](four-facets.jsonl) stores an affine-coordinate header and one line per facet. The recursive catalog includes its coordinate order, a matrix reconstructing all observations from the pivot coordinates, and primitive coefficients for every inequality. Larger catalogs grow rapidly. The standalone [kernel generator](kernel.py) computes an exact basis on any specified finite set size and runs its built-in checks through seven alternatives. [Kernel check output](kernel-checks.txt)

Prepared in Willy Nilsson's research workspace with ChatGPT assistance, 30 November 2026. This working paper and its supplements are public for independent review. Priority for the results beyond the cited literature has not been established.
