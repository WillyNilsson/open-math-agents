"""Verify that the three specified Market Split systems have precisely one shared binary solution.

Usage: python verify_unique.py QOBLIB/01-marketsplit/instances certificates/*.json
Dependency: python-flint. All arithmetic in the verifier is integral.
"""
import argparse
import json
from pathlib import Path
from zipfile import ZipFile
from flint import fmpz_mat

SCALE = 2**20


def load_system(paths):
    coefficients, targets = [], []
    width = None
    for path in paths:
        with path.open() as stream:
            records = [list(map(int, line.split())) for line in stream
                       if line.strip() and not line.lstrip().startswith("#")]
        rows, columns = records[0]
        if len(records) != rows + 1 or any(len(r) != columns + 1 for r in records[1:]):
            raise ValueError(f"malformed system in {path}")
        if width is not None and columns != width:
            raise ValueError("systems have different widths")
        width = columns
        coefficients.extend(row[:-1] for row in records[1:])
        targets.extend(row[-1] for row in records[1:])
    return fmpz_mat(coefficients), targets


def verify_kernel(A, basis):
    rows, dimension = basis.nrows(), basis.ncols()
    if rows + A.rank() != dimension or A * basis.transpose() != fmpz_mat(A.nrows(), rows):
        raise ValueError("basis does not span the rational kernel")
    # The columns of the basis generate Z^rows exactly. Hence, if a rational
    # combination of its rows is integral, its coefficients are integral too.
    target_hnf = fmpz_mat([[int(i == j) for j in range(rows)] for i in range(dimension)])
    if basis.transpose().hnf() != target_hnf:
        raise ValueError("kernel basis is not saturated")


def scaled_projections(basis, target):
    rows = len(basis)
    vectors = fmpz_mat([[2 * x for x in row] for row in basis] + [target])
    gram = vectors * vectors.transpose()
    perm, lower, _, _ = gram.fflu()
    identity = fmpz_mat([[int(i == j) for j in range(rows + 1)] for i in range(rows + 1)])
    if perm != identity:
        raise ValueError("unexpected pivot permutation")
    # For k < rows the leading Gram determinants are positive. The fraction-free
    # triangular factors give r[k] = pivot[k]/pivot[k-1] and mu[i,k]=lower[i,k]/pivot[k].
    pivots = [int(lower[k, k]) for k in range(rows)]
    if any(p <= 0 for p in pivots):
        raise ValueError("rank deficient integer basis")
    diagonal = [SCALE * p // (pivots[i-1] if i else 1) for i, p in enumerate(pivots)]
    if min(diagonal) <= 0:
        raise ValueError("precision too low for this basis")

    def nearest(i, j):
        return (SCALE * int(lower[i, j]) + pivots[j] // 2) // pivots[j]

    # Group by column. Only coefficients below the diagonal are needed.
    columns = [[nearest(j, i) for j in range(i + 1, rows)] for i in range(rows)]
    projected = [nearest(rows, j) for j in range(rows)]
    return diagonal, columns, projected


def count_binary(basis, target):
    dimension, rank = len(target), len(basis)
    diagonal, mu, projected = scaled_projections(basis, target)
    z = [0] * rank
    count, nodes = 0, 0
    radius = dimension * SCALE
    unit = SCALE * SCALE

    def visit(i, spent, tail_error):
        nonlocal count, nodes
        nodes += 1
        if i < 0:
            point = target.copy()
            for coeff, row in zip(z, basis):
                if coeff:
                    for a, val in enumerate(row):
                        point[a] += 2 * coeff * val
            if all(abs(v) == 1 for v in point):
                count += 1
            return
        offset = projected[i] + sum(k * v for k, v in zip(z[i+1:], mu[i]))
        # Enumerate all integers by nondecreasing distance from -offset/SCALE.
        nearest = (-offset + SCALE//2) // SCALE
        sign = -1 if offset + nearest*SCALE > 0 else 1
        h = 0
        while True:
            delta = (h+1)//2 if h%2 else -(h//2)
            k = nearest + sign*delta
            discrepancy = max(0, abs(offset + k*SCALE) - tail_error)
            # The floor and both rounding allowances bound the exact new squared
            # length from below. The perpendicular part of target is discarded.
            cost = diagonal[i] * discrepancy**2 // unit
            if cost + spent > radius:
                return
            z[i] = k
            visit(i-1, spent + cost, tail_error + abs(k))
            h += 1

    visit(rank-1, 0, 1)
    return count, nodes


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("inputs", type=Path)
    parser.add_argument("certificate", type=Path, nargs="+")
    args = parser.parse_args()
    def records():
        for path in args.certificate:
            if path.suffix == ".zip":
                with ZipFile(path) as archive:
                    for name in sorted(archive.namelist()):
                        if name.endswith(".json"):
                            yield Path(name), json.loads(archive.read(name))
            else:
                yield path, json.loads(path.read_text())

    for path, entry in records():
        A, b = load_system([args.inputs / name for name in entry["inputs"]])
        if len(entry["bits"]) != A.ncols() or set(entry["bits"]) - {"0", "1"}:
            raise ValueError("invalid candidate vector")
        x = list(map(int, entry["bits"]))
        if A*fmpz_mat([[i] for i in x]) != fmpz_mat([[i] for i in b]):
            raise ValueError("candidate does not solve all equations")
        K = entry["basis"]
        verify_kernel(A, fmpz_mat(K))
        count, nodes = count_binary(K, [2*i-1 for i in x])
        if count != 1:
            raise ValueError(f"{path.name}: found {count} common solutions")
        print(f"{path.stem}: exactly one common binary allocation ({nodes:,} nodes)", flush=True)


if __name__ == "__main__":
    main()
