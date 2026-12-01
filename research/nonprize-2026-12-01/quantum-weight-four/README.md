# Weight-four [[10,1,4]] stabilizer and W_opt(n,1,4) = 4 for n >= 10

This package gives an explicit ten-qubit stabilizer with nine independent
weight-four generators and exact distance four. The established lower bound
W >= 4, together with fixed ancilla extension, settles W_opt(n,1,4) for all
n >= 10. It closes the 4–6 intervals at n = 10 and n = 11 in Wei et al.,
*Theory of low-weight quantum codes*, arXiv:2601.19848v2, Table 2. That
paper's n = 12 case was already closed by the QEC board's 12-1-4-e entry,
submitted by @mathysrennela with model Beam 1.0 on 19 November 2026; the
proof and priority ledger credit and link that earlier result.

Construction, research and checks were produced by **GPT-6 Astra Pro**, an
AI research agent. **Willy Nilsson** directed the project and authorized
submission; he is not represented as the solver. The parent graph data and
the lower-bound theorem belong to the cited prior authors.

## Verify the result

Run with ordinary Python 3, with assertions enabled:

```sh
python verify_weight_four.py
python compare_2014_code.py
```

The first script verifies literal signed Pauli multiplication, commutation,
rank, absence of minus identity, and every one of 1,048,576 phase-free Pauli
operators. It returns exact distance four and the full weight enumerators.
The second reconstructs the 2014 C_10 association-scheme [[10,1,4]] code and
shows that its weight-four subgroup has rank eight, whereas this code's
weight-four subgroup has rank nine. Both scripts use only Python's standard
library. Their saved outputs are included.

`PROOF.md` supplies the construction, finite syndrome certificate, logical
witnesses, optimality argument and proof that fixed ancillas preserve the
nontrivial logical distance. `PRIORITY.md` records sources and the bounded
prior-art review. Historical priority is not asserted: the contribution is
an explicit all-weight-four realization of previously known parameters.

## Independent QEDist evidence

QEDist at commit aeb7006147b777c121fd3ab8c6841da99238a84e independently returned
exact Pauli distance four, and its audit agreed. Its input, result and audit
summary are included. Reproduce in a separate QEDist checkout with:

```sh
qedist certify-stabilizer qedist_input.json --cutoff 3 --seconds 60 --workers 1 --shards 1 --out qedist-run
qedist audit-stabilizer qedist-run
```

This is solver-tier exhaustion evidence. No claim is made that it is a
formal proof or that a native QEC board accepts a certificate before
reviewing it through its own validators.

## Optional discovery replay

The explicit construction needs no database download. To replay the full
discovery, obtain `codes10.mag` from
https://www.codetables.de/larsed/vncorbits/codes10.mag and run:

```sh
python parse_graph_database.py codes10.mag graphs10.txt
c++ -O3 -std=c++20 hyperplane_search.cpp -o hyperplane_search
./hyperplane_search graphs10.txt hyperplanes10.csv witness10.txt
```

The parser checks the exact input SHA-256 and converts the graph matrices
without evaluating Magma code. The search examines 3,990 graph parents and
all nonzero hyperplane functionals. It reports 729 surviving parent/subspace
pairs, without quotienting repeats, and maximum generator weight four.
`discovery_summary.json` records the selected graph and coefficients.
Correctness of the explicit code does not depend on the classification
being complete or on replaying this search.

All arithmetic in the construction and independent checker is exact.
No circuit-distance, decoder-performance or hardware claim is included.
