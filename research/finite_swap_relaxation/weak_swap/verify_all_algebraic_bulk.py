#!/usr/bin/env python3
"""Exact cross-checks for the written arbitrary-cutoff marker theorem.

The proof of the unbounded hierarchy is the isolation/growth argument in
ALL_ALGEBRAIC_BULK_CROSSOVER.md. These finite checks are not a substitute
for that proof, nor are they Lean certificates.
"""
from fractions import Fraction
from itertools import combinations
from math import comb
from pathlib import Path
import json

import sympy as sp


def prune_set(occupied, cutoff):
    retained = set(occupied)
    for level in range(1, cutoff + 1):
        retained = {x for x in retained if x - level not in retained}
    return retained


def prune_bits(bits, cutoff):
    for level in range(1, cutoff + 1):
        bits &= ~(bits << level)
    return bits


def encode(occupied, origin):
    return sum(1 << (x - origin) for x in occupied)


def isolation_checks():
    """All interior words and six independent exterior bits, spans 1..6."""
    totals = []
    for span in range(1, 7):
        checks = 0
        a, b = 0, span
        exterior = list(range(-span - 3, -span))
        exterior += list(range(b + span + 1, b + span + 4))
        for birth in range(1, span + 1):
            fixed = {a, birth - 1}
            free = [x for x in range(a + 1, b + 1)
                    if x not in fixed and x != birth] + exterior
            for word in range(1 << len(free)):
                old = fixed | {x for j, x in enumerate(free)
                               if word & (1 << j)}
                new = old | {birth}
                old_out, new_out = prune_set(old, span), prune_set(new, span)
                assert old_out == new_out
                assert a in old_out
                assert not (old_out & set(range(a + 1, b + 1)))
                origin = min(old)
                assert encode(old_out, origin) == prune_bits(encode(old, origin), span)
                assert encode(new_out, origin) == prune_bits(encode(new, origin), span)
                checks += 1
        totals.append({'span': span, 'source_pairs': checks})
    return totals


def sparse_seed_screens():
    """Exhaust every full causal-window source below threshold, s=1..8."""
    records = []
    for cutoff in range(1, 9):
        radius = cutoff * (cutoff + 1) // 2
        minimum = cutoff.bit_length() + 1
        free = [x for x in range(-radius, radius + 1) if x not in (-1, 0)]
        by_free_count = []
        for count in range(minimum - 1):
            checked = 0
            for selected in combinations(free, count):
                old = {-1, *selected}
                new = old | {0}
                old_bits, new_bits = encode(old, -radius), encode(new, -radius)
                bit_old = prune_bits(old_bits, cutoff)
                bit_new = prune_bits(new_bits, cutoff)
                set_old, set_new = prune_set(old, cutoff), prune_set(new, cutoff)
                assert bit_old == encode(set_old, -radius)
                assert bit_new == encode(set_new, -radius)
                assert bit_old == bit_new
                checked += 1
            assert checked == comb(len(free), count)
            by_free_count.append(checked)
        records.append({
            'cutoff': cutoff,
            'radius': radius,
            'minimum_existing_seeds': minimum,
            'checked_by_free_excitation_count': by_free_count,
            'total_nonpivotal_windows': sum(by_free_count),
        })
    return records


def grow_certificate(old, cutoff):
    """Construct the selected seeds from the theorem, with exact assertions."""
    assert -1 in old and 0 not in old
    assert prune_set(old, cutoff) != prune_set(old | {0}, cutoff)
    target = cutoff.bit_length() + 1
    left, right = -1, 0
    selected = [-1]
    intervals = [[left, right]]
    while len(selected) < target:
        span = right - left
        assert span <= 2 ** (len(selected) - 1) <= cutoff
        candidates = sorted(x for x in old
                            if left - span <= x < left or right < x <= right + span)
        assert candidates
        x = candidates[0]
        assert x not in selected
        selected.append(x)
        left, right = min(left, x), max(right, x)
        assert right - left <= 2 * span
        assert left in old
        intervals.append([left, right])
    return {'selected': selected, 'intervals': intervals}


def sharpness_checks():
    results = []
    for seeds in range(2, 13):
        old = {-1} | {2 ** j - 1 for j in range(1, seeds)}
        new = old | {0}
        low, high = 2 ** (seeds - 2), 2 ** (seeds - 1) - 1
        for cutoff in sorted({low, high}):
            old_out, new_out = prune_set(old, cutoff), prune_set(new, cutoff)
            assert old_out ^ new_out == {high}
            assert old_out & new_out == {-1}
            assert old_out | new_out == {-1, high}
            assert prune_bits(encode(old, -1), cutoff) == encode(old_out, -1)
            assert prune_bits(encode(new, -1), cutoff) == encode(new_out, -1)
            assert cutoff.bit_length() + 1 == seeds
            certificate = grow_certificate(old, cutoff)
            results.append({'seeds': seeds, 'cutoff': cutoff,
                            'changed_marker': high, **certificate})
        assert prune_set(old, high + 1) == prune_set(new, high + 1) == {-1}
    return results


def exact_renewal_word_checks():
    """Compare formal-PGF coefficients with independent finite-word events."""
    c = sp.symbols('c')
    maximum = 12
    coefficients = [sp.Integer(0)] + [sp.expand(c * (1 - c) ** (n - 1))
                                    for n in range(1, maximum + 1)]
    results = []
    for level in range(1, maximum + 1):
        r = sp.expand(coefficients[level])
        histogram = [0] * (level + 1)
        for word in range(1 << level):
            occupied = {0} | {x + 1 for x in range(level) if word & (1 << x)}
            if level in prune_set(occupied, level - 1):
                assert word & (1 << (level - 1))
                histogram[word.bit_count()] += 1
        event_probability = sp.expand(sum(histogram[k] * c ** k * (1 - c) ** (level - k)
                                          for k in range(level + 1)))
        assert sp.expand(r - event_probability) == 0
        assert sp.Poly(r, c).degree() <= level
        assert r.subs(c, 0) == 0
        assert sp.diff(r, c).subs(c, 0) == 1
        bernstein = [Fraction(histogram[k], comb(level, k)) for k in range(level + 1)]
        derivative_bernstein = [level * (bernstein[k + 1] - bernstein[k])
                               for k in range(level)]
        assert all(Fraction(0) <= v <= 1 for v in bernstein)
        assert all(-level <= v <= level for v in derivative_bernstein)
        results.append({
            'level': level,
            'future_words': 1 << level,
            'r_polynomial': str(sp.factor(r)),
            'event_histogram': histogram,
            'derivative_bernstein_min': str(min(derivative_bernstein)),
            'derivative_bernstein_max': str(max(derivative_bernstein)),
        })
        # If H=(G-r*z^level)/(1-r*z^level), then
        # H_n=G_n-r*[n=level]+r*H_(n-level), with H_0=0.
        updated = []
        for n in range(maximum + 1):
            term = coefficients[n] - (r if n == level else 0)
            if n >= level:
                term += r * updated[n - level]
            updated.append(sp.expand(term))
        assert all(updated[n] == 0 for n in range(level + 1))
        coefficients = updated
    return results


def affine_geometric_second(alpha, beta, success):
    return alpha ** 2 + 2 * alpha * beta / success + beta ** 2 * (2 - success) / success ** 2


def exact_constants():
    records = []
    for s in range(1, 17):
        R = s * (s + 1) // 2
        m = s.bit_length() + 1
        S = s * (s + 1) * (2 * s + 1) // 6
        delta = Fraction(1, 4 * S)
        rho = Fraction(3, 4) ** s
        b, a, w = s + 1, R + 1, 2 * R + 1
        M = 2 * ((s + 1) // 2)
        J = comb(2 * R - 1, m - 1)
        assert all(v >= 0 for v in [4 * R * s - s ** 2, 2 * R * b - b ** 2,
                                    2 * a * b - b ** 2, 2 * w * s - s ** 2])
        CU = 4 * R ** 2 + Fraction(4 * R * s - s ** 2, 1) / rho + Fraction(2 * s ** 2, 1) / rho ** 2
        CV = Fraction(R ** 2, 16) + Fraction(2 * R * b - b ** 2, 4) / rho + Fraction(2 * b ** 2, 1) / rho ** 2
        CT = Fraction(a ** 2, 16) + Fraction(2 * a * b - b ** 2, 4) / rho + Fraction(2 * b ** 2, 1) / rho ** 2
        CUA = w ** 2 + Fraction(2 * w * s - s ** 2, 1) / rho + Fraction(2 * s ** 2, 1) / rho ** 2
        CD = Fraction(4, 3) ** s * (2 + Fraction(R, 6))
        A = M ** 2 * J * CU * CV
        B = (R + 2) ** 2 * CUA * CT + 3 * CD + 3 * (1 + R ** 2) ** 2 * CT + Fraction(3, 16)
        C = max(Fraction(1), 4 * (A + B), delta ** (-m - 1))
        c = Fraction(1, 4)
        assert affine_geometric_second(2 * R, s, rho) == CU
        assert c ** 2 * affine_geometric_second(R, b, c * rho) == CV
        assert c ** 2 * affine_geometric_second(a, b, c * rho) == CT
        assert affine_geometric_second(w, s, rho) == CUA
        assert Fraction(16, 9) * S * delta ** 2 <= Fraction(1, 9)
        assert Fraction(8, 9) * Fraction(3, 4) == Fraction(2, 3)
        for density in [Fraction(1, 8), Fraction(1, 32), delta, delta / 2]:
            success = (1 - density) ** s
            assert affine_geometric_second(2 * R, s, success) <= CU
            assert density ** 2 * affine_geometric_second(R, b, density * success) <= CV
            assert density ** 2 * affine_geometric_second(a, b, density * success) <= CT
            assert affine_geometric_second(w, s, success) <= CUA
            palm_bound = ((2 + 2 * density ** 2 * R / (1 - density))
                          / (1 - density) ** s)
            assert palm_bound <= CD
        records.append({
            'cutoff': s, 'radius': R, 'seed_exponent': m,
            'delta': str(delta), 'union_constant': J, 'maximum_birth_edits': M,
            'A': str(A), 'B': str(B), 'C': str(C),
        })
    return records


def main():
    results = {
        'status': 'PASS',
        'scope': 'Exact finite cross-checks for the separately written all-cutoff proof; not Lean.',
        'isolation_checks': isolation_checks(),
        'below_threshold_screens': sparse_seed_screens(),
        'sharpness_checks': sharpness_checks(),
        'renewal_word_checks': exact_renewal_word_checks(),
        'constant_checks': exact_constants(),
    }
    output = Path(__file__).with_name('all_algebraic_bulk_results.json')
    output.write_text(json.dumps(results, indent=2) + '\n')
    print(json.dumps({
        'status': results['status'],
        'isolation_pairs': sum(r['source_pairs'] for r in results['isolation_checks']),
        'below_threshold_windows': sum(r['total_nonpivotal_windows'] for r in results['below_threshold_screens']),
        'sharpness_cases': len(results['sharpness_checks']),
        'renewal_future_words': sum(r['future_words'] for r in results['renewal_word_checks']),
        'constant_cutoffs': len(results['constant_checks']),
        'output': str(output),
    }, indent=2))


if __name__ == '__main__':
    main()
