#!/usr/bin/env python3
"""Exact integer audit of the known four-qutrit AME state.

No numerical eigenvalues are needed. All reduced matrices below have the
common normalization denominator 9. The program checks every subsystem.
It does not construct a local Hamiltonian or disprove an area law.
"""
from itertools import combinations, product
from pathlib import Path
import json


if not __debug__:
    raise RuntimeError("Run without -O: assertions are part of this verification")

def reduce_counts(support, kept):
    traced = tuple(i for i in range(4) if i not in kept)
    labels = list(product(range(3), repeat=len(kept)))
    index = {x: i for i, x in enumerate(labels)}
    matrix = [[0] * len(labels) for _ in labels]
    for x in support:
        for y in support:
            if all(x[t] == y[t] for t in traced):
                a = index[tuple(x[t] for t in kept)]
                b = index[tuple(y[t] for t in kept)]
                matrix[a][b] += 1
    return matrix


def matmul(a, b):
    return [[sum(x*y for x, y in zip(row, col)) for col in zip(*b)] for row in a]


def check():
    support = [(i, j, (i+j) % 3, (i+2*j) % 3) for i in range(3) for j in range(3)]
    assert len(set(support)) == 9
    rows = []
    for size in range(5):
        for kept in combinations(range(4), size):
            a = reduce_counts(support, kept)
            entropy_units = min(size, 4-size)
            rank = 3**entropy_units
            numerator_eigenvalue = 9 // rank
            assert sum(a[i][i] for i in range(len(a))) == 9
            assert matmul(a, a) == [[numerator_eigenvalue*x for x in row] for row in a]
            if size <= 2:
                assert a == [[numerator_eigenvalue*int(i == j) for j in range(len(a))]
                             for i in range(len(a))]
            rows.append({"subsystem": list(kept), "matrix_dimension": len(a),
                         "rank": rank, "nonzero_eigenvalue": f"1/{rank}",
                         "entropy_in_units_log3": entropy_units})
    entropy = {tuple(r["subsystem"]): r["entropy_in_units_log3"] for r in rows}
    information = [entropy[(0,)] + entropy[(j,)] - entropy[(0,j)] for j in (1,2,3)]
    assert information == [0,0,0]
    assert entropy[(1,2,3)] == 1
    tc = sum(entropy[(j,)] for j in (1,2,3)) - entropy[(1,2,3)]
    dtc = sum(entropy[p] for p in combinations((1,2,3),2)) - 2*entropy[(1,2,3)]
    assert sum(information) == 2*entropy[(0,)] + tc - dtc
    return {"passed": True, "arithmetic": "exact Python integers",
            "state": "(1/3) sum_(i,j in Z3) |i,j,i+j,i+2j>",
            "normalization_denominator": 9, "subsystems_checked": len(rows),
            "marginals": rows, "I_B_Aj_in_units_log3": information,
            "S_A_in_units_log3": 1, "total_correlation_in_units_log3": tc,
            "dual_total_correlation_in_units_log3": dtc,
            "physical_counterexample": False,
            "scope": "Failure of a proposed three-family entropy cancellation, not of PC-254"}


if __name__ == "__main__":
    result = check()
    (Path(__file__).with_name("three_family_diagnostics.json")).write_text(json.dumps(result, indent=2)+"\n")
    print(json.dumps({k:v for k,v in result.items() if k != "marginals"}, indent=2))
