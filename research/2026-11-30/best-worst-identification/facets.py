"""Exact endpoint-conditioned best–worst facets. Exhaustive enumeration grows quickly."""
import argparse
from functools import reduce
from itertools import combinations, permutations
from math import gcd, lcm
import json
from sympy import Matrix, zeros


def coordinates(n, proper=False):
    """A coordinate is (menu tuple, reported best, reported worst)."""
    return [(menu, a, b) for k in range(2, n + (0 if proper else 1))
            for menu in combinations(range(n), k) for a, b in permutations(menu, 2)]


def prediction(order, coords):
    position = {x: i for i, x in enumerate(order)}
    return tuple(int(min(s, key=position.get) == a and max(s, key=position.get) == b)
                 for s, a, b in coords)


def primitive(v):
    den = lcm(*(int(x.q) for x in v))
    integers = tuple(int(den*x) for x in v)
    divisor = reduce(gcd, integers, 0)
    return tuple(i//divisor for i in integers)


def rows(vectors, width):
    return Matrix(vectors) if vectors else zeros(0, width)


class EndpointDescription:
    """Exact equality basis and a facet generator in observable coordinates."""
    def __init__(self, n):
        if n < 2:
            raise ValueError("expected at least two items")
        self.n = n
        self.coords = coordinates(n, proper=True)
        self.labels = tuple(permutations(range(n), 2))
        self.blocks = []
        self.anchors = []
        widths = len(self.coords)
        diffs = []
        for a, b in self.labels:
            inside = [x for x in range(n) if x not in (a,b)]
            block = [prediction((a,*order,b), self.coords) for order in permutations(inside)]
            self.anchors.append(block[0])
            translated = [tuple(v-w for v,w in zip(row,block[0])) for row in block]
            self.blocks.append(translated)
            diffs.extend(translated[1:])
        basis_inputs = rows(diffs, widths)
        self.pivots = list(basis_inputs.rref()[1])
        self.d = len(self.pivots)
        self.equalities = [primitive(row) for row in basis_inputs.nullspace()]
        self.projected = [[tuple(row[j] for j in self.pivots) for row in block]
                          for block in self.blocks]

    def facet_stream(self):
        """Yields vertical rows, then mixed rows. Exact, exhaustive, potentially very slow."""
        dim = self.d
        for skip, label in enumerate(self.labels):
            other = [v for i, block in enumerate(self.projected) if i != skip for v in block[1:]]
            if rows(other, dim).rank() == dim:
                yield {"kind":"endpoint", "best":label[0], "worst":label[1]}
        if dim == 0:
            return
        directions = set()
        for block in self.projected:
            for a,b in combinations(block, 2):
                direction = primitive(Matrix([x-y for x,y in zip(a,b)]))
                directions.add(min(direction, tuple(-v for v in direction)))
        seen = set()
        for subset in combinations(sorted(directions), dim-1):
            null = rows(list(subset),dim).nullspace()
            if len(null) != 1:
                continue
            raw = primitive(null[0])
            for u in (raw, tuple(-v for v in raw)):
                if u in seen:
                    continue
                seen.add(u)
                offsets, ties = [], []
                for block in self.projected:
                    heights = [sum(a*b for a,b in zip(u,v)) for v in block]
                    h = max(heights)
                    offsets.append(h)
                    top = [v for v,hv in zip(block,heights) if hv == h]
                    ties.extend(tuple(a-b for a,b in zip(v,top[0])) for v in top[1:])
                if rows(ties,dim).rank() == dim-1:
                    yield {"kind":"mixed", "normal":u, "offsets":offsets}

    def structure(self):
        """Observations: lambda in endpoint order; y in proper-menu order."""
        return {"items":self.n, "proper_coordinates":self.coords, "endpoint_order":self.labels,
                "anchors":self.anchors, "pivot_columns":self.pivots,
                "centered_equalities":self.equalities,
                "affine_dimension":len(self.labels)-1+self.d}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("items", type=int)
    parser.add_argument("--dimensions", action="store_true",
                        help="compute the affine dimensions only")
    args = parser.parse_args()
    system = EndpointDescription(args.items)
    if args.dimensions:
        print("endpoint classes", len(system.labels), "fiber dimension", system.d,
              "affine dimension", len(system.labels)-1+system.d)
    else:
        print(json.dumps(system.structure()))
        for facet in system.facet_stream():
            print(json.dumps(facet))
