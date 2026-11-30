"""Count all binary allocations for each group, with an exact integer sphere enumeration."""
import argparse
import json
from concurrent.futures import ProcessPoolExecutor
from math import isqrt
from pathlib import Path

from flint import fmpz_mat
from fpylll import BKZ, IntegerMatrix, LLL


def numeric_rows(path):
    with path.open() as stream:
        lines = (line for line in stream if line.strip() and not line.lstrip().startswith("#"))
        m, n = map(int, next(lines).split())
        rows = [list(map(int, next(lines).split())) for _ in range(m)]
    if any(len(row) != n + 1 for row in rows):
        raise ValueError(f"invalid dimensions in {path}")
    return rows


def integer_kernel(matrix):
    m, n = matrix.nrows(), matrix.ncols()
    scaled = (100000 * matrix.transpose()).tolist()
    rows = [[int(i == j) for j in range(n)] + list(map(int, scaled[i])) for i in range(n)]
    reduced = IntegerMatrix.from_matrix(rows)
    LLL.reduction(reduced)
    candidates = []
    for row in reduced:
        v = list(row)
        if not any(v[n:]):
            candidates.append(v[:n])
    if not candidates:
        raise ArithmeticError("no candidate kernel rows")
    reduced = IntegerMatrix.from_matrix(candidates)
    BKZ.reduction(reduced, BKZ.Param(block_size=min(25, len(candidates)), max_loops=3))
    kernel = fmpz_mat([list(row) for row in reduced])
    d = kernel.nrows()
    if d + matrix.rank() != n or not (matrix * kernel.transpose()).is_zero():
        raise ArithmeticError("failed rational kernel check")
    # Row Hermite form is obtained by unimodular operations. Identity rows
    # imply the columns of the kernel basis generate the whole coordinate lattice.
    hermite = kernel.transpose().hnf()
    if any(hermite[i,j] != int(i == j) for i in range(d) for j in range(d)):
        raise ArithmeticError("kernel basis has no certified integral right inverse")
    return kernel


def fraction_free_gram(kernel, offset):
    # G is the Gram matrix of 2K_0, ..., 2K_(d-1), offset.
    vectors = fmpz_mat((2 * kernel).tolist() + [offset])
    gram = vectors * vectors.transpose()
    coeff = [list(map(int, row)) for row in gram.tolist()]
    d = kernel.nrows()
    det = [1]
    for j in range(d):
        pivot = coeff[j][j]
        if pivot <= 0:
            raise ArithmeticError("degenerate kernel basis")
        for i in range(j + 1, d + 1):
            for k in range(j + 1, i + 1):
                num = coeff[i][k] * pivot - coeff[i][j] * coeff[k][j]
                coeff[i][k], rem = divmod(num, det[j])
                if rem:
                    raise ArithmeticError("fraction-free elimination failed")
        det.append(pivot)
    det.append(coeff[d][d])
    return det, coeff


def count_group(task):
    folder, names, bits = task
    rows = [row for name in names for row in numeric_rows(folder / name)]
    if any(c not in "01" for c in bits):
        raise ValueError("nonbinary initial solution")
    x = list(map(int, bits))
    if any(len(row) != len(x) + 1 or sum(a*t for a,t in zip(row,x)) != row[-1] for row in rows):
        raise ValueError("initial allocation fails")
    matrix = fmpz_mat([row[:-1] for row in rows])
    kernel = integer_kernel(matrix)
    d, n = kernel.nrows(), len(x)
    det, coeff = fraction_free_gram(kernel, [2*t - 1 for t in x])
    offsets = coeff[d][:d]
    nodes = solutions = 0

    def visit(j, budget):
        nonlocal nodes, solutions
        nodes += 1
        if j < 0:
            solutions += 1
            return
        radius = isqrt(budget * det[j])
        denom = det[j + 1]
        s = offsets[j]
        low = -((s + radius) // denom)
        high = (radius - s) // denom
        for z in range(low, high + 1):
            next_budget, rem = divmod(budget * det[j] - (s + z*denom)**2, denom)
            if rem:
                raise ArithmeticError("nonintegral residual budget")
            if z:
                for i in range(j):
                    offsets[i] += z * coeff[j][i]
            visit(j - 1, next_budget)
            if z:
                for i in range(j):
                    offsets[i] -= z * coeff[j][i]

    visit(d - 1, n*det[d] - det[d + 1])
    return {"instances": names, "variables": n, "kernel_rank": d,
            "nodes": nodes, "common_binary_allocations": solutions}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("instances", type=Path)
    parser.add_argument("groups", type=Path)
    parser.add_argument("allocations", type=Path)
    parser.add_argument("--jobs", type=int, default=1)
    args = parser.parse_args()
    groups = json.loads(args.groups.read_text())
    allocations = json.loads(args.allocations.read_text())
    tasks = []
    for names in groups:
        bits = {allocations[name] for name in names}
        if len(bits) != 1:
            raise ValueError(f"inconsistent starting allocations in group {names}")
        tasks.append((args.instances, names, bits.pop()))
    with ProcessPoolExecutor(args.jobs) as pool:
        for row in pool.map(count_group, tasks):
            print(json.dumps(row), flush=True)
