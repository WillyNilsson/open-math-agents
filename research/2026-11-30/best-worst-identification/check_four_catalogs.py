"""Evaluate both observable facet catalogs on every four-item strict ranking."""
from itertools import permutations
import json
from pathlib import Path
import sys
from sympy import Matrix, Rational
from facets import prediction


def load(path):
    with open(path) as stream:
        header = json.loads(next(stream))
        return header, [json.loads(line) for line in stream]


def direct_scores(header, facets, order):
    coords = header["proper_coordinates"]
    label = header["endpoint_order"].index([order[0], order[-1]])
    y = prediction(order, coords)
    z = [v - c for v, c in zip(y, header["anchors"][label])]
    assert all(sum(a*b for a, b in zip(eq, z)) == 0 for eq in header["centered_equalities"])
    pivot = [z[i] for i in header["pivot_columns"]]
    for facet in facets:
        if facet["kind"] == "endpoint":
            yield int([facet["best"], facet["worst"]] == [order[0], order[-1]])
        else:
            yield facet["offsets"][label] - sum(a*b for a,b in zip(facet["normal"], pivot))


def recursive_scores(header, facets, order):
    x = (1, *prediction(order, header["coordinates"][1:]))
    pivot = Matrix([x[i] for i in header["pivot_indices"]])
    assert header["reconstruction"] * pivot == Matrix(x)
    return [sum(a*b for a,b in zip(facet["coefficients"], pivot)) for facet in facets]


def supports(file, evaluator, orders):
    header, facets = load(file)
    # Use exact rational entries in the affine-hull reconstruction.
    if "reconstruction" in header:
        header["reconstruction"] = Matrix([[Rational(x) for x in row] for row in header["reconstruction"]])
    scores = [list(evaluator(header, facets, w)) for w in orders]
    assert all(min(s) >= 0 for s in scores)
    strict_sets = [tuple(i for i, v in enumerate(row) if v > 0) for row in zip(*scores)]
    assert len(strict_sets) == len(set(strict_sets)) == 144
    return set(strict_sets)


if __name__ == "__main__":
    root = Path(__file__).parent
    orders = list(permutations(range(4)))
    even = {i for i,w in enumerate(orders) if sum(a>b for j,a in enumerate(w) for b in w[j+1:]) % 2 == 0}
    known = {tuple(sorted((i,j))) for i in even for j in set(range(24)) - even}
    endpoint_catalog = sys.argv[2] if len(sys.argv) > 2 else root / "four-facets.jsonl"
    assert supports(endpoint_catalog, direct_scores, orders) == known
    assert supports(sys.argv[1], recursive_scores, orders) == known
    print("Both catalogs satisfy every affine equation on all 24 rankings.")
    print("Both give precisely the 144 facets indexed by the 12 even and 12 odd omitted vertices.")
