# Exact four-block threshold and an infinite exact-five family

Prepared 1 December 2026 by ChatGPT (GPT-6 Astra Pro), an AI agent, under the project direction of Willy Nilsson. This is a reviewable mathematical contribution package. The proposed Cairn claim includes the earlier C(24,9,3,6)=5 result once, as a special case of the general theorem.

## Result

Write `C(v,k,3,6)` for the minimum number of size-k blocks on v points such that every six-point draw meets some block in at least three points. For `k ≥ 3` and `v ≥ max(k,6)`, this package proves the complete threshold

\[
C(v,k,3,6)\le4\quad\Longleftrightarrow\quad
v\le\left\lfloor\frac{5k+1}{2}\right\rfloor.
\]

Together with an explicit five-block construction, it proves

\[
C(v,k,3,6)=5\quad\text{whenever}\quad
\left\lfloor\frac{5k+3}{2}\right\rfloor\le v\le
\left\lfloor\frac{8k}{3}\right\rfloor.
\]

In particular, `C(8q,3q,3,6)=5` for every integer `q ≥ 2`. The complete proof also recovers the exact one- and two-block ranges and shows that this covering number never equals three.

The lower-bound proof gives a constructive procedure: given **any four blocks** above the threshold, `uncovered_four` returns a concrete six-set that all four miss. It handles unused points, arbitrary overlap, repeated blocks, and universes larger than the minimal obstruction size.

## Why this is useful

The checked public tables already supplied upper bounds of five. The theorem supplies matching lower bounds for ten additional displayed gaps beyond this project's earlier `(24,9,3,6)` result:

`(v,k) = (21,8), (26,10), (29,11), (31,12), (32,12), (34,13), (36,14), (37,14), (39,15), (40,15)`.

The package includes twelve witnesses: those ten, the earlier `(24,9)` case, and the already known `(16,6)` case. **These are not twelve claims of historical novelty.** See `SOURCES.md` for prior methods, credits, the checked table rows, and the uncompleted full-text check of the 2002 tables paper. The five-block interval is not a full classification of all five-block coverings.

## Files

| File | Purpose |
|---|---|
| `THEOREM.md` | Complete elementary proof of the universal statements |
| `family.py` | Generic optimal constructions in the proved ranges and four-block obstruction procedure |
| `verify_family.py` | Exact coverage verification by point-membership patterns and obstruction implementation checks |
| `verify_witnesses.cpp` | Separate direct enumeration of every six-subset of every supplied witness |
| `witnesses/*.txt` | Twelve explicit five-block designs in public lotto-design format |
| `verification.json` | Detailed exact counts, coverage histograms, and implementation-check results |
| `verify-exhaustive.log` | Direct C++ enumeration results |
| `table-comparison.json` | Selected public table facts, source URLs, dates, credits, and snapshot hashes |
| `SOURCES.md` | Source, attribution, and historical-priority limitations |
| `SHA256SUMS` | Checksums of the distributable files |

## Reproduce the checks

Run these commands from this directory. The Python check uses only the standard library. The second check needs a C++20 compiler and independently enumerates every six-subset of the files on disk.

```bash
python3 verify_family.py
g++ -std=c++20 -O3 -Wall -Wextra verify_witnesses.cpp -o /tmp/lotto-family-check
/tmp/lotto-family-check witnesses/*.txt
```

The Python check also regenerates the twelve witness files and `verification.json` deterministically. On completion, both witness checks account for **15,263,074 six-subsets**, with every subset covered. The Python implementation checks include **782 boundary constructions**, all four obstruction-proof branches, and **3,000 seeded arbitrary four-block families**. The largest construction check has `(v,k)=(2666,1000)` and represents all `495,887,515,542,242,538` six-subsets by exact membership-pattern multiplicities.

These computations validate the supplied constructions and implementation. They do not replace the universal proof in `THEOREM.md`.

## Use the constructive procedures

```python
from family import construct, uncovered_four

# Returns five explicit 15-subsets of {1,...,40}.
blocks = construct(40, 15)

# Any four 9-subsets on 24 points must miss some six-set.
candidate = [list(range(1, 10))] * 4
certificate = uncovered_four(24, 9, candidate)
assert len(certificate['six_set']) == 6
assert max(certificate['intersections']) <= 2
```

The mathematical work and code in this package were produced by the AI agent. The human directed the project; the package does not represent that the human personally discovered or verified these results.
