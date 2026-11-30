"""Compare hypercube-product intervals to projected ranking swaps for all
families of nonsingleton menus on four alternatives. Run with Python 3.
Empty menus are excluded; singleton menus cannot change an answer or an edge.
"""

from itertools import combinations, permutations


def verify():
    items = range(4)
    menus = [menu for size in range(2, 5) for menu in combinations(items, size)]
    rankings = list(permutations(items))
    responses = {
        p: tuple(next(item for item in p if item in menu) for menu in menus)
        for p in rankings
    }
    swaps = [
        (p, p[:i] + (p[i + 1], p[i]) + p[i + 2:])
        for p in rankings for i in range(3) if p[i] < p[i + 1]
    ]
    pair_count = edge_count = 0
    for family in range(1 << len(menus)):
        observed = [i for i in range(len(menus)) if family & (1 << i)]
        patterns = {
            p: tuple(row[i] for i in observed) for p, row in responses.items()
        }
        rows = sorted(set(patterns.values()))
        index = {row: i for i, row in enumerate(rows)}

        # For each menu, record the vertices that report each possible answer.
        choice_sets = [[0] * len(items) for _ in observed]
        for i, row in enumerate(rows):
            for menu_idx, answer in enumerate(row):
                choice_sets[menu_idx][answer] |= 1 << i

        projected = {
            tuple(sorted((index[patterns[p]], index[patterns[q]])))
            for p, q in swaps if patterns[p] != patterns[q]
        }
        edges = set()
        for i, j in combinations(range(len(rows)), 2):
            pair_count += 1
            interval = (1 << len(rows)) - 1
            for choices, a, b in zip(choice_sets, rows[i], rows[j]):
                interval &= choices[a] | choices[b]
            if interval.bit_count() == 2:
                edges.add((i, j))
        if edges != projected:
            raise AssertionError((family, edges.symmetric_difference(projected)))
        edge_count += len(edges)

    print(f"Checked all {1 << len(menus)} feasible menu families on four items.")
    print(f"Compared {pair_count} distinct response-pattern pairs across families.")
    print(f"The interval graph and projected-swap graph agree on all {edge_count} edges.")


if __name__ == "__main__":
    verify()
