"""Solve a batch of anonymous numerical systems. Only the files matrix* in the input directory are read."""
import argparse
import json
from math import isqrt
import time
from concurrent.futures import ProcessPoolExecutor
from itertools import combinations
from pathlib import Path

import numpy as np
from fpylll import BKZ, LLL, Enumeration, EvaluatorStrategy, FPLLL, GSO, IntegerMatrix


def read_numeric(path):
    with path.open() as stream:
        rows, cols = map(int, next(stream).split())
        data = np.asarray([list(map(int, line.split())) for line in stream], dtype=np.int64)
    if data.shape != (rows, cols + 1):
        raise ValueError("unexpected matrix shape")
    return data


def partition(matrices):
    """Link matrices by Pearson correlation of their aligned coefficient entries."""
    names = sorted(matrices)
    parent = {name: name for name in names}

    def root(name):
        while name != parent[name]:
            name = parent[name]
        return name

    normalized = {}
    for name, data in matrices.items():
        values = data[:, :-1].flatten().astype(float)
        values -= values.mean()
        normalized[name] = values / np.linalg.norm(values)
    for i, j in combinations(names, 2):
        if matrices[i].shape == matrices[j].shape and normalized[i] @ normalized[j] > 0.7:
            parent[root(i)] = root(j)
    groups = {}
    for name in names:
        groups.setdefault(root(name), []).append(name)
    result = []
    for group in groups.values():
        if len(group) >= 3:
            result.append(group)
        else:
            result.extend([name] for name in group)
    return result


def recover_individual(matrix, target):
    n = matrix.shape[1]
    scale = 2 * isqrt(n) + 2
    start = time.monotonic()
    basis = np.hstack([2 * np.eye(n, dtype=np.int64), scale * matrix.T])
    reduced = IntegerMatrix.from_matrix(basis.tolist())
    target_point = [1] * n + (scale * target).tolist()
    FPLLL.set_random_seed(42)
    LLL.reduction(reduced)
    block = 24 if n > 30 else 0
    if block:
        BKZ.reduction(reduced, BKZ.Param(block_size=block, max_loops=3))
        LLL.reduction(reduced)
    gso = GSO.Mat(reduced)
    gso.update_gso()
    enum = Enumeration(gso, nr_solutions=1, strategy=EvaluatorStrategy.FIRST_N_SOLUTIONS)
    _, coords = enum.enumerate(0, n, n + 0.25, 0, target=gso.from_canonical(target_point))[0]
    point = reduced.multiply_left(tuple(round(c) for c in coords))
    if sum((a-b)**2 for a,b in zip(point, target_point)) != n:
        raise ArithmeticError("no exact binary witness recovered")
    bits = [point[i] // 2 for i in range(n)]
    if set(bits) - {0, 1} or not np.array_equal(matrix @ bits, target):
        raise ArithmeticError("invalid integer allocation")
    return "".join(map(str, bits)), block, round(time.monotonic() - start, 4)


def recover(task):
    names, systems = task
    data = np.vstack(systems)
    matrix, target = data[:, :-1], data[:, -1]
    rows, cols = matrix.shape
    if len(names) == 1:
        return names, *recover_individual(matrix, target)
    # A feasible x yields the short vector (2*x-1, 1, 0) in this row lattice.
    basis = np.zeros((cols + 1, cols + 1 + rows), dtype=np.int64)
    basis[:cols, :cols] = 2 * np.eye(cols, dtype=np.int64)
    basis[:cols, cols+1:] = 200 * matrix.T
    basis[cols, :cols] = -1
    basis[cols, cols] = 1
    basis[cols, cols+1:] = -200 * target
    reduced = IntegerMatrix.from_matrix(basis.tolist())
    start = time.monotonic()
    for block in (0, 12, 20, 26, 32, 38, 44):
        if block == 0:
            LLL.reduction(reduced)
        else:
            BKZ.reduction(reduced, BKZ.Param(block_size=min(block, cols+1), max_loops=4))
        for row in reduced:
            vector = list(row)
            sign = vector[cols]
            if abs(sign) != 1 or any(abs(v) != 1 for v in vector[:cols]):
                continue
            bits = [(1 + sign*v) // 2 for v in vector[:cols]]
            if np.array_equal(matrix @ bits, target):
                return names, "".join(map(str, bits)), block, round(time.monotonic()-start, 4)
    return names, None, None, round(time.monotonic()-start, 4)


def solve(directory, output, jobs, only):
    matrices = {p.name: read_numeric(p) for p in sorted(directory.glob("matrix*"))}
    groups = partition(matrices)
    tasks = [(group, [matrices[name] for name in group]) for group in groups
             if only == "all" or (only == "groups") == (len(group) > 1)]
    tasks.sort(key=lambda t: (len(t[0]) == 1, -t[1][0].shape[1]))
    start = time.monotonic()
    with ProcessPoolExecutor(jobs) as pool, output.open("w") as out:
        for names, bits, block, seconds in pool.map(recover, tasks):
            out.write(json.dumps(dict(inputs=names, bits=bits, block=block, seconds=seconds)) + "\n")
            out.flush()
            print(f"{len(names)} inputs, {names[0]}: {'verified' if bits else 'unsolved'}, {seconds}s", flush=True)
    print(f"Total wall seconds {time.monotonic()-start:.3f}", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--jobs", type=int, default=1)
    parser.add_argument("--only", choices=["all","groups","singletons"], default="all")
    args = parser.parse_args()
    solve(args.directory, args.output, args.jobs, args.only)
