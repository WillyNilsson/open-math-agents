# A lower bound for a single Boolean identity in disjunction and negation

The shortest single equational axiom for Boolean algebra in the primitive operations disjunction and negation has length **18, 19, or 20**, counting all occurrences of variables and operators on both sides and the equality symbol. The same bounds hold with conjunction in place of disjunction by Boolean duality. The result combines the exhaustive enumeration reported by Branden Fitelson and Matthew Walsh with countermodels for all twelve candidates their archive retained at length 17. Their published archive also gives a derivation from an identity of length 20. The exact minimum remains open.

## Scope and provenance

Fitelson and Walsh report no survivors below length 17 in these signatures. Their search at length 17 in disjunction and negation comprises 113,204 structural forms and 95,946,305 candidate instances. Their two shards leave four and eight candidates, respectively. The present check starts with that published catalogue. The independently implemented checker supplied here validates the countermodels for the survivors. The completeness of the catalogue and its earlier eliminations are inputs from Fitelson and Walsh.

A Boolean identity must hold in every Boolean algebra. A single equational axiom must additionally rule out every algebra outside that variety. Exhibiting one non-Boolean algebra satisfying an identity under *every* assignment refutes its candidacy. A failed proof search would give no such conclusion.

| Signature | Length | Listed candidates | Refuted here | Remaining in this catalogue |
|---|---:|---:|---:|---:|
| Implication and negation | 15 | 7 | 2 | 5 |
| Implication and negation | 16 | 16 | 3 | 13 |
| Disjunction and negation | 17 | 12 | 12 | 0 |
| Disjunction and negation | 18 | 44 | 24 | 20 |
| Disjunction and negation | 19 | 295 | 199 | 96 |
| **Total** | | **374** | **240** | **134** |

Counts refer to the disjunction and implication rows of the authors' indexed table. The dual conjunction candidates are not counted a second time. The equational problem here uses two-sided identities and the ordinary rules of equational logic. The separate O4 and F17 single-formula questions use a different proof system.

## A seven-element example

The catalogue's `EQ_ON_17_s1_0001` asks about the equation `N O N O N O x y z N O O x z y = z`, written in prefix notation. Take the residues modulo seven and put `O(x,y) = x+5y` and `N(x) = 2x`. The inner term `N(O(N(O(x,y)),z))` evaluates to `4x+20y+10z`. The other argument of the outer `O` is `N(O(O(x,z),y)) = 2x+10z+10y`. Applying the outer `N(O(...,...))` gives `28x+140y+120z`, which equals `z` modulo seven. These operations satisfy the candidate identically. But `N(0)=0`, and a nontrivial Boolean algebra has no fixed point of complement. Indeed, if `c` equals its own complement, both `c ∧ ¬c` and `c ∨ ¬c` equal `c`, forcing the bottom and top elements to coincide.

## Construction and certificate verification

All 240 countermodels use a nonzero vector space. We interpret the binary operation as `f(x,y) = A x + B y` and negation as `N(x) = U x`, for linear operators `A,B,U`. Consequently `N(0)=0`. A term is linear in the direct sum of its variable spaces, so its equality to the right-hand variable is precisely an equality of its variable coefficients.

For 92 rows the certificate provides a prime and three explicit square matrices. The checker evaluates the candidate at each vector of the standard basis of the direct sum, which suffices for all assignments by linearity. The dimension is positive in every case.

For the other 148 rows it supplies a finite presentation of a nonzero associative algebra over the two-element field. Start with the free associative algebra on three letters and impose the supplied word reductions. Take its left regular module as the vector space and use left multiplication by the named letters as `A,B,U`. The operators need not commute. The empty word denotes the multiplicative unit. An empty list on the right of a rule denotes the zero polynomial.

Each rule replaces its leading word by a sum of strictly smaller words in degree-lexicographic order. This order is well founded and preserved under concatenation on either side. The checker verifies every overlap and inclusion ambiguity, reducing the two one-step outcomes and comparing their normal forms over the two-element field. By the Diamond Lemma for ring theory, words containing no leading word as a subword form a vector-space basis of the quotient. No leading word is empty. The empty word is therefore a basis element distinct from zero, establishing that the model is nontrivial. Finally, the checker reduces all variable coefficients of the candidate and compares each with the appropriate zero or unit. The identity holds for every assignment by associativity and distributivity. This construction also works when the quotient is infinite dimensional.

Four of the twelve length-17 rows have finite matrix certificates and eight have word-reduction certificates. The download contains the witness for each individual row. The strings naming operators in a word certificate identify, in order, the operators used for the first binary argument, second binary argument, and unary argument.

Run `python3 verify.py` from any directory. Only the Python standard library is needed. The script authenticates the supplied Fitelson–Walsh ledger by SHA-256, parses each prefix equation, checks every model, and verifies coverage of the full twelve-row family. It does not run a search. The upstream ledger and its original MIT copyright and license are included as `equational_survivors.tsv` and `UPSTREAM-LICENSE.txt`.

## Two historical Sheffer candidates

`Sheffer.lean` independently checks finite countermodels for C12 and C15 from McCune and colleagues' 2002 catalogue. Both are previously reported negative cases. Each formal theorem provides an operation satisfying the candidate on all triples while failing commutativity, an identity of every Boolean NAND or NOR operation.

* **C12.** Use the 16-element field with `t⁴+t³+t²+t+1=0` and `x|y = t x+(1+t)y`. The polynomial is irreducible over the two-element field since a primitive fifth root of unity has degree four. The operation gives `0|1 = 1+t` and `1|0=t`. The equation is `((((y|x)|z)|z)|(x|(z|y)))=x`. This is the mirror of Veroff's A19, which matches case 19 in Wolfram's 2002 book. Wolfram had already reported a non-Boolean interpretation for this case.
* **C15.** Use the nine-element field with `b²+b−1=0` and `x|y = (1−b)x+by`. In the basis `1,b` these are exactly the two matrices that Quantavane reported. The equation is `(((y|(z|x))|y)|(x|(y|z)))=x`.

Run `lean Sheffer.lean` with core Lean 4.6.1. The two theorems each report only `propext` under `#print axioms`. The formal check covers all 4,096 and 729 input triples, respectively. The modern catalogue certificates above are checked in Python.

## Sources

* Branden Fitelson and Matthew J. Walsh, *New Short(est) Single Axioms for Classical Logic*, [authors' project](https://www.fitelson.org/project.html) and [pinned lower-bound inventory](https://github.com/fitelson/new-shortest-single-axioms-classical-logic/blob/7c61b5f1ddf2e3951827a4f697e6d488568da521/results/equational_lower_bounds/README.md).
* Their [candidate ledger](https://github.com/fitelson/new-shortest-single-axioms-classical-logic/blob/7c61b5f1ddf2e3951827a4f697e6d488568da521/results/candidate_index/equational_survivors.tsv), reproduced under the upstream MIT license, SHA-256 `83d18b2ad8123dbc9ead9f405ebfe1d6b0dff21d2e8e141b55655fc87517d625`.
* George M. Bergman, [The Diamond Lemma for Ring Theory](https://doi.org/10.1016/0001-8708(78)90010-5), *Advances in Mathematics* 29 (1978), Theorem 1.2.
* William McCune, Robert Veroff, Branden Fitelson, Kenneth Harris, Andrew Feist and Larry Wos, [Short Single Axioms for Boolean Algebra](https://doi.org/10.1023/A:1020542009983) and the authors' [original list](https://www.cs.unm.edu/~mccune/papers/basax/open-16) and [correspondence of candidate names](https://www.cs.unm.edu/~veroff/BA/clauses.txt).
* Stephen Wolfram, [Searching for logic axioms](https://wolframscience.com/nks/notes-12-9--searching-for-logic-axioms/), *A New Kind of Science* (2002), p. 1174. [Quantavane's C15 account](https://quantavane.com/achievements/theorems/) supplies its two matrices.
