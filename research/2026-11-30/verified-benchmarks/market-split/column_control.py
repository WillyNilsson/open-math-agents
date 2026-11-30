"""Independently permute the columns of each market, then count related numeric matrices.

Each permutation is applied to the corresponding allocation as well. The
transformed matrix describes the identical individual problem with renamed
variables. Count Pearson correlations above 0.7 by an integer comparison.
"""
import argparse
import json
import random
from collections import defaultdict
from itertools import combinations
from pathlib import Path


def correlation_edges(groups):
    edges = []
    for matrices in groups.values():
        for (name_x, x), (name_y, y) in combinations(matrices, 2):
            n = len(x)
            sx, sy = sum(x), sum(y)
            cross = n * sum(a * b for a, b in zip(x, y)) - sx * sy
            xx = n * sum(a * a for a in x) - sx * sx
            yy = n * sum(b * b for b in y) - sy * sy
            if cross > 0 and 100 * cross * cross > 49 * xx * yy:
                edges.append((name_x, name_y))
    return edges


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('instances', type=Path)
    parser.add_argument('allocations', type=Path)
    args = parser.parse_args()
    allocations = json.loads(args.allocations.read_text())
    original, permuted = defaultdict(list), defaultdict(list)
    rng = random.Random(20261130)
    equation_count = 0
    for name, bits in sorted(allocations.items()):
        with (args.instances / name).open() as source:
            lines = (line.partition('#')[0].strip() for line in source)
            records = (list(map(int, line.split())) for line in lines if line)
            m, n = next(records)
            raw = list(records)
        if len(raw) != m or any(len(row) != n + 1 for row in raw):
            raise ValueError(f'{name}: invalid matrix')
        order = list(range(n))
        rng.shuffle(order)
        if len(bits) != n or set(bits) - {'0', '1'}:
            raise ValueError(f'{name}: invalid allocation')
        renamed_bits = [int(bits[j]) for j in order]
        flat = []
        for row in raw:
            renamed_row = [row[j] for j in order]
            if sum(x * a for x, a in zip(renamed_bits, renamed_row)) != row[-1]:
                raise ValueError(f'{name}: relabelled allocation fails')
            flat.extend(renamed_row)
        equation_count += m
        original[m, n].append((name, [a for row in raw for a in row[:-1]]))
        permuted[m, n].append((name, flat))
    before, after = correlation_edges(original), correlation_edges(permuted)
    print(f'Original file pairs with coefficient correlation above 0.7: {len(before)}.')
    print(f'File pairs above 0.7 after independent column relabelling: {len(after)}.')
    print(f'All {len(allocations)} relabelled allocations satisfy all {equation_count} equalities.')


if __name__ == '__main__':
    main()
