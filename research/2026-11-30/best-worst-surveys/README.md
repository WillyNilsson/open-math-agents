# How many survey questions can hide an inconsistent ranking model?

A best–worst survey records the favorite and the least favorite item on each offered menu. The model asks whether a single distribution of strict rankings explains the response probabilities on every menu. We prove that, for ten items, an inconsistent table can pass **every possible panel of nine questions**. There are 1,013 possible questions in this example. Ten specific four-item questions reveal the inconsistency. A proof works for arbitrarily many items.

We also give an exact three-block calculation of the sharp bound on any integer-weighted score of best–worst survey responses. Together with the classical revealed stochastic preference criterion, it gives a finite, generally redundant test in observed probabilities for any finite set of menus. The computationally expensive enumeration of all necessary score directions remains an obstacle. The general structural classification sought in the Marley literature remains open.

- [Mathematical proofs, finite coefficient bound, and relation to earlier work](Proofs.md)
- [Exact integer implementation](triangle.py) and [replayable tests](check.py)
- [Reconstruction of Doignon’s 144 four-item facet scores](four.py)
- [Lean formalizations and axiom audits](lean)

## Reproduce

Use Python 3.10 or later in this directory. The first two commands use the standard library. The third also uses SymPy.

```sh
python check.py
python check.py --ten
python four.py
```

To export all 23,040 ordered response probabilities on the 1,013 menus as exact fractions, run `python survey.py > survey.csv`. Adding `--noise 1/10` gives every feasible response positive probability and preserves the ten-question obstruction. [Data generator](survey.py)

The ordinary tests compare complete score histograms on 59 independently generated signed scoring systems with direct enumeration of every ranking, up to nine items. In the ten-item example, the ten probes give expected score 20/3. The highest possible score across all 3,628,800 rankings is 6. Exactly 17,596 rankings attain it. A separate [direct enumeration in C++](count_ten.cpp) reproduced [every count](direct-ten.txt). The suite also checks the missing-pair construction against all 1,013 menus. [Simulation-free integer checks](checks.txt) · [Ten-item score histogram](ten-score.txt) · [Four-item audit](four-check.txt)

Lean 4.33.1 checks the menu endpoint and score decomposition, the integer trace and maximum decoder, and the Boolean cut and missing-pair lemmas. The note gives the complete probability construction, its application to unrestricted rankings, and the convex separation argument in writing. The endpoint and contraction files use the Lean standard library. The panel files use [the tested mathlib revision](https://github.com/leanprover-community/mathlib4/commit/0df444a360eaa60ab8c11dca51a86af692955474). The ten-question file uses the literal four-item menus and proves the incompatibility of their ten observed success rates with any real-weighted finite mixture of rankings. [Menu endpoints](lean/MenuEndpoints.lean) · [Three-block contraction](lean/ThreeBlock.lean) · [Odd panels](lean/OddPanels.lean) · [Literal ten-question certificate](lean/TenQuestions.lean)

Working note prepared in Willy Nilsson’s research workspace with ChatGPT assistance, 30 November 2026. This public working note has not undergone peer review.
