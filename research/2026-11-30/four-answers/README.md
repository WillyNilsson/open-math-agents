# Four answers on matrices, tableaux, and root systems

This collection gives written answers to four MathOverflow questions listed on Left to Solve. It includes the mathematical arguments, citations, illustrations, standalone Lean files, axiom audits, and independent computational checks. Prepared in Willy Nilsson’s research workspace with ChatGPT assistance, 30 November 2026.

[Read the nine-page paper](Four-Mathematical-Answers.pdf) · [Download the source archive](Four-Mathematical-Answers-Sources.zip) · [Reproduce the checks](reproduce.md)

| Question | Result and scope |
| --- | --- |
| [Łukasz Grabowski (2010)](https://mathoverflow.net/questions/40465) | The two proposed rational-or-transcendental dichotomies fail. For every integer degree from two onward, a regular language over the same bounded matrix alphabet gives that exact degree both for the generating function and at every reciprocal of an integer at least two. The broader value-classification problem stays open. |
| [Richard Stanley (2015)](https://mathoverflow.net/questions/198984) | Every maximizing semistandard tableau shape at prescribed asymptotic area has the stated limit, including convergence of extreme rows. The equilibrium density is due to [Colomo and Pronko (2013)](https://doi.org/10.1103/PhysRevE.88.042125). |
| [Jeffrey Adams (2010)](https://mathoverflow.net/questions/38992) | The squared lengths of orthogonal projections give a uniform proof of the Coxeter-number identity. Adams had previously checked the identity by type. |
| [Radek Adamczak (2009)](https://mathoverflow.net/questions/8558) | A finite binomial sum gives every moment of the limiting squared singular-value distribution of a shifted matrix. The random-matrix identification uses the [published transform equation](https://math.nyu.edu/~bourgade/papers/CircularBulk.pdf). |

The Lean sources establish specified components for Grabowski's question and the full formal power-series evaluation for Adamczak's. The PDF identifies the mathematical steps linking these statements to the original questions. The arguments for Stanley and Adams are written proofs. This is a public research note with its own verification materials. Independent review and registry decisions are separate.
