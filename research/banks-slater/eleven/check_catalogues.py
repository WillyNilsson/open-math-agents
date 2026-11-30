"""Validate the catalogues without trusting a generator or graph-isomorphism library.

For each representative, mark all relabelled adjacency strings in a bitmap.
The orbits must be pairwise disjoint and together cover every possible string.
"""
from itertools import combinations, permutations
from pathlib import Path

def check(n):
    directory = Path(__file__).parent
    inputs = (directory / f"tourn{n}.txt").read_text().splitlines()
    pairs = list(combinations(range(n), 2))
    seen = bytearray(1 << len(pairs))
    for representative in inputs:
        if len(representative) != len(pairs) or not set(representative) <= {"0", "1"}:
            raise ValueError("invalid tournament")
        out = [0] * n
        for (a, b), entry in zip(pairs, representative):
            winner, loser = (a, b) if entry == "1" else (b, a)
            out[winner] |= 1 << loser
        own = set()
        # An order determines the upper triangle after permuting the labels.
        def append(prefix, unused, value):
            if not unused:
                own.add(value)
                return
            for v in unused:
                new = value
                for w in prefix:
                    new = (new << 1) | ((out[w] >> v) & 1)
                append(prefix + (v,), unused - {v}, new)
        append((), set(range(n)), 0)
        if any(seen[x] for x in own):
            raise ValueError("two representatives lie in the same orbit")
        for x in own:
            seen[x] = 1
    if not all(seen):
        raise ValueError("catalogue misses at least one labelled tournament")
    print(f"{n} vertices: {len(inputs)} disjoint orbits cover all {len(seen)} labeled tournaments.")

if __name__ == "__main__":
    for n in (5, 6, 7):
        check(n)
