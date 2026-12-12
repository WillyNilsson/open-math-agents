#!/usr/bin/env python3
"""Exact support for the factorial protected-marker crossover proof.

The universal box-volume argument, finite variational estimates, intrinsic
comparison, and logarithmic squeezing are proved in the written notes.
This program provides independent finite combinatorial checks and exact
arithmetic identities. It is not a Lean proof or a numerical asymptotic fit.
"""

from fractions import Fraction
from itertools import product
from math import comb, factorial
from pathlib import Path
import json

import sympy as sp


def prune(occupied, cutoff):
    marks = set(occupied)
    for level in range(1, cutoff + 1):
        marks = {x for x in marks if x - level not in marks}
    return marks


def pivotal_certificate(occupied, cutoff):
    """Use the already proved interval-growth extraction rule."""
    minimum = cutoff.bit_length() + 1
    left, right = -1, 0
    selected, spans, sides = [-1], [], []
    for j in range(1, minimum):
        span = right - left
        assert span <= 2 ** (j - 1) <= cutoff
        candidates = sorted(x for x in occupied if
                            left - span <= x < left or
                            right < x <= right + span)
        assert candidates
        x = candidates[0]
        assert x not in selected and x != 0
        selected.append(x)
        sides.append('L' if x < left else 'R')
        left, right = min(left, x), max(right, x)
        assert span + 1 <= right - left <= 2 * span
        spans.append(right - left)
    return tuple(selected), tuple(spans), tuple(sides)


def reconstruct_certificate(spans, sides):
    left, right = -1, 0
    selected = [-1]
    for span, side in zip(spans, sides):
        old_span = right - left
        distance = span - old_span
        assert 1 <= distance <= old_span
        if side == 'L':
            left -= distance
            selected.append(left)
        else:
            assert side == 'R'
            right += distance
            selected.append(right)
        assert right - left == span
    assert 0 not in selected
    assert len(set(selected)) == len(selected)
    return tuple(selected)


def all_span_tuples(depth):
    sequences = [()]
    for _ in range(depth):
        sequences = [seq + (new_span,)
                     for seq in sequences
                     for new_span in range((seq[-1] if seq else 1) + 1,
                                           2 * (seq[-1] if seq else 1) + 1)]
    return sequences


def exact_box_embedding():
    """Every box in the complete span trees through seven recruitments.

    Scale every coordinate by 2**k, so all interval endpoints and the
    coordinate translation become integers. Half-open upper bounds make
    lower[j] >= upper[j+1] sufficient for strict ordered containment.
    """
    rows = []
    for k in range(1, 8):
        sequences = all_span_tuples(k)
        denominator = 2 ** k
        lower_corners = set()
        decoded = set()
        for seq in sequences:
            lower, upper = [], []
            for j, span in enumerate(seq, start=1):
                width = 2 ** (k - j)
                shift = width - 1
                lo = span * width + shift
                hi = lo + width
                lower.append(lo)
                upper.append(hi)
                assert (lo - shift) % width == 0
                assert (lo - shift) // width == span
            assert lower[-1] > 0
            assert all(lower[j] >= upper[j + 1] for j in range(k - 1))
            assert upper[0] <= 2 * denominator - 1 < 2 * denominator
            lower_corners.add(tuple(lower))
            decoded.add(tuple((lower[j] - (2 ** (k - j - 1) - 1))
                              // 2 ** (k - j - 1) for j in range(k)))
        assert len(lower_corners) == len(sequences)
        assert decoded == set(sequences)
        # Exact necessary volume inequality for the complete box family.
        simplex_cap = Fraction(2 ** (k + k * (k + 1) // 2), factorial(k))
        tighter_cap = (Fraction(2 * denominator - 1, denominator) ** k
                       * 2 ** (k * (k + 1) // 2) / factorial(k))
        assert len(sequences) <= tighter_cap <= simplex_cap
        rows.append({'recruitments': k, 'span_sequences': len(sequences),
                     'distinct_translated_boxes': len(lower_corners),
                     'simplex_span_cap': str(simplex_cap),
                     'tighter_simplex_span_cap': str(tighter_cap)})
    return rows


def exact_orientation_injection():
    rows = []
    for k in range(0, 6):
        sequences = all_span_tuples(k)
        certificates = set()
        for seq in sequences:
            for sides in product(('L', 'R'), repeat=k):
                path = reconstruct_certificate(seq, sides)
                left, right = -1, 0
                decoded_spans, decoded_sides = [], []
                for position in path[1:]:
                    decoded_sides.append('L' if position < left else 'R')
                    left, right = min(left, position), max(right, position)
                    decoded_spans.append(right - left)
                assert tuple(decoded_spans) == seq
                assert tuple(decoded_sides) == sides
                certificates.add(path)
        expected = len(sequences) * 2 ** k
        assert len(certificates) == expected
        rows.append({'recruitments': k, 'span_sequences': len(sequences),
                     'distinct_oriented_certificates': expected})
    return rows


def exact_geometric_counts():
    """Count entire left/right growth trees independently by range sums.

    From old span l, every new span l+1,...,2l has two orientations.
    No path is discarded based on pruning or a selected-certificate rule.
    """
    counts = [0, 1]
    rows = []
    for selected in range(1, 22):
        k = selected - 1
        total = sum(counts)
        old_cap = 2 ** (k * (k + 1) // 2)
        new_cap = Fraction(4 ** k * old_cap, factorial(k))
        assert total <= old_cap
        assert total <= new_cap
        assert total % 2 ** k == 0
        assert len(counts) - 1 == 2 ** k
        # The box proof actually gives this slightly smaller interval.
        width = Fraction(2) - Fraction(1, 2 ** k)
        tighter_cap = (2 * width) ** k * Fraction(old_cap, factorial(k))
        assert total <= tighter_cap <= new_cap
        rows.append({'selected_seeds': selected, 'recruitments': k,
                     'geometric_paths': total, 'maximum_span': 2 ** k,
                     'old_certificate_cap': old_cap,
                     'factorial_certificate_cap': str(new_cap),
                     'tighter_factorial_cap': str(tighter_cap),
                     'old_cap_divided_by_factorial_cap':
                         str(Fraction(factorial(k), 4 ** k))})
        if selected == 21:
            break
        differences = [0] * (2 * (len(counts) - 1) + 2)
        for span, count in enumerate(counts):
            if count:
                differences[span + 1] += 2 * count
                differences[2 * span + 1] -= 2 * count
        running, updated = 0, []
        for difference in differences[:-1]:
            running += difference
            updated.append(running)
        assert all(value >= 0 for value in updated)
        counts = updated
    return rows


def local_pivotal_checks():
    c = sp.symbols('c')
    rows = []
    for cutoff in range(1, 4):
        radius = cutoff * (cutoff + 1) // 2
        minimum = cutoff.bit_length() + 1
        k = minimum - 1
        free = [x for x in range(-radius, radius + 1) if x not in (-1, 0)]
        histogram = [0] * (len(free) + 1)
        certificates = set()
        for word in range(1 << len(free)):
            old = {-1} | {x for j, x in enumerate(free) if word & (1 << j)}
            new = old | {0}
            if prune(old, cutoff) != prune(new, cutoff):
                path, spans, sides = pivotal_certificate(old, cutoff)
                assert len(path) == minimum
                assert set(path) <= old
                assert path == reconstruct_certificate(spans, sides)
                certificates.add(path)
                histogram[word.bit_count()] += 1
        old_cap = 2 ** (minimum * (minimum - 1) // 2)
        factorial_cap = Fraction(4 ** k * old_cap, factorial(k))
        cap = min(Fraction(old_cap), factorial_cap)
        assert len(certificates) <= cap
        probability = sp.expand(c * (1 - c) * sum(
            histogram[j] * c ** j * (1 - c) ** (len(free) - j)
            for j in range(len(histogram))))
        excess = sp.Poly(sp.cancel((sp.Rational(cap.numerator, cap.denominator)
                                   * c ** minimum - probability)
                                  / c ** minimum), c)
        degree = excess.degree()
        powers = [Fraction(excess.nth(j)) / 4 ** j for j in range(degree + 1)]
        bernstein = [sum(powers[j] * Fraction(comb(i, j), comb(degree, j))
                         for j in range(i + 1)) for i in range(degree + 1)]
        assert min(bernstein) >= 0
        rows.append({'cutoff': cutoff, 'complete_windows': 1 << len(free),
                     'pivotal_windows': sum(histogram),
                     'selected_certificate_count': len(certificates),
                     'minimum_seeds': minimum,
                     'factorial_certificate_cap': str(factorial_cap),
                     'combined_old_and_factorial_cap': str(cap),
                     'exact_pivotal_probability': str(sp.factor(probability)),
                     'excess_bernstein_min_on_c_0_to_1_over_4':
                         str(min(bernstein))})
    return rows


def parameter_and_constant_checks():
    birth = Fraction(16 * 832, 4 ** 9)
    exchange = Fraction(16 * 4000, 4 ** 10)
    assert birth == Fraction(13, 256) < 1
    assert exchange == Fraction(125, 2048) < 1
    assert Fraction(217, 64) < 4
    x = sp.symbols('x', nonnegative=True)
    cutoff = x + 1
    radius = cutoff * (cutoff + 1) / 2
    threshold_remainder = sp.Poly(sp.expand(
        217 * cutoff ** 3 - 27 * (cutoff + 1) ** 3 - radius), x)
    assert all(value >= 0 for value in threshold_remainder.all_coeffs())
    rows = []
    for m in range(2, 65):
        s = 2 ** (m - 2)
        for dyadic_fraction in [Fraction(1), Fraction(3, 4), Fraction(5, 8),
                               Fraction(9, 16), Fraction(17, 32)]:
            c = dyadic_fraction / 2 ** m
            assert Fraction(1, 2) < c * 2 ** m <= 1
            assert s.bit_length() + 1 == m
            assert s * c <= Fraction(1, 4)
            qscale = Fraction(2 ** (m * (m - 1) // 2), factorial(m - 1)) * c ** m
            pivotal_bound = 4 ** (m - 1) * qscale
            assert 0 < qscale <= Fraction(1, 8)
            assert pivotal_bound <= qscale / (4 * c ** 2)
            assert 16 * 832 * s ** 8 * pivotal_bound * c ** 10 <= birth * qscale
            assert 16 * 4000 * s ** 10 * c ** 10 <= exchange
            target_size = 4 / c ** 4
            n = -(-target_size.numerator // target_size.denominator)
            threshold = 27 * (s + 1) ** 3 + s * (s + 1) // 2
            assert threshold <= 217 * s ** 3 < 4 / c ** 3 <= n * c
            assert Fraction(n, 1 + (n - 1) * c) >= 1 / (2 * c)
            if dyadic_fraction == 1:
                assert qscale == Fraction(1, factorial(m - 1)
                                          * 2 ** (m * (m + 1) // 2))
            rows.append({'m': m, 'normalized_dyadic_fraction': str(dyadic_fraction),
                         'c': str(c), 'cutoff': s,
                         'minimum_admissible_size': n})
    m, theta, a = sp.symbols('m theta a', real=True)
    ell = (m + theta) * a
    energetic_log = m * ell - a * m * (m - 1) / 2
    identity_rhs = ell ** 2 / (2 * a) + ell / 2 - a * theta * (theta + 1) / 2
    assert sp.cancel(energetic_log - identity_rhs) == 0
    return {'birth_coefficient': str(birth),
            'exchange_coefficient': str(exchange),
            'finite_threshold_polynomial_at_s_1_plus_x':
                str(threshold_remainder.as_expr()),
            'universal_dyadic_logarithmic_identity': 'PASS',
            'rational_dyadic_parameter_cases': rows}


def main():
    result = {
        'status': 'PASS',
        'scope': ('Exact supporting checks for a written universal theorem. '
                  'The universal simplex-volume, probabilistic, variational, '
                  'and logarithmic proofs are in the accompanying notes; '
                  'no full Lean certification or numerical fit is claimed.'),
        'complete_short_span_box_checks': exact_box_embedding(),
        'complete_short_orientation_injections': exact_orientation_injection(),
        'independent_exact_geometric_tree_counts': exact_geometric_counts(),
        'complete_local_pivotal_window_checks': local_pivotal_checks(),
        'exact_parameter_and_constant_checks': parameter_and_constant_checks(),
    }
    output = Path(__file__).with_name('factorial_crossover_results.json')
    output.write_text(json.dumps(result, indent=2) + '\n')
    print(json.dumps({
        'status': result['status'],
        'complete_span_boxes': sum(row['span_sequences'] for row in
                                   result['complete_short_span_box_checks']),
        'oriented_certificates_reconstructed': sum(
            row['distinct_oriented_certificates'] for row in
            result['complete_short_orientation_injections']),
        'exact_geometric_tree_depths': len(result['independent_exact_geometric_tree_counts']),
        'complete_local_windows': sum(row['complete_windows'] for row in
                                     result['complete_local_pivotal_window_checks']),
        'rational_dyadic_parameter_cases': len(result['exact_parameter_and_constant_checks']
                                               ['rational_dyadic_parameter_cases']),
        'output': str(output),
    }, indent=2))


if __name__ == '__main__':
    main()
