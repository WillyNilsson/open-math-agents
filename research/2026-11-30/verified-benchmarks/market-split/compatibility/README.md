# Which QOBLIB Market Split instances can one allocation solve?

QOBLIB has twelve benchmark matrices at each of thirteen widths from 20 to 140 binary variables. The column order is the one distributed in each file. An allocation is a single bit vector of the given width. It solves a matrix if every row sum of the chosen columns is exactly the listed right-hand side. Consider using the same vector in several of the twelve matrices of a given width.

| Matrices compared | Instances | Exhaustive result |
|---|---:|---|
| Widths 20, 30, 40, 50 and 60 | 60 | All 330 same-width pairs are incompatible. The maximum is one matrix per allocation. |
| Widths 70 through 140 | 96 | Of the 1,760 same-width triples, exactly 32 admit a common allocation. Each admits exactly one. The other 1,728 triples are incompatible. |

At each of the eight larger widths, exactly four allocations achieve the maximum of three matrices. Each serves the three coefficient ranges 50, 100 and 200 of one generation seed. Any group of four contains an incompatible triple. At the five smaller widths every triple contains an incompatible pair. These counts therefore decide all 2,860 triples at the thirteen benchmark widths and every subset containing at least three same-width matrices. They do not determine feasibility for all *pairs* of larger matrices.

The generator documentation explicitly identifies the planted solutions. The result above establishes a different property of the exact public matrices: the largest collections which admit a common vector and, at the larger widths, all the vectors attaining that size. The proof reads the coefficients and right-hand sides and ignores every comment in the instance files. [Original benchmark and instance-generation documentation](https://github.com/ZIB-AOPT/QOBLIB/tree/55384509a610f040bea517a6c16079ce5c4edf0d/01-marketsplit/instances)

## Reproduce all counts

The program checks the 156 official Git blob hashes in [instance-hashes.tsv](instance-hashes.tsv) before computing. The required packages are Python 3, fpylll, cysignals and python-flint. The reference run used fpylll 0.6.4 and python-flint 0.9.0. Use the upstream QOBLIB revision linked above. The optional C++ enumerator supports compilers with 128-bit integers, including GCC and Clang.

```sh
g++ -O3 -std=c++17 enumerate.cpp -o /tmp/market-count
python verify_compatibility.py /path/to/QOBLIB/01-marketsplit/instances \
  --cpp /tmp/market-count --jobs 4 --output counts.jsonl
```

For the arbitrary-precision Python implementation omit `--cpp /tmp/market-count`. The [2,090 counts](counts.tsv.gz) identify each matrix tuple, its number of common binary solutions and the number of search nodes in the first replay. The total was 12,590,216 nodes. Differences in basis choice can change the number of nodes while preserving the exact count.

## Why an exhaustive search supplies a proof

Stack the selected matrices and right-hand sides as $A,b$. A sign vector $v=\mathbf1-2x$ represents a solution precisely when each coordinate is $1$ or $-1$ and $Av=A\mathbf1-2b$. Lattice reduction proposes an odd integral particular solution $t$ to this equation and an integer matrix $K$ whose rows span the integer kernel of $A$. The verifier checks the equation on $t$, oddness, $AK^{\mathsf T}=0$, the kernel dimension and the row Hermite normal form of $K^{\mathsf T}$. This last form must contain an identity block followed by zeros, which guarantees the kernel is saturated. If no particular solution is supplied, comparing the Hermite forms with and without $b$ can certify that the affine equation for $x$ has no integral solution. A failure to construct the required objects otherwise stops verification.

Every odd integral candidate is uniquely $t+2zK$ for an integer row vector $z$. Its coordinates have magnitude at least one. Therefore it represents a binary allocation exactly when its squared norm is at most the number of variables $n$. The verifier computes a fraction-free factorization of the integer Gram matrix of the rows of $2K$ followed by $t$. This gives the exact Gram–Schmidt squared lengths and the projections of the offset. It enumerates $z$ backwards, pruning only when a lower bound for squared norm exceeds $n$. The final test checks every coordinate directly.

For each direction the squared-length lower bound rounds the squared Gram–Schmidt length down. It rounds projection coefficients to the nearest integer after multiplying by $2^{20}$. The error on the current signed residual in those units is at most $1+\sum |z_j|$ over the already chosen suffix. The verifier subtracts that allowance before taking a square and rounds the result down again. Its lower bound can only enlarge the search. The integers at each depth are visited by nondecreasing distance from the computed center. Exceeding the radius excludes that choice and all the remaining choices at that node. The C++ implementation enforces arithmetic bounds and a node cap. It rejects an incomplete traversal. The Python implementation uses unbounded integers.
