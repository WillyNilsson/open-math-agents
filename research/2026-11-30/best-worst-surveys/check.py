"""Replay integer comparisons and the all-menus ten-item certificate."""
from collections import Counter
from itertools import combinations, permutations, product
from math import comb
from fractions import Fraction
from random import Random
import sys
from triangle import direct_histogram, exact_bound, score_partition_function


def all_menus(n):
    return [frozenset(s) for i in range(2, n+1) for s in combinations(range(n), i)]


def check_histograms():
    rng = Random(391170)
    for n, trials in ((2, 6), (3, 10), (4, 16), (5, 12), (6, 8), (7, 4), (8, 2), (9, 1)):
        menus = all_menus(n)
        for _ in range(trials):
            weights = {
                menu: {e: rng.randrange(-3, 4) for e in permutations(sorted(menu), 2)}
                for menu in rng.sample(menus, min(8, len(menus)))
            }
            total, base, offset = score_partition_function(n, weights)
            direct = direct_histogram(n, weights)
            assert total == sum(count * base ** (score + offset)
                                for score, count in direct.items())
        print(f"{n} alternatives: {trials} complete signed-score histograms match")
    assert exact_bound(5, {}) == 0
    assert exact_bound(3, {frozenset([0, 1]): {(0, 1): -4, (1, 0): -4}}) == -4


def balanced_signs(k):
    return [tuple(int(i in subset) for i in range(k))
            for subset in combinations(range(k), k//2)]


def ranking(bits):
    return tuple(x for i, bit in enumerate(bits) for x in (2*i+bit, 2*i+1-bit))


def report(order, menu):
    seen = [x for x in order if x in menu]
    return seen[0], seen[-1]


def check_panels(k):
    # In group i, item 2i+x_i is preferred to 2i+1-x_i.
    menus = all_menus(2*k)
    signs = balanced_signs(k-1)
    group_pairs = list(combinations(range(k), 2))
    good = 0
    for menu in menus:
        groups = sorted({x//2 for x in menu})
        i, j = groups[0], groups[-1]
        # Map the two extreme groups to two distinct balanced signs when applicable.
        profile = []
        for bits in signs:
            ext = [0] * k
            ext[i] = bits[0]
            if j != i:
                ext[j] = bits[1]
            profile.append(report(ranking(ext), menu))
        target = Counter(profile)
        for u, v in group_pairs:
            probed = (i, j) == (u, v) and all(x in menu for x in (2*u, 2*u+1, 2*v, 2*v+1))
            if probed:
                continue
            # u and v use one common bit; every other group takes its own bit.
            surviving = [a for a in range(k) if a != v]
            ids = [surviving.index(u if t == v else t) for t in range(k)]
            model = Counter(report(ranking([bits[t] for t in ids]), menu) for bits in signs)
            assert model == target
            good += 1
    assert len(signs) == comb(k-1, (k-1)//2)
    # Among oriented 4-item probes, an accepted report has equal graphical
    # item labels exactly when the two within-group preferred bits differ.
    edges = len(group_pairs)
    disagree = sum(x[0] != x[1] for x in signs)
    assert edges * disagree > ((k*k)//4) * len(signs)
    assert (edges-1) * disagree == ((k*k)//4) * len(signs)
    d = Fraction(disagree, len(signs))
    dstar = Fraction(k+1, 2*k)
    assert d - dstar == d / edges == Fraction(1, k*(k-2))
    threshold = Fraction(6, k*(2*k-1))
    assert edges * ((1-threshold)*d + threshold/6) == k*k//4
    if k == 5:
        assert edges * (Fraction(9, 10)*d + Fraction(1, 60)) == Fraction(37, 6)
    print(f"{2*k} alternatives: {len(menus)} menus, {good} exact compatible menu/model checks; "
          f"smallest refuting panel {edges}; sum {edges*disagree}/{len(signs)} > {k*k//4}")


def ten_score():
    weights = {}
    for i, j in combinations(range(5), 2):
        menu = frozenset((2*i, 2*i+1, 2*j, 2*j+1))
        weights[menu] = {(2*i, 2*j): 1, (2*i+1, 2*j+1): 1}
    value, base, offset = score_partition_function(10, weights)
    counts = []
    while value:
        value, count = divmod(value, base)
        counts.append(count)
    assert sum(counts) == 3628800 and len(counts) == 7 and offset == 0
    print("Ten-menu score on all 10! rankings. Counts by score 0–6:", counts)
    print("Sharp bound =", len(counts)-1, "; total =", sum(counts), "; score shift =", offset)


if __name__ == "__main__":
    if sys.argv[1:] == ["--ten"]:
        ten_score()
    elif len(sys.argv) == 1:
        check_histograms()
        check_panels(3)
        check_panels(5)
    else:
        raise SystemExit("usage: python check.py [--ten]")
