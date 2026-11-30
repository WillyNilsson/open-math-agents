# Market Split feasibility in Lean

Each named theorem asserts that a Boolean allocation of the specified length satisfies every row of the original matrix. A true bit selects the corresponding coefficient. The formal statement also requires the declared number of rows, the width of each row, and the benchmark's convention that its target is the row sum divided by two with natural-number rounding.

[MarketSplit.lean](MarketSplit.lean) gives these definitions using Lean's core library. The [replay script](replay.py) copies the original numerical entries and the published witness bits into standalone Lean sources, generating twelve theorems per file. It supplies each witness as a list of Booleans, and supplies reflexivity proofs for its dimension and arithmetic obligations. Lean's kernel evaluates those terms. The script checks the axiom report for every named theorem and requires an empty dependency list.

To regenerate and check the files, use Python 3 and the Lean executable recorded in the [verification log](replay.log). From this directory, run

```sh
python3 replay.py /path/to/QOBLIB/01-marketsplit/instances ../allocations.json --emit generated
```

The script checks every `ms_*.dat` file in the supplied directory and requires an allocation for each one. The input directory should contain the files from the benchmark revision recorded in the parent write-up. The log includes a SHA-256 digest of each generated source. Omitting `--emit generated` checks the same theorems in a temporary directory.
