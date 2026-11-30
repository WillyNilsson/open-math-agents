"""Canonically label the exceptional tournaments using color refinement and permutations."""
from itertools import permutations, product
from collections import Counter, defaultdict
from pathlib import Path

def code(out, root):
    n = len(out)
    colors = [int(i == root) for i in range(n)]
    while True:
        signatures = [(colors[i], tuple(sorted(colors[j] for j in range(n) if out[i] & (1 << j))))
                      for i in range(n)]
        distinct = sorted(set(signatures))
        refined = [distinct.index(s) for s in signatures]
        if len(set(colors)) == len(distinct):
            colors = refined
            break
        colors = refined
    buckets = [[i for i in range(n) if colors[i] == c] for c in sorted(set(colors))]
    best = None
    for combination in product(*(permutations(group) for group in buckets)):
        labels = sum(combination, ())
        value = 0
        for j, v in enumerate(labels):
            for w in labels[j+1:]:
                value = (value << 1) | ((out[v] >> w) & 1)
        if best is None or value < best:
            best = value
    # Root class is stored even when its position is inferable from the last color.
    rootpos = tuple(colors.count(c) for c in sorted(set(colors)) if root >= 0 and c < colors[root])
    return sum(rootpos), best

if __name__ == "__main__":
    rooted, unrooted = Counter(), Counter()
    for path in sorted(Path(__file__).parent.glob("bottom-?.txt")):
        for row in path.read_text().splitlines():
            if row.startswith("OUTSIDER "):
                out = list(map(int, row.split()[1:]))
                rooted[code(out,10)] += 1
                unrooted[code(out,-1)] += 1
    print(f"{sum(rooted.values())} rooted records, {len(rooted)} rooted isomorphism classes, {len(unrooted)} tournament isomorphism classes.")
