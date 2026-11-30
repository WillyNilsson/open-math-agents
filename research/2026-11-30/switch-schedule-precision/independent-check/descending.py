"""Check all rank classes by intersecting ambient hyperplanes from the top down."""

import argparse
from functools import cache
from itertools import permutations
from math import gcd
from pathlib import Path

from flint import fmpz_mat


PERMUTATIONS = list(permutations(range(4)))
COLUMNS = [
    (1,) + tuple(int(permutation[i] == j) for i in range(3) for j in range(3))
    for permutation in PERMUTATIONS
]
FULL = (1 << len(COLUMNS)) - 1


def members(mask):
    while mask:
        bit = mask & -mask
        yield bit.bit_length() - 1
        mask ^= bit


def dot(left, right):
    return sum(a * b for a, b in zip(left, right, strict=True))


def read_hyperplanes(path):
    hyperplanes = {}
    for line in path.read_text().splitlines():
        mask, *normal = map(int, line.split())
        assert mask not in hyperplanes and len(normal) == 10
        evaluations = [dot(normal, column) for column in COLUMNS]
        assert mask == sum(1 << i for i, value in enumerate(evaluations) if value == 0)
        assert rank(mask) == 9 and gcd(*normal) == 1
        hyperplanes[mask] = (normal, evaluations)
    assert len(hyperplanes) == 7813
    return hyperplanes


def build_symmetries():
    """Precompute each relabeling's action on three successive bytes of a mask."""
    actions = []
    for left in PERMUTATIONS:
        for right in PERMUTATIONS:
            for transpose in (False, True):
                images = []
                for permutation in PERMUTATIONS:
                    if transpose:
                        permutation = tuple(permutation.index(i) for i in range(4))
                    image = tuple(left[permutation[right[i]]] for i in range(4))
                    images.append(1 << PERMUTATIONS.index(image))
                actions.append([
                    [sum(images[8 * chunk + r] for r in members(byte)) for byte in range(256)]
                    for chunk in range(3)
                ])
    return actions


def canonical_representative(actions):
    known = {}

    def canonical(mask):
        if mask not in known:
            low, middle, high = mask & 255, (mask >> 8) & 255, mask >> 16
            orbit = {a[low] | b[middle] | c[high] for a, b, c in actions}
            representative = min(orbit)
            for member in orbit:
                known[member] = representative
        return known[mask]

    return canonical


@cache
def rank(flat):
    return fmpz_mat([COLUMNS[i] for i in members(flat)]).rank() if flat else 0


def saturated_basis(flat, dimension):
    """Find a basis of span(flat) intersected with Z^10 by a unimodular change."""
    matrix = fmpz_mat([COLUMNS[i] for i in members(flat)]).transpose()
    hermite, transform = matrix.hnf(transform=True)
    assert abs(transform.det()) == 1 and hermite == transform * matrix
    assert hermite.rank() == dimension
    assert all(
        hermite[i, j] == 0
        for i in range(dimension, 10)
        for j in range(hermite.ncols())
    )
    # The preimages of the first dimension unit vectors span the saturated lattice.
    transposed_inverse = transform.inv().transpose()
    return [[int(transposed_inverse[i, j]) for j in range(10)] for i in range(dimension)]


def check_flat(flat, dimension, hyperplanes, canonical):
    subflats = {}
    for ambient_mask in hyperplanes:
        intersection = flat & ambient_mask
        if intersection == flat or intersection.bit_count() < dimension - 1:
            continue
        if intersection not in subflats and rank(intersection) == dimension - 1:
            subflats[intersection] = ambient_mask

    lattice_basis = saturated_basis(flat, dimension)
    candidate_vertices = flat
    lower_representatives = set()
    facet_count = 0
    for subflat, ambient_mask in subflats.items():
        lower_representatives.add(canonical(subflat))
        normal, evaluations = hyperplanes[ambient_mask]
        outside = list(members(flat ^ subflat))
        values = [evaluations[i] for i in outside]
        if min(values) < 0 < max(values):
            continue
        facet_count += 1
        # The positive generator of normal(span(flat) ∩ Z^10) rescales the
        # ambient normal to a primitive functional on the flat lattice.
        content = gcd(*(dot(vector, normal) for vector in lattice_basis))
        assert content > 0
        height_one = sum(1 << i for i in outside if abs(evaluations[i]) == content)
        candidate_vertices &= subflat | height_one
    assert candidate_vertices, (dimension, flat)
    return lower_representatives, facet_count


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('hyperplanes', type=Path)
    args = parser.parse_args()
    hyperplanes = read_hyperplanes(args.hyperplanes)
    canonical = canonical_representative(build_symmetries())
    level = {FULL}
    expected = [1, 23, 83, 127, 115, 61, 30, 10, 4, 1]
    for dimension in range(10, 0, -1):
        assert len(level) == expected[10 - dimension]
        next_level = set()
        facet_count = 0
        for flat in level:
            assert rank(flat) == dimension
            lower, facets = check_flat(flat, dimension, hyperplanes, canonical)
            next_level.update(lower)
            facet_count += facets
        print(f'Rank {dimension}: {len(level)} flat classes, {facet_count} relative facets',
              flush=True)
        level = next_level
    assert level == {0}
    print('All 455 nonzero flat classes passed using 7,813 ambient hyperplanes.')


if __name__ == '__main__':
    main()
