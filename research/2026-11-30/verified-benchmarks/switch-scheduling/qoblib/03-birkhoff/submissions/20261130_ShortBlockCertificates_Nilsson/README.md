# Exact optima of the three remaining sparse minimum-Birkhoff instances

The optimum is 100 for each of B100_100_7, B100_100_9 and B100_100_10, including solutions with arbitrary real nonnegative weights. Each doubly stochastic matrix specifies the required fractions of service in a 100-input, 100-output switch. A permutation assigns one output to each input at a time. The decomposition length counts the number of configurations needed to serve the matrix exactly.

András Czégel previously supplied a 100-term schedule for each instance and a lower bound of 99, and proved the other 187 sparse instances optimal. We reuse those upper witnesses with attribution. Our contribution is the three exact lower bounds. The full 190-instance sparse QOBLIB set therefore has established optima when these certificates are combined with the earlier study. [Czégel's paper](https://arxiv.org/abs/2610.25837) · [Published schedules and previous bounds](https://github.com/tg90000/rcs-birkhoff/tree/a9f1864f0104c26f2fd8434a44de79e4e6644602/results/final)

| Instance | Selected rows (zero-based) | Positive cells in the two rows | Matched pairs | Short balanced blocks | Splits | Leaves |
|---|---|---|---:|---:|---:|---:|
| B100_100_7 | 38, 68 | 71 + 68 | 16 | 21,968 | 0 | 1 |
| B100_100_9 | 1, 54 | 68 + 71 | 16 | 22,784 | 85 | 86 |
| B100_100_10 | 25, 55 | 69 + 67 | 14 | 21,084 | 270 | 271 |

## Why the certificates prove optimality

Take the positive entries of the two indicated rows. Every permutation of positive weight in a decomposition selects exactly one cell in each row. Draw an edge between those two cells, with weight equal to the permutation coefficient. Each positive cell is incident to an edge. In each connected component, the sum of the cell values on the first side equals the sum on the second. Call any such nonempty group of occurrences a balanced block. If there are $d$ vertices and the maximum possible number of disjoint balanced blocks partitioning them is $c$, then at least $d-c$ edges are required. This argument applies directly to real edge weights. It is Czégel's two-line bound.

A pair of equal values from opposite sides can always form a block of its own in a partition maximizing the number of blocks. If the occurrences are together, split them off unless they already comprise the block. If they occupy two separate blocks, make the equal pair a block and put the two nonempty remainders together as a second balanced block. Repeating proves that cancellation of all common occurrences preserves the maximum count after adding back one block per matched pair.

For the remaining $m$ individual occurrences, enumerate every balanced block with at most seven elements. The C++ enumerator tests left and right subsets of every possible pair of cardinalities for equal sums, retaining their occurrence masks. Each block of eight or more elements can receive unit charge by assigning at least one eighth to each of its elements. For instance 7 the certificate gives explicit nonnegative charges with this baseline, assigns at least one unit to each enumerated short block, and has total charge strictly below 24. Thus the unmatched occurrences split into at most 23 blocks. Restoring the 16 matched pairs gives at most 39 components on the original 139 vertices. At least 100 edges are needed.

For instances 9 and 10 the certificate branches on whether an individual short balanced block occurs in the partition. The inclusion branch removes its occurrences and records one block. The exclusion branch removes only that specific block from the possibilities. Every actual partition follows one branch. At each dual leaf, denote the surviving occurrence set by $U$, the number of already selected blocks by $b$, and the certificate denominator by $D$. An eligible occurrence has charge $(D+y_i)/(8D)$, with $y_i$ a nonnegative integer. For each remaining eligible short block $S$ the checker verifies

$$\sum_{i\in S}y_i \ge (8-|S|)D.$$

The long blocks qualify automatically. Write $g=d-99-(\text{number of matched pairs})$. The checker verifies the strict integer inequality

$$ |U|D+\sum_{i\in U}y_i < (g-b)8D. $$

Hence no partition on that branch can attain $g$ unmatched blocks. Two leaves for instance 10 instead have at most 32 remaining occurrences. The verifier independently lists all of their balanced subsets by matching partial sums between halves, then uses exact memoized recursion to maximize the number of disjoint blocks. Even when all prior exclusions are relaxed, both maxima are too small. The objective 99 is excluded on all branches; the verified schedule gives the matching upper bound.

The search used the public 100-term constructions to select promising pairs of lines, then searched for rational charges by linear programming. On instances 9 and 10, branching on inclusion of a balanced block strengthened the fractional bound. The proof verifier uses only the selected matrix rows, integer arithmetic and the submitted certificates. The feasibility checker separately tests the full matrix. No assumptions on how the original matrix was generated enter the lower bounds.

## Reproduction

Use the original QOBLIB checkout at commit `55384509a610f040bea517a6c16079ce5c4edf0d`. The file `03-birkhoff/instances/qbench_100_sparse.json` has SHA-256 `728af918b565cd132df8c578d9017e0e0213095a039ba5d24691ac7dc39829fb`. These are the original data under CC BY 4.0. The solution files retain Czégel's schedules from commit `a9f1864f0104c26f2fd8434a44de79e4e6644602`, with JSON whitespace compacted. The source solution metadata records the earlier lower bound status; this submission supplies the separate proofs. [Original QOBLIB data](https://github.com/ZIB-AOPT/QOBLIB/blob/55384509a610f040bea517a6c16079ce5c4edf0d/03-birkhoff/instances/qbench_100_sparse.json)

From this submission directory, run the commands below. The lower-bound check requires Python 3.10 or later and a C++17 compiler. The upper-bound check uses the repository's unmodified Rust checker.

```sh
instance=../../instances/qbench_100_sparse.json
g++ -std=c++17 -O3 verification/short_blocks.cpp -o /tmp/qoblib_short_blocks
cargo build --locked --release --manifest-path ../../check/Cargo.toml
for id in B100_100_7 B100_100_9 B100_100_10; do
    python3 verification/verify.py "$instance" "$id/lower_bound.json" --blocks /tmp/qoblib_short_blocks
    ../../check/target/release/check_birkhoff "$instance" "$id/${id}_solution.json"
done
```

The CSV runtime fields report one complete replay of the supplied lower certificate and the established upper witness, excluding compilation. They measure certificate verification on the recorded hardware. The exploratory search for rows, prices and branches was separate. These timings should be compared with other verification measurements.

## AI disclosure

Generated. ChatGPT, GPT-6 Astra Pro, produced the lower-bound arguments, search, proof certificates, verification code and write-up. The existing feasible schedules and two-line bound are credited above. This package was prepared in Willy Nilsson's research workspace for human review before an upstream submission.
