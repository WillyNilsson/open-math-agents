#!/usr/bin/env python3
"""Exact finite checks supporting the written intrinsic East comparison.

These checks do not replace the universal martingale and conditioning proof.
Only Python's standard library is needed; no floating point is used.
"""

from fractions import Fraction as F
from itertools import product
from math import factorial
from pathlib import Path
import json


def psd_ldl(matrix):
    """Exact symmetric elimination, allowing zero pivots of a PSD matrix."""
    a = [row[:] for row in matrix]
    size = len(a)
    rank = 0
    for k in range(size):
        pivot = a[k][k]
        assert pivot >= 0, (k, pivot)
        if pivot == 0:
            assert all(a[k][j] == 0 for j in range(k + 1, size))
            continue
        rank += 1
        for i in range(k + 1, size):
            for j in range(i, size):
                value = a[i][j] - a[i][k] * a[k][j] / pivot
                a[i][j] = value
                a[j][i] = value
    return rank


def check_coarse_chain(rho, coordinates, local_states):
    p = 1 - rho
    weights = (rho, p) if local_states == 2 else (rho, p / 3, 2 * p / 3)
    states = list(product(range(local_states), repeat=coordinates))
    index = {x: j for j, x in enumerate(states)}
    probs = []
    for x in states:
        prob = F(1)
        for value in x:
            prob *= weights[value]
        probs.append(prob)
    count = len(states)
    form = [[F(0) for _ in states] for _ in states]
    for row, x in enumerate(states):
        for i in range(coordinates):
            if i and x[i - 1] == 0:
                continue
            for value, weight in enumerate(weights):
                if value == x[i]:
                    continue
                y = x[:i] + (value,) + x[i + 1:]
                conductance = probs[row] * weight
                form[row][row] += conductance
                form[row][index[y]] -= conductance
    assert all(form[i][j] == form[j][i]
               for i in range(count) for j in range(count))
    # A rational weakening of (sqrt(p)-sqrt(rho))**2.
    bound = (1 - 2 * rho) ** 2 / 2
    diff = [[form[i][j] + bound * probs[i] * probs[j]
             - (bound * probs[i] if i == j else 0)
             for j in range(count)] for i in range(count)]
    rank = psd_ldl(diff)
    assert rank == count - 1
    return {
        "bad_probability": str(rho),
        "coordinates": coordinates,
        "local_states": local_states,
        "dimension": count,
        "proved_rational_gap_lower_bound": str(bound),
        "exact_psd_rank": rank,
    }


def floor_log2_reciprocal(c):
    m = 0
    while 2 ** (m + 1) * c <= 1:
        m += 1
    assert 2 ** m * c <= 1 < 2 ** (m + 1) * c
    return m


def check_factorial_ratio(c):
    b = (c.denominator + c.numerator - 1) // c.numerator
    m = floor_log2_reciprocal(c)
    n = (2 * b - 1).bit_length()
    assert m >= 2 and n - m in (1, 2)
    assert 2 * b * c <= 3
    q = c ** m * 2 ** (m * (m - 1) // 2) / factorial(m - 1)
    finite_gap_scale = c ** n * 2 ** (n * (n - 1) // 2) / factorial(n)
    ratio = finite_gap_scale / q
    d = n - m
    denominator = 1
    for j in range(m, m + d + 1):
        denominator *= j
    expected = (2 ** m * c) ** d * 2 ** (d * (d - 1) // 2) / denominator
    assert ratio == expected
    assert ratio >= F(1, 2 * (m + 2) ** 3) >= c ** 3 / 2
    assert 0 < q <= F(1, 8)


def check_prefix_decomposition(block_length, blocks):
    sites = block_length * blocks
    count = 0
    for bits in product((0, 1), repeat=sites):
        # Coarse first-block energy plus each two-block local comparison.
        multiplicities = [1 if i < block_length else 0 for i in range(sites)]
        for j in range(1, blocks):
            left = (j - 1) * block_length
            end_left = j * block_length
            end_right = (j + 1) * block_length
            witnesses = [r for r in range(left, end_left)
                         if bits[r] and not any(bits[left:r])]
            assert len(witnesses) == int(any(bits[left:end_left]))
            for i in range(left, end_right):
                indicators = sum(r < i for r in witnesses)
                assert indicators <= 1
                multiplicities[i] += indicators
        assert max(multiplicities) <= 2
        count += 1
    return count


def main():
    coarse_results = []
    for rho in (F(1, 8), F(1, 4), F(3, 8), F(49, 100)):
        for coordinates in (1, 2, 3):
            for local_states in (2, 3):
                coarse_results.append(check_coarse_chain(rho, coordinates, local_states))
    samples = set()
    for m in range(2, 41):
        samples.update((F(1, 2 ** m), F(1, 2 ** m + 1),
                        F(1, 2 ** (m + 1) - 1), F(3, 4 * 2 ** m)))
    for c in sorted(samples):
        check_factorial_ratio(c)
    prefix_states = sum(check_prefix_decomposition(b, blocks)
                        for b, blocks in ((1, 4), (2, 4), (3, 3)))
    result = {
        "status": "PASS",
        "arithmetic": "exact rational, no floating point",
        "coarse_chain_psd_checks": coarse_results,
        "factorial_index_and_ratio_samples": len(samples),
        "prefix_and_overlap_configuration_checks": prefix_states,
        "scope": "Finite supporting checks; the universal statement is proved in the companion note.",
    }
    path = Path(__file__).with_name("intrinsic_comparison_results.json")
    path.write_text(json.dumps(result, indent=2) + "\n")
    print(json.dumps({key: value for key, value in result.items()
                      if key != "coarse_chain_psd_checks"}, indent=2))


if __name__ == "__main__":
    main()
