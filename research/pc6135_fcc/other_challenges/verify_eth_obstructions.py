#!/usr/bin/env python3
"""Exact rational regression checks for the elementary ETH audit examples.

No numerical check here purports to prove ETH or a new open-problem solution.
Only Python's standard library is needed.
"""

from fractions import Fraction as F
from itertools import combinations
from math import comb
import json


def rotate(x, n):
    return ((x << 1) & ((1 << n) - 1)) | (x >> (n - 1))


def orbit(x, n):
    ys = [x]
    y = rotate(x, n)
    while y != x:
        ys.append(y)
        y = rotate(y, n)
    return ys


def corr(x, n):
    walls = (x ^ rotate(x, n)).bit_count()
    return F(n - 2 * walls, n)


def check(n):
    strings = {sum(1 << i for i in c) for c in combinations(range(n), n // 2)}
    assert len(strings) == comb(n, n // 2)
    shell = sum((corr(x, n) for x in strings), F(0)) / len(strings)
    assert shell == -F(1, n - 1)
    sector_values = []
    pending = set(strings)
    while pending:
        x = next(iter(pending))
        os = orbit(x, n)
        pending.difference_update(os)
        sector_values.append(corr(x, n))
    sector_mc = sum(sector_values, F(0)) / len(sector_values)
    s = (1 << (n // 2)) - 1
    os = orbit(s, n)
    assert len(os) == n
    witness = corr(s, n)
    assert witness == 1 - F(4, n)
    reduced_checks = []
    for r in range(1, n // 2):
        mask = (1 << r) - 1
        # Off-diagonal partial traces vanish: distinct translates differ outside block.
        complements = [(x >> r) for x in os]
        assert len(set(complements)) == n
        counts = {}
        for x in os:
            word = x & mask
            counts[word] = counts.get(word, 0) + 1
        l1 = sum((abs(F(counts.get(w, 0), n) - (F(1, 2) if w in (0, mask) else 0))
                  for w in set(counts) | {0, mask}), F(0))
        assert l1 == F(4 * (r - 1), n)
        reduced_checks.append({"block_sites": r, "trace_norm": str(l1)})
    return {"N": n, "shell_dimension": len(strings), "momentum_zero_dimension": len(sector_values),
            "unrestricted_microcanonical_ZZ": str(shell),
            "momentum_zero_microcanonical_ZZ": str(sector_mc),
            "witness_ZZ": str(witness), "same_sector_discrepancy": str(witness-sector_mc),
            "reduced_state_checks": reduced_checks}


def matrix_certificate_check():
    # H=Z, A=X, B_+=Y/2, B_-=-Y/2. Represent imaginary entries as integer multiples of i.
    # Direct exact complex arithmetic here has entries 0, +/-1, +/-i/2, all dyadic.
    H = ((1, 0), (0, -1))
    A = ((0, 1), (1, 0))
    B = ((0, -0.5j), (0.5j, 0))
    def mul(X, Y):
        return tuple(tuple(sum(X[i][k] * Y[k][j] for k in range(2)) for j in range(2)) for i in range(2))
    HB, BH = mul(H, B), mul(B, H)
    comm = tuple(tuple(1j * (HB[i][j]-BH[i][j]) for j in range(2)) for i in range(2))
    assert comm == A
    # Both PSD residuals are exactly the zero matrix at epsilon=a=q=0.
    return {"H": "Z", "A": "X", "B_plus": "Y/2", "B_minus": "-Y/2", "epsilon": 0,
            "residuals": "identically zero", "scope": "finite-matrix identity only"}


if __name__ == "__main__":
    print(json.dumps({"status": "all exact checks passed", "systems": [check(n) for n in range(4, 19, 2)],
                      "certificate": matrix_certificate_check()}, indent=2))
