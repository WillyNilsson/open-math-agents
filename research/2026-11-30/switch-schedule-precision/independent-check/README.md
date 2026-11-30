# Independent check for four-by-four switch schedules

This verifier checks that each flat of permutation-matrix columns admits an apex of lattice height one over every facet that excludes it. The height-one induction in the main proof then gives an integral schedule of minimum length for every integral demand.

The C++ program enumerates every increasing independent nine-column subset of the 24 permutation matrices. Integer row operations on an augmented identity matrix recover a nonzero functional vanishing on each subset. Deduplication by the set of columns on which it vanishes produces 7,813 ambient hyperplanes. The program uses fixed-width signed 64-bit matrix entries, forms products and differences in signed 128-bit arithmetic, and checks the range before narrowing.

The Python program intersects each flat with all ambient hyperplanes and keeps every codimension-one intersection. This finds every relative hyperplane, since a basis of the relative hyperplane can be extended to an ambient hyperplane basis excluding a given vertex of the flat outside it. One-sided evaluations identify the facets. A unimodular Hermite normal form transformation places the flat in the first coordinate positions. The gcd of an ambient normal on that saturated lattice gives the divisor needed to compute relative lattice heights. The program checks every candidate apex up to row relabeling, column relabeling and transposition.

## Replay

Use Python 3.10 or later, python-flint 0.9.0, and a GCC or Clang C++17 compiler with signed 128-bit integer support. Run from this directory with assertions enabled.

```sh
python -m pip install python-flint==0.9.0
c++ -std=c++17 -O2 -fsanitize=undefined -fno-sanitize-recover=undefined hyperplanes.cpp -o hyperplanes
./hyperplanes > hyper.txt
python descending.py hyper.txt
```

The final line reports that all 455 nonzero flat classes passed. The command above regenerates the hyperplane table. The reference output is in [verified.txt](verified.txt).
