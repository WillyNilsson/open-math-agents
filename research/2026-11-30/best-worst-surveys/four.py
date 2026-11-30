"""Reconstruct all four-item facets using Doignon's circuit and audit the scores."""
from itertools import combinations, permutations
from math import lcm
from sympy import Matrix
from triangle import score_partition_function


def run():
    alternatives = tuple(range(4))
    orders = list(permutations(alternatives))
    menus = [s for i in range(2, 5) for s in combinations(alternatives, i)]
    coords = [(menu, a, b) for menu in menus for a, b in permutations(menu, 2)]
    rows = []
    for order in orders:
        ranks = {x: i for i, x in enumerate(order)}
        rows.append([int(min(menu, key=ranks.get) == a and max(menu, key=ranks.get) == b)
                     for menu, a, b in coords])
    mat = Matrix(rows)
    parity = [(-1)**sum(a > b for a, b in combinations(order, 2)) for order in orders]
    assert Matrix([parity]) * mat == Matrix.zeros(1, len(coords))
    pivot = list(mat.rref()[1])
    assert len(pivot) == 23
    independent = mat[:, pivot]
    solve = independent[:-1, :].inv()
    tested = 0
    for i, j in combinations(range(24), 2):
        if parity[i] == parity[j]:
            continue
        target = Matrix([-int(t in (i, j)) for t in range(24)])
        coeff = solve * target[:-1, :]
        assert independent * coeff == target
        scale = lcm(*(v.q for v in coeff))
        weights = {}
        for col, value in zip(pivot, coeff):
            if value:
                menu, a, b = coords[col]
                weights.setdefault(frozenset(menu), {})[a, b] = int(scale*value)
        z, base, offset = score_partition_function(4, weights)
        assert offset >= scale
        assert z == 22 * base**offset + 2 * base**(offset-scale)
        tested += 1
    print(f"{len(coords)} coordinates, {len(orders)} vertices, affine dimension 22. "
          f"All {tested} opposite-parity facet scores verified exactly.")


if __name__ == "__main__":
    run()
