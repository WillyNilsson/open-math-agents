"""Exact verification of a five-item best–worst facet. Requires SymPy."""
from collections import Counter
from itertools import combinations, permutations
from sympy.polys.matrices import DomainMatrix
from sympy import ZZ


def affine_dimension(rows):
    return DomainMatrix.from_list([[1, *x] for x in rows], ZZ).rank() - 1


def coordinates(items):
    return [(menu, a, b) for size in range(2, len(items) + 1)
            for menu in combinations(items, size) for a, b in permutations(menu, 2)]


def reports(order, coords):
    idx = {x: i for i, x in enumerate(order)}
    return [int(min(menu, key=idx.get) == a and max(menu, key=idx.get) == b)
            for menu, a, b in coords]


def mobius_coefficient(coordinate, segment, first, last):
    menu, a, b = coordinate
    return ((-1)**(len(menu) - len(segment))
            if a == first and b == last and set(segment) <= set(menu) else 0)


def facet_score(coordinate):
    return (mobius_coefficient(coordinate, "abc", "a", "b")
            + mobius_coefficient(coordinate, "acd", "d", "a")
            - mobius_coefficient(coordinate, "abcd", "d", "b"))


def test_five():
    items = "abcde"
    coords = coordinates(items)
    coefficients = list(map(facet_score, coords))
    rows, tight, hist = [], [], Counter()
    for order in permutations(items):
        row = reports(order, coords)
        value = sum(x*y for x, y in zip(row, coefficients))
        word = "".join(order)
        assert value == int("acb" in word) + int("dca" in word) - int("dacb" in word or "dcab" in word)
        rows.append(row)
        hist[value] += 1
        if value == 0:
            tight.append(row)
    dimensions = affine_dimension(rows), affine_dimension(tight)
    assert dimensions == (85, 84) and hist == {0:112, 1:8}
    print("Five items, 120 rankings, 160 response coordinates.")
    print("Full affine dimension =", dimensions[0], "; tight affine dimension =", dimensions[1])
    print("Scores among all rankings:", dict(sorted(hist.items())))
    print("Nonzero coefficients of the affine facet:")
    for (s,a,b),coef in zip(coords,coefficients):
        if coef:
            print(f"{coef:+d} p[{''.join(s)}]({a},{b})")


if __name__ == "__main__":
    test_five()
