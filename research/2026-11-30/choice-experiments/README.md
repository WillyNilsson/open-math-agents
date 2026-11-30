# Which choice experiments identify a behavioral type?

Paul J. Healy and Greg Leo closed their 2026 *Journal of Economic Theory* article with two conjectures about expanding their method from rankings to deterministic choices. This note gives proofs of both conjectures for every finite set of alternatives, explains how to work with a restricted set of menus, and describes the graph when a participant can report all tied favorites. The results concern identification under specified observation rules. Actual response noise, truthful elicitation and the prevalence of a behavioral type require empirical evidence.

[Read the five-page paper](Choice-experiments.pdf) · [LaTeX source](Choice-experiments.tex)

1. [Two conjectures on deterministic choice experiments](Two-conjectures-on-choice-experiments.md). A set of questions determines a subject’s type exactly when it includes every menu where changing that answer alone can change the type. Restricting the full choice graph to subjects who maximize a strict ranking gives the graph of adjacent swaps, with the right menu labels. Baldiga and Green’s 2013 sorting result supplies a central step in the second conclusion.
2. [When only certain menus are feasible](menu-restrictions.md). Different rankings can become observationally identical. The graph has an explicit description after identifying those rankings, and connects to the known geometry of hypergraphic polytopes.
3. [When a participant reports all tied favorites](weak-order-extension.md). The exact edge rule includes overlapping changes of favorite sets as well as swaps, splits and merges. We prove the rule, enumerate the graph's edges, and give examples. This assumes the participant reports the full set of tied favorites on every offered menu.

## Checks and sources

[ChoiceClassification.lean](ChoiceClassification.lean) formalizes the first conjecture over an arbitrary finite family of menus with arbitrary feasible responses and any assignment of subjects to types. It also proves the boundary menus form a sufficient experiment. Run `lean ChoiceClassification.lean` with Lean 4.33.1 and its standard library. [Axiom audit](ChoiceClassification.log)

[RankingGraph.lean](RankingGraph.lean) proves the adjacent-swap criterion for arbitrary finite strict rankings, the exact edge labels and the equality condition in the Hamming triangle inequality. [Axiom audit](RankingGraph.log) · [MenuPaths.lean](MenuPaths.lean) proves, for any finite product of admissible-response types, that the shortest-path interval consists precisely of coordinatewise endpoint reports. [Axiom audit](MenuPaths.log). These files also use only the standard library. The two extensions are supplied as written proofs.

The companion scripts independently enumerate finite cases. [Strict rankings and unrestricted choices](verify_choice_graphs.py) · [Output](finite-checks.txt) · [Restricted menu families](verify_menu_restrictions.py) · [Output](menu-restriction-checks.txt) · [Tied favorites](verify_weak_orders.py) · [Output](weak-order-checks.txt)

Prepared in Willy Nilsson’s research workspace with ChatGPT assistance, 30 November 2026. The notes link to the original conjectures and identify prior mathematical ingredients. [Healy and Leo’s article](https://doi.org/10.1016/j.jet.2026.106191) · [Authors’ full text](https://healy.econ.ohio-state.edu/papers/Healy_Leo-Minimal_Experiments.pdf)
