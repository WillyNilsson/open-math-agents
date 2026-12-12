#!/usr/bin/env python3
"""Exact support for the written controlled-cutoff crossover theorem.

No numerical spectral gap or numerical asymptotic fit is used. Universal
isolation, finite influence, conditional energy and logarithmic squeezing
are proved in the accompanying notes; finite checks do not replace them.
"""
from fractions import Fraction as Q
from math import comb
from pathlib import Path
import json

import sympy as sp


def prune(occupied, cutoff):
    marks = set(occupied)
    for level in range(1, cutoff + 1):
        marks = {x for x in marks if x - level not in marks}
    return marks


def prune_integer(bits, cutoff):
    for level in range(1, cutoff + 1):
        bits &= ~(bits << level)
    return bits


def encode(occupied, origin):
    return sum(1 << (x - origin) for x in occupied)


def certificate(occupied, cutoff):
    minimum = cutoff.bit_length() + 1
    left, right = -1, 0
    selected = [-1]
    for j in range(1, minimum):
        span = right - left
        assert span <= 2 ** (j - 1) <= cutoff
        candidates = sorted(x for x in occupied
                            if left - span <= x < left or right < x <= right + span)
        assert candidates
        x = candidates[0]
        assert x not in selected and x != 0
        selected.append(x)
        left, right = min(left, x), max(right, x)
        assert right - left <= 2 * span
    return tuple(selected)


def certificate_enumeration():
    c = sp.symbols('c')
    records = []
    for s in range(1, 4):
        R = s * (s + 1) // 2
        m = s.bit_length() + 1
        free = [x for x in range(-R, R + 1) if x not in (-1, 0)]
        histogram = [0] * (len(free) + 1)
        certificates = set()
        for word in range(1 << len(free)):
            old = {-1} | {x for j, x in enumerate(free) if word & (1 << j)}
            new = old | {0}
            a, b = prune(old, s), prune(new, s)
            assert encode(a, -R) == prune_integer(encode(old, -R), s)
            assert encode(b, -R) == prune_integer(encode(new, -R), s)
            if a != b:
                path = certificate(old, s)
                assert len(path) == len(set(path)) == m
                assert set(path) <= old
                certificates.add(path)
                histogram[word.bit_count()] += 1
        cap = 2 ** (m * (m - 1) // 2)
        assert len(certificates) <= cap
        probability = sp.expand(c * (1 - c) * sum(
            histogram[k] * c ** k * (1 - c) ** (len(free) - k)
            for k in range(len(histogram))))
        excess = sp.Poly(sp.cancel((cap * c ** m - probability) / c ** m), c)
        degree = excess.degree()
        powers = [Q(excess.nth(k)) / 4 ** k for k in range(degree + 1)]
        bernstein = [sum(powers[k] * Q(comb(j, k), comb(degree, k))
                         for k in range(j + 1)) for j in range(degree + 1)]
        assert min(bernstein) >= 0
        records.append({'cutoff': s, 'windows': 1 << len(free),
                        'pivotal_windows': sum(histogram),
                        'selected_certificate_count': len(certificates),
                        'universal_certificate_cap': cap,
                        'probability_polynomial': str(sp.factor(probability)),
                        'excess_bernstein_min': str(min(bernstein))})
    return records


def certificate_span_counts():
    """Independent exact enumeration of all left/right geometric choices.

    From span l, either side and each distance 1..l are allowed. A range
    accumulation counts the full tree without listing exponentially many
    individual paths. The actual pivotal certificate is only a subset.
    """
    counts = [0, 1]
    rows = []
    for selected in range(1, 17):
        total = sum(counts)
        cap = 2 ** (selected * (selected - 1) // 2)
        assert total <= cap
        assert len(counts) - 1 == 2 ** (selected - 1)
        rows.append({'selected_seeds': selected, 'geometric_paths': total,
                     'universal_cap': cap, 'maximum_span': len(counts) - 1})
        if selected == 16:
            break
        differences = [0] * (2 * (len(counts) - 1) + 2)
        for span, count in enumerate(counts):
            if count:
                differences[span + 1] += 2 * count
                differences[2 * span + 1] -= 2 * count
        running, updated = 0, []
        for value in differences[:-1]:
            running += value
            updated.append(running)
        assert all(value >= 0 for value in updated)
        counts = updated
    return rows


def square_affine_geometric(a, b, success):
    return a * a + 2 * a * b / success + b * b * (2 - success) / success ** 2


def uniform_constant_checks():
    assert 4 + Q(16, 3) + Q(32, 9) == Q(116, 9) < 13
    assert Q(1, 16) + Q(4, 3) + Q(128, 9) == Q(2249, 144) < 16
    assert 9 + 8 + Q(32, 9) == Q(185, 9) < 21
    assert Q(1, 4) + Q(8, 3) + Q(128, 9) == Q(617, 36) < 18
    assert Q(4, 3) * (2 + Q(1, 6)) == Q(26, 9) < 3
    assert Q(16, 9) * (Q(1, 16) + Q(1, 192)) == Q(13, 108)
    assert Q(3, 4) * (1 - Q(13, 108)) == Q(95, 144) > Q(1, 2)
    assert 4 * 13 * 16 == 832
    assert 9 * 21 * 18 == 3402
    assert 9 + 216 + Q(3, 16) < 226
    assert 3402 + 226 == 3628 < 4000
    assert 9 * 4 * 18 == 648 < 4000
    assert Q(16 * 832, 4 ** 8) * 2 == Q(13, 32)
    assert Q(16 * 4000, 4 ** 10) == Q(125, 2048) < 1
    assert Q(13, 32) < 1
    rho = Q(3, 4)
    assert Q(8, 3) / rho ** 3 + Q(1, 6) / rho ** 2 == Q(536, 81)
    assert 4 * Q(536, 81) < 27
    assert Q(217, 64) < 4
    tested = []
    for s in list(range(1, 17)) + [32, 64, 128, 256]:
        R, b = s * (s + 1) // 2, s + 1
        for divisor in [4, 8, 16]:
            c = Q(1, divisor * s)
            q = 1 - c
            success = q ** s
            assert success >= 1 - s * c >= rho
            assert square_affine_geometric(2 * R, s, success) <= 13 * s ** 4
            assert c ** 2 * square_affine_geometric(R, b, c * success) <= 16 * s ** 2
            assert square_affine_geometric(2 * R + 1, s, success) <= 21 * s ** 4
            assert c ** 2 * square_affine_geometric(R + 1, b, c * success) <= 18 * s ** 2
            assert (2 + 2 * c ** 2 * R / q) / success <= 3
            finite_threshold = 27 * b ** 3 + R
            assert finite_threshold <= 217 * s ** 3
            tested.append({'cutoff': s, 'c': str(c)})
    x = sp.symbols('x', nonnegative=True)
    s = x + 1
    R = s * (s + 1) / 2
    threshold_difference = sp.Poly(sp.expand(217 * s ** 3 - (27 * (s + 1) ** 3 + R)), x)
    assert all(value >= 0 for value in threshold_difference.all_coeffs())
    return {'universal_rational_arithmetic': 'PASS',
            'threshold_difference_at_s_equals_one_plus_x': str(threshold_difference.as_expr()),
            'exact_geometric_moment_cases': tested}


def dyadic_algebra():
    m, delta, logtwo = sp.symbols('m delta logtwo', real=True)
    ell = (m + delta) * logtwo
    log_W = -m * ell + logtwo * m * (m - 1) / 2
    target = -ell ** 2 / (2 * logtwo) - ell / 2 + logtwo * delta * (delta + 1) / 2
    assert sp.cancel(log_W - target) == 0
    # 2-delta-delta^2 has these degree-two Bernstein coefficients on [0,1].
    remainder_bernstein = [Q(2), Q(3, 2), Q(0)]
    assert all(v >= 0 for v in remainder_bernstein)
    reconstructed = (remainder_bernstein[0] * (1 - delta) ** 2
                     + 2 * remainder_bernstein[1] * delta * (1 - delta)
                     + remainder_bernstein[2] * delta ** 2)
    assert sp.expand(reconstructed - (2 - delta - delta ** 2)) == 0
    rows = []
    for n in range(2, 65):
        c = Q(1, 2 ** n)
        s = 2 ** (n - 2)
        assert s * c == Q(1, 4)
        assert s.bit_length() + 1 == n
        W = 2 ** (n * (n - 1) // 2) * c ** n
        assert W == Q(1, 2 ** (n * (n + 1) // 2))
        assert 27 * (s + 1) ** 3 + s * (s + 1) // 2 <= 217 * s ** 3
        assert 217 * s ** 3 < 4 / c ** 3
        rows.append({'density_exponent': n, 'cutoff': s,
                     'certificate_probability_base_two_exponent': -n * (n + 1) // 2})
    return {'logarithmic_identity': 'PASS',
            'fractional_dyadic_remainder_bernstein': list(map(str, remainder_bernstein)),
            'dyadic_density_checks': rows}


def main():
    result = {
        'status': 'PASS',
        'scope': 'Exact supporting checks for a written universal theorem; no numerical asymptotic fit or Lean claim.',
        'local_certificate_enumeration': certificate_enumeration(),
        'geometric_certificate_counting': certificate_span_counts(),
        'uniform_constants': uniform_constant_checks(),
        'dyadic_optimization': dyadic_algebra(),
    }
    output = Path(__file__).with_name('growing_cutoff_results.json')
    output.write_text(json.dumps(result, indent=2) + '\n')
    print(json.dumps({
        'status': result['status'],
        'complete_local_windows': sum(row['windows'] for row in result['local_certificate_enumeration']),
        'certificate_growth_depths': len(result['geometric_certificate_counting']),
        'exact_geometric_moment_cases': len(result['uniform_constants']['exact_geometric_moment_cases']),
        'dyadic_density_checks': len(result['dyadic_optimization']['dyadic_density_checks']),
        'output': str(output),
    }, indent=2))


if __name__ == '__main__':
    main()
