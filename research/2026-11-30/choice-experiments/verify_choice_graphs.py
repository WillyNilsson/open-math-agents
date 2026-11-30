"""Finite checks for Two conjectures on deterministic choice experiments. Python 3."""
from itertools import combinations, permutations, product
from math import factorial


def menus(n):
    return [tuple(i for i in range(n) if bits >> i & 1)
            for bits in range(1, 1 << n) if bits.bit_count() > 1]


def check_experiments():
    """Check components of each three-alternative observation graph against fibers."""
    choices = menus(3)
    nodes = list(product(*choices))
    edges = [(i, j, diffs[0]) for i, a in enumerate(nodes)
             for j, b in enumerate(nodes) if i < j
             if len(diffs := [k for k in range(len(a)) if a[k] != b[k]]) == 1]
    for subset in range(1 << len(choices)):
        keep = [k for k in range(len(choices)) if subset >> k & 1]
        representatives = list(range(len(nodes)))

        def root(i):
            while representatives[i] != i:
                representatives[i] = representatives[representatives[i]]
                i = representatives[i]
            return i

        for i, j, coordinate in edges:
            if coordinate not in keep:
                representatives[root(i)] = root(j)
        for i, a in enumerate(nodes):
            for j, b in enumerate(nodes):
                agree = all(a[k] == b[k] for k in keep)
                assert agree == (root(i) == root(j))
    print(f"Unrestricted choices, n=3: {len(nodes)} vertices, {len(edges)} edges, "
          f"all {1 << len(choices)} experiment designs.")


def check_rankings(n):
    """Compute ambient shortest-path intervals directly for one fixed ranking.

    Relabeling alternatives sends any first ranking to the fixed ranking.
    This covers all ordered ranking pairs; it never invokes a sorting path.
    """
    rankings = list(permutations(range(n)))
    choices = menus(n)
    tables = []
    bits = [[0 for _ in range(n)] for _ in choices]
    for i, ranking in enumerate(rankings):
        priority = {item: j for j, item in enumerate(ranking)}
        row = [min(menu, key=priority.__getitem__) for menu in choices]
        tables.append(row)
        bit = 1 << i
        for j, winner in enumerate(row):
            bits[j][winner] |= bit

    all_nodes = (1 << len(rankings)) - 1
    first = tables[0]
    adjacent = {tuple(list(range(k)) + [k + 1, k] + list(range(k + 2, n))): k
                for k in range(n - 1)}
    for i, row in enumerate(tables[1:], 1):
        interval = all_nodes
        for winners, a, b in zip(bits, first, row):
            interval &= winners[a] | winners[b]
        assert (interval.bit_count() == 2) == (rankings[i] in adjacent)
        if rankings[i] in adjacent:
            k = adjacent[rankings[i]]
            labels = {menu for menu, a, b in zip(choices, first, row) if a != b}
            expected = {menu for menu in choices if k in menu and k + 1 in menu
                        and all(item >= k for item in menu)}
            assert labels == expected
    print(f"Rational choices, n={n}: {factorial(n)} rankings, "
          f"{factorial(n) * (n - 1) // 2} restricted edges.")


if __name__ == "__main__":
    check_experiments()
    for size in range(2, 8):
        check_rankings(size)
