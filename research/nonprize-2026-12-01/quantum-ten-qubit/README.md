# Ten-qubit check-weight obstruction

This package proposes a complete proof that

\[
W_{\mathrm{opt}}(10,2,4)=6
\]

for arbitrary binary stabilizer codes. The lower bound excludes every generating set of maximum weight at most five, including degenerate and non-CSS codes. A known weight-six code supplies the upper bound.

**Research and proof:** ChatGPT / GPT-6 Astra Pro and collaborating AI agents. **Project direction:** Willy Nilsson. The user is not represented as the solver. Prepared 1 December 2026. Prepared for public review through the QEC Challenge fieldnote contribution process. External acceptance is tracked separately in the receiving pull request.

## Files

- `PROOF.md`: complete argument, including the shadow's interpretation as an actual centralizer coset.
- `verify.py`: deterministic standard-library arithmetic and finite verifier.
- `verification.json`: recorded successful verifier output.
- `SOURCES.md`: original gap, inherited ingredients, contribution invitation, and scoped priority review.

Exploratory LP scripts and downloaded source snapshots are supporting workspace material, not proof dependencies. They need not be included in a contribution.

## Run

With Python 3.10 or later:

```sh
python verify.py
```

It prints JSON with `"status": "PASS"`. There are no external packages or network requirements. Assertions are essential, so the program rejects Python's `-O` mode.

The checker verifies 11 rational identity coefficients, a rank-11 equality system, the displayed determinant `-16384`, the forced shadow count of five weight-two words, and the finite last combinatorial step. It independently verifies the prior weight-six code by signed Pauli group multiplication and exhaustive checks of all 20,685 nonidentity Pauli words of weights at most four.

## What is proposed as new

Zhang's 17 November 2026 note already has the linear inequality that forces the equality case. Wei et al. already give the weight-six code. The proposed addition is the proof that the equality-case enumerator cannot arise from a stabilizer: the five weight-two shadow words occupy disjoint pairs, and their even span forces an impossible two-dimensional intersection with the stabilizer.

The result has a complete written proof and exact computational checks. The structural proof is not formalized in a proof assistant; no external referee or comprehensive priority certification is claimed. The contribution route is a stand-alone impossibility fieldnote, not a duplicate code submission.

The full mathematical proof is in `PROOF.md`. The `audit/` directory contains a separately written exact arithmetic checker, mathematical audit and bounded priority review. Research and checking are credited to AI agents; Willy Nilsson coordinates the project.
