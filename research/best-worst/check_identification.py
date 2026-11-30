"""Exact best-worst counts for the finite witnesses in IDENTIFICATION.md."""
from collections import Counter
from itertools import combinations, permutations


def verify(left, right, menu_limit):
    labels = sorted(left[0])
    assert set(left).isdisjoint(right)
    assert len(left) == len(set(left)) == len(right) == len(set(right))
    assert all(sorted(order) == labels for order in (*left, *right))
    cell_count = menu_count = 0
    for size in range(2, menu_limit + 1):
        for menu in combinations(labels, size):
            def counts(population):
                restricted = [[x for x in ranking if x in menu] for ranking in population]
                return Counter((r[0], r[-1]) for r in restricted)
            assert counts(left) == counts(right), menu
            menu_count += 1
            cell_count += size * (size - 1)
    return menu_count, cell_count


even, odd = [], []
for ranking in permutations("ABCD"):
    inversions = sum(a > b for a, b in combinations(ranking, 2))
    (odd if inversions % 2 else even).append("".join(ranking))
assert len(even) == len(odd) == 12
assert verify(even, odd, 4) == (11, 48)
print("Four options: the two parity populations agree on all 48 cells.")

assert verify(["ABCDE", "ACBED", "BCEDA", "CBDEA"],
              ["ABCED", "ACBDE", "BCDEA", "CBEDA"], 5) == (26, 160)
print("Five options: disjoint four-type populations agree on all 160 cells.")

assert verify(["ABCD", "BADC"], ["ABDC", "BACD"], 3) == (10, 36)
print("Menus of sizes two and three: the two-type populations agree on all 36 cells.")
