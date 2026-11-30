# Four answers on matrices, tableaux, and root systems

## Written proofs

`paper/report.tex` includes all four sections and the tableau illustration. With a standard LaTeX installation, run `pdflatex report.tex` twice from `paper`. Links to the original questions and to the papers used are in the text. The two-sided tableau density is due to Filippo Colomo and Andrei Pronko (2013). The shifted circular-law transform is due to earlier random-matrix work and is stated in Bourgade, Yau and Yin, equation (3.1).

## Lean checks

The proofs use Lean 4.33.1 and mathlib revision `0df444a360eaa60ab8c11dca51a86af692955474`. Extract `lean/` in a matching Lake project. From the project root, `lake env lean lean/FILENAME.lean` checks each self-contained file. For the files that import `MO8558`, first run `lake env lean -R lean -o lean/MO8558.olean lean/MO8558.lean`. Then run `lake env bash -c 'export LEAN_PATH="$PWD/lean:$LEAN_PATH"; lean -R lean lean/MO8558Canonical.lean'`. This also works for any other proof in the archive that imports `MO8558`. Each `.log` records the actual axiom audit. The files use only the standard axioms `propext`, `Classical.choice`, and `Quot.sound`.

* `MO40465Blocks.lean` proves the nullity formula for a Dirichlet path and the exact sum of nullities over all block words of every positive length, for every integer degree parameter at least two. The coefficient calculation is performed over the rationals. Rank is unchanged by extending scalars to the complex numbers.
* `MO40465Degree.lean` proves irreducibility of the bivariate cover over a rational function field.
* `MO40465Quarter.lean` proves the rational specialization irreducibility criterion for the integer trinomial. Its theorem `reciprocal_integer_irreducible` applies to all reciprocals `1/h` of integers `h ≥ 2`.
* `MO40465Fuss.lean` constructs the Fuss–Catalan series, proves the all-orders coefficient formula and proves its rational relation to the binomial series. It imports `MO8558` for general Lagrange inversion.
* `SlidingWindowDFA.lean` proves that a regular word language can be recognized from its valid sequences of overlapping triples, which encode the diagonal matrix windows.
* `MO8558.lean` proves the all-orders explicit moment formula from the algebraic equation of the shifted circular-law transform. It includes a formal proof of the Lagrange inversion step. The identification of the analytic limit law is supplied by the published transform theorem.

* `MO8558Canonical.lean` constructs the moment series by finite iteration, proves existence and uniqueness of the normalized cubic branch, and evaluates each of its coefficients. The theorem `canonical_moments` has no series hypothesis.

The tableau limit and the Coxeter-number identity are given as written proofs. These files have no registry submission or proof number for the four new answers.

## Reproduce the finite checks

* `python3 checks/check40465fixed.py` enumerates all words of one through eleven blocks for every parameter from 2 through 10. It checks tridiagonal determinants, binomial counts and decoding of the windows.
* `python3 checks/verify8558.py` compares 3,321 polynomial coefficients with a second recurrence from noncrossing pairings, through order 80.
* `python3 checks/stanley_plot.py` enumerates all 12-element subsets of 24 lattice sites and extracts exact maximizers for four integer areas. It plots them against the explicit density, checks normalization and area numerically, and writes the diagram to `checks/`. Requires NumPy 2 or later, SciPy and Matplotlib.
