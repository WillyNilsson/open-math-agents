# Which QOBLIB markets share an exact allocation?

A Market Split instance asks for a binary vector allocating each item to one of two sides. The same allocation must give every market row exactly its target, half of the row total rounded down. This study uses all 156 original instances at QOBLIB revision `55384509a610f040bea517a6c16079ce5c4edf0d`. [Original benchmark](https://zib-aopt.github.io/QOBLIB/problem/01/) · [Pinned input files](https://github.com/ZIB-AOPT/QOBLIB/tree/55384509a610f040bea517a6c16079ce5c4edf0d/01-marketsplit/instances)

## How many of the twelve markets of a given size can one allocation balance?

Each of 13 sizes has twelve input matrices. **For 20, 30, 40, 50 and 60 items, the maximum is one. For 70, 80, 90, 100, 110, 120, 130 and 140 items, the maximum is three. Exactly four allocations attain the maximum at each of those eight larger sizes.**

Across the benchmark there are $13\binom{12}{3}=2{,}860$ triples of equal-width matrices. Exactly 32 triples admit a common allocation and each admits precisely one. The 32 are the four disjoint triples at each of eight larger sizes. A fourth matrix cannot be added because any four matrices contain multiple overlapping triples. On the five smaller sizes every one of the $5\binom{12}{2}=330$ pairs is incompatible, which proves the stated maximum there. Across the eight larger sizes the exhaustive checker counted solutions to all 1,760 triples, including the 1,728 incompatible ones. [Complete compatibility test](compatibility/README.md)

## Why the four allocations are shared

The 96 generated cases with 8 to 15 market rows fall into 32 triples of related numerical matrices. In **every one of the 32 triples exactly one binary allocation satisfies all three systems simultaneously**. This covers 70 through 140 binary variables in steps of ten. The generator chooses a vector before drawing the coefficients. Its generation script repeats the same seed with nominal coefficient ranges 50, 100 and 200. This explains the existence of a common allocation. Uniqueness follows from the numerical systems themselves. [Generator](https://github.com/ZIB-AOPT/QOBLIB/blob/55384509a610f040bea517a6c16079ce5c4edf0d/01-marketsplit/misc/marketsplit_gen/src/instance.rs) · [Generation script](https://github.com/ZIB-AOPT/QOBLIB/blob/55384509a610f040bea517a6c16079ce5c4edf0d/01-marketsplit/misc/gen_instances.sh)

For a selected triple, stack its three systems into one system $Ax=b$. Starting from the feasible allocation $x_0$, every integer solution is $x_0+zK$, where the rows of $K$ generate the full integer kernel of $A$. Two checkers independently verify that the kernel basis is complete. An integer solution $x$ is binary precisely when $2x-\mathbf 1$ has squared norm at most $n$, the number of variables. Every coordinate is odd, so each contributes at least one, and equality requires every coordinate to be $1$ or $-1$. This turns uniqueness into an exact count of lattice points in a closed sphere. The two implementations used different reduced bases and enumeration bounds. One visited 284,017 nodes over all 32 triples, the other 2,782,824. Each found precisely one point for every triple. [Proof and certified kernels](unique-certificates/PROOF.md) · [Independent exact count](uniqueness.jsonl) · [Exact integer recurrence](integer-enumeration.md)

For example, the group indexed by seed 0 at 140 variables has a unique allocation selecting 71 items. In the first row of its three matrices, those same items attain exact targets of 1,585, 3,242 and 6,552 respectively. They meet the other 42 targets as well. The other three 140-variable maximizing allocations select 72, 69 and 68 items.

## Recovery without answer comments or instance labels

Before solving, a separate script removes all comments and filenames, shuffles the inputs, and writes only the dimensions, coefficients and targets. A filename key stays outside the solver. For matrices of the same shape, the solver measures the Pearson correlation of the corresponding coefficients. A cutoff of 0.7 finds 32 connected groups of three matrices. We stack the equations in each group and search its integer lattice for a short vector encoding a feasible assignment. The 60 smaller instances are solved individually by a closest-vector search. All 156 returned allocations passed QOBLIB's unmodified Rust checker, an independently written integer verifier, and Lean 4.33.1. The 156 Lean existence theorems have no axiom dependencies and check 1,404 row equalities. The two lattice checkers establish the uniqueness results. [Allocations](allocations.json) · [QOBLIB receipts](qoblib-replay.log) · [Lean proofs and replay](lean/README.md)

A separate control independently shuffled the item columns of each matrix and carried its verified allocation through the same permutation. All 1,404 equations continued to hold. The number of pairs with aligned coefficient correlation above 0.7 fell from 102 to zero. The batch solver benefits from the shared item ordering in the released matrices. The end-to-end recovery run took about 40 seconds with two worker processes on this machine, excluding preprocessing of the anonymous filenames and the subsequent formal checks. This measures a batch computation with access to related matrices. Single-instance benchmark comparisons use different information. [Column-relabeling control](column-control.log) · [Independent audit](independent-audit.log) · [Recovery log](recovery.log)

## Previous results and scope

QOBLIB distributes many instances with known optimal answers expressly to benchmark the difficulty of finding those answers from the constraints. All 96 generated inputs in this study have a planted solution in a comment. Wassermann previously counted solutions of individual instances, including small cases where individual uniqueness already implies joint uniqueness. Verma and colleagues reported single-instance CPU solutions on 18 of 33 further challenges. Fifteen of their thirty-three cases remained unrecovered in that study. All fifteen are among the 96 jointly recovered here. The contribution of this work is the complete checkable account of shared allocations and the batch method. We have made no individual solver-record submissions. [Wassermann](https://arxiv.org/abs/2508.08702) · [SailSearch, especially Figure 3](https://arxiv.org/abs/2611.25087) · [Benchmark paper](https://doi.org/10.1038/s43588-026-00991-1)

## Reproduction

Use Python 3, NumPy, fpylll 0.6.4, cysignals and python-flint 0.9.0. For the optional Lean replay install Lean 4.33.1. Start from this directory and an original QOBLIB checkout at the pinned revision. Use fresh directories for anonymous inputs.

```sh
d=/path/to/QOBLIB/01-marketsplit/instances
python blind_inputs.py "$d" anonymous key.json
OPENBLAS_NUM_THREADS=1 python solve.py anonymous recovered.jsonl --jobs 2
python name_results.py key.json recovered.jsonl recovered.json
python verify_certificates.py "$d" recovered.json --require-all
python column_control.py "$d" recovered.json
python unique-certificates/verify_unique.py "$d" unique-certificates/unique-kernels.zip
python check_uniqueness.py "$d" groups.json allocations.json --jobs 2
python lean/replay.py "$d" allocations.json
cargo build --locked --release --manifest-path "$d/../check/Cargo.toml"
python replay_qoblib.py "$d/../check/target/release/check_marketsplit" "$d" allocations.json
```

Willy Nilsson's research workspace, 30 November 2026. ChatGPT generated the analysis, solver, additional verification code, and write-up. The benchmark instances, original checker, and earlier solver results belong to the cited authors.
