#!/usr/bin/env python3
"""Independent exact finite audit for the PC-6135 width extension.

This verifies rational arithmetic and finite certificates only. It does not
verify the cited spherical-code theorem, compactness, finite minimizer existence,
the infinite tail, or the full crystallization conclusion.
"""
from collections import Counter, defaultdict
from fractions import Fraction as F
from itertools import product, permutations, combinations
from math import isqrt, prod
import json


def determinant(a):
    # Gaussian elimination; independent of the prior script's cofactor formula.
    a = [[F(x) for x in row] for row in a]
    result = F(1)
    for j in range(len(a)):
        pivot = next((i for i in range(j, len(a)) if a[i][j]), None)
        if pivot is None:
            return F(0)
        if pivot != j:
            a[j], a[pivot] = a[pivot], a[j]
            result = -result
        v = a[j][j]
        result *= v
        a[j] = [x / v for x in a[j]]
        for i in range(j + 1, len(a)):
            v = a[i][j]
            a[i] = [x - v * y for x, y in zip(a[i], a[j])]
    return result


def inverse(a):
    n = len(a)
    a = [[F(x) for x in row] + [F(i == j) for j in range(n)]
         for i, row in enumerate(a)]
    for j in range(n):
        pivot = next(i for i in range(j, n) if a[i][j])
        a[j], a[pivot] = a[pivot], a[j]
        v = a[j][j]
        a[j] = [x / v for x in a[j]]
        for i in range(n):
            if i != j:
                v = a[i][j]
                a[i] = [x - v * y for x, y in zip(a[i], a[j])]
    return [row[n:] for row in a]


def dot(u, v):
    return sum(x * y for x, y in zip(u, v))


def sub(u, v):
    return tuple(x - y for x, y in zip(u, v))


def sqrt_interval(s, den=10**9):
    lo = F(isqrt(s.numerator * den**2 // s.denominator), den)
    hi = lo + F(1, den)
    assert lo**2 < s < hi**2
    return lo, hi


def hcp_barrier_interval(s, w):
    lo, hi = sqrt_interval(s)
    b, r1 = 1 + w, F(21, 10)
    assert b < lo < hi < r1
    other = prod((s - k)**2 for k in range(2, 6))
    return ((lo - b)**2 * (r1 - hi)**2 * other,
            (hi - b)**2 * (r1 - lo)**2 * other)


def main():
    # The algebraic identity and monotonicity extend the endpoint check to
    # every real width 0 < w <= 1/100. See the accompanying written proof.
    w, a, b = F(1, 100), F(99, 100), F(101, 100)
    chord = (a*a - (b-a)**2) / (b*b)
    dot_upper = 1 - chord / 2
    assert chord == F(97, 101)
    assert dot_upper == F(105, 202)
    assert dot_upper < F(209, 400)
    assert F(209, 400) - dot_upper == F(109, 40400)
    assert a*a > F(3, 4) and a*a > F(1, 2)
    assert b < F(3, 2)
    # Exact negative-interaction occupancy bound remains valid for b<=1.01.
    K = F(343) + 64*(F(24, 3*3**3) + F(2, 5*3**5))
    assert K == F(439913, 1215) < 363
    assert 800 - 2*K > 1 and 800 - K > 1

    gram_cases = defaultdict(Counter)
    for p, q, r in product((-1, 0, 1), repeat=3):
        g = [[2, p, q], [p, 2, r], [q, r, 2]]
        d = determinant(g)
        assert d == 8 - 2*(p*p + q*q + r*r) + 2*p*q*r
        if d <= 0:
            continue
        inv = inverse(g)
        candidates = [k for k in product(range(-2, 3), repeat=3)
                      if sum(F(k[i])*inv[i][j]*k[j]
                             for i in range(3) for j in range(3)) == 2]
        gram_cases[int(d)][len(candidates)] += 1
    assert dict(gram_cases) == {4: Counter({12: 16}),
                                6: Counter({8: 6}),
                                8: Counter({6: 1})}

    roots = [v for v in product((-1, 0, 1), repeat=3) if dot(v, v) == 2]
    assert len(roots) == 12
    assert all(sum(v) % 2 == 0 for v in roots)
    assert {dot(u, v) for u, v in combinations(roots, 2)} == {-2, -1, 0, 1}
    for v in roots:
        common = [u for u in roots if dot(sub(u, v), sub(u, v)) == 2]
        assert len(common) == 4
        assert any(abs(determinant([tuple(-x for x in v), sub(u, v), sub(t, v)])) == 2
                   for u, t in combinations(common, 2))
    assert abs(determinant([(-1, -1, 0), (0, -1, 1), (-1, 0, 1)])) == 2

    # HCP has primitive cell vectors (1,0,0), (1/2,sqrt(3)/2,0),
    # (0,0,sqrt(8/3)); its second basis point is
    # (1/2,sqrt(3)/6,sqrt(2/3)). The squared norms below are rational.
    # Exhaustiveness: r<=21/10 implies |2k+s|<=2, |3j+s|<=7,
    # |2i+j+s|<=4, so |i|,|j|,|k|<=4.
    shells = Counter()
    for i, j, k, s in product(range(-4, 5), range(-4, 5), range(-4, 5), (0, 1)):
        squared = F(2*i+j+s, 2)**2 + F(3*j+s, 1)**2/F(12) + F(2, 3)*(2*k+s)**2
        if 0 < squared <= F(441, 100):
            shells[squared] += 1
    expected = {F(1): 12, F(2): 6, F(8, 3): 2,
                F(3): 18, F(11, 3): 12, F(4): 6}
    assert shells == expected
    # P_w(sqrt(s)) decreases with w on 0<w<=1/100 because sqrt(s)>1+w.
    # Thus the endpoint w=1/100 gives a uniform lower bound.
    endpoint_bounds = [hcp_barrier_interval(s, w) for s in (F(8, 3), F(11, 3))]
    d_lo = endpoint_bounds[0][0] + 6*endpoint_bounds[1][0]
    d_hi = endpoint_bounds[0][1] + 6*endpoint_bounds[1][1]
    assert d_lo > F(2, 25)

    result = {
        "status": "all finite exact checks passed",
        "width_endpoint": str(w),
        "direction_dot_upper": str(dot_upper),
        "cited_spherical_code_threshold": "209/400",
        "threshold_margin": "109/40400",
        "negative_interaction_K_upper": str(K),
        "gram_cases": {str(d): dict(c) for d, c in sorted(gram_cases.items())},
        "hcp_shell_counts": {str(k): v for k, v in sorted(shells.items())},
        "hcp_defect_uniform_rational_lower_bound": "2/25",
        "hcp_defect_at_width_1_over_100_decimal_bracket_for_display": [float(d_lo), float(d_hi)],
        "hcp_defect_at_width_1_over_100_exact_bracket": [str(d_lo), str(d_hi)],
        "unchecked": ["cited spherical-code theorem", "compactness and quantifier elimination",
                      "smooth tail construction", "existence and thermodynamic-limit proof",
                      "novelty and physical relevance"]
    }
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
