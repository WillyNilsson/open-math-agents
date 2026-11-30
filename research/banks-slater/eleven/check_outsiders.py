"""Independently check every reported order-11 Slater outsider.

Banks winners are obtained from inclusion-maximal transitive subsets, and
Slater winners by minimizing reversals in rankings using their last vertex.
The raw masks are zero-based. Vertex 10 is the distinguished candidate.
"""
from pathlib import Path
from collections import Counter

def check(out):
    n = len(out)
    assert n == 11 and all(o >> n == 0 for o in out)
    for a in range(n):
        assert not (out[a] >> a & 1)
        for b in range(a):
            assert (out[a] >> b & 1) != (out[b] >> a & 1)
    full = (1 << n) - 1
    best = [0] * (full + 1)
    # A tournament is transitive if and only if a domination ranking exists.
    # Use the feedback-arc cost itself: zero cost is exactly transitivity.
    for s in range(1, full + 1):
        candidates = [i for i in range(n) if s & (1 << i)]
        best[s] = min(best[s ^ (1 << i)] + (s & out[i]).bit_count() for i in candidates)
    slater = {i for i in range(n)
              if best[full ^ (1 << i)] + n-1-out[i].bit_count() == best[full]}
    banks = set()
    for s in range(1, full + 1):
        if best[s] != 0 or any(best[s | (1 << v)] == 0 for v in range(n) if not s & (1 << v)):
            continue
        first = next(i for i in range(n) if s & (1 << i) and (s & out[i]) == (s ^ (1 << i)))
        banks.add(first)
    assert 10 in slater and 10 not in banks and banks & slater
    return len(banks & slater)

if __name__ == "__main__":
    stats = Counter()
    for path in sorted(Path(__file__).parent.glob("bottom-?.txt")):
        for line in path.read_text().splitlines():
            if line.startswith("OUTSIDER "):
                stats[check(list(map(int, line.split()[1:])))] += 1
    assert sum(stats.values()) == 933
    print("Common winner counts for all 933 rooted records", sorted(stats.items()))
