# All 190 sparse QOBLIB switching instances have exact minima

The last three gaps in the sparse collection of QOBLIB's minimum Birkhoff decomposition problem are closed by exact certificates. Instances **B100_100_7, B100_100_9 and B100_100_10 each require 100 switch configurations**. The bound allows any positive real duration for each configuration. The three 100-configuration schedules were already known. András Czégel's 2026 study had placed the minimum of each between 99 and 100 and proved the optima for the other 187 sparse instances. [Earlier study and solutions](https://github.com/tg90000/rcs-birkhoff/tree/a9f1864f0104c26f2fd8434a44de79e4e6644602) · [QOBLIB benchmark](https://zib-aopt.github.io/QOBLIB/problem/03/)

[Two-page paper](One-Hundred-Switch-Configurations.pdf) · [Certificate and submission files](qoblib/03-birkhoff/submissions/20261130_ShortBlockCertificates_Nilsson) · [Independent lower-bound checker](independent) · [Download the submission folder](QOBLIB-three-optima.zip)

| Instance | Rows (numbered from 1) | Positive cells in the two rows | Certified maximum component count | Configurations required |
|---|---|---:|---:|---:|
| B100_100_7 | 39, 69 | 139 | 39 or fewer | 100 |
| B100_100_9 | 2, 55 | 139 | 39 or fewer | 100 |
| B100_100_10 | 26, 56 | 136 | 36 or fewer | 100 |

A configuration is a permutation connecting every input to a different output. On two selected rows, draw an edge for every configuration, joining the two cells it serves. The row demands in each connected component must sum to the same amount on both sides. A graph with 139 vertices and at most 39 components needs at least 100 edges. The proof establishes exactly this count for the first two matrices. The third matrix needs at least 136 minus 36 edges. Each bound is attained by a schedule verified at zero tolerance with the upstream checker. The component-count certificates and their independently implemented verifiers establish optimality. [Separate exact lower-bound replays](independent/replay.log) · [Native QOBLIB upper-bound replays](independent/upstream-replay.log)

The [Lean proof](lean/BalancedComponents.lean) establishes the graph inequality, component balance for arbitrary real durations, regrouping by cells, and the component-count bound from a valid charge. The instance-specific arithmetic and case splits are checked by both exact certificate verifiers. [Lean verification log](lean/BalancedComponents.log)

## Reproduce the independent proof

Use the original `qbench_100_sparse.json` from the benchmark snapshot below. The verifier checks the positive cells of the actual traffic matrix and the supplied generating schedule entry by entry using integer arithmetic. The three certificate files are in their corresponding instance directories in this package. [Pinned benchmark data](https://github.com/ZIB-AOPT/QOBLIB/blob/55384509a610f040bea517a6c16079ce5c4edf0d/03-birkhoff/instances/qbench_100_sparse.json)

```sh
d=qoblib/03-birkhoff/submissions/20261130_ShortBlockCertificates_Nilsson
c++ -O3 -std=c++17 independent/short_blocks.cpp -o /tmp/qoblib-blocks
python3 independent/verify_independent.py qbench_100_sparse.json "$d/B100_100_7/lower_bound.json"
python3 independent/verify_tree.py /tmp/qoblib-blocks qbench_100_sparse.json "$d/B100_100_9/lower_bound.json"
python3 independent/verify_tree.py /tmp/qoblib-blocks qbench_100_sparse.json "$d/B100_100_10/lower_bound.json"
```

The paper and certificates were prepared in Willy Nilsson's research workspace with ChatGPT assistance. QOBLIB requires a named human to review and submit a contribution. These files are published for that review. An official submission or a maintainer's acceptance would be a separate event. [QOBLIB submission and AI policy](https://github.com/ZIB-AOPT/QOBLIB/blob/main/AI_POLICY.md)
