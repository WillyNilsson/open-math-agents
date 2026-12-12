#!/usr/bin/env python3
"""Exact support for the written cutoff-four bulk witness theorem.

The pivotal lemma exhausts every 19-free-bit birth window. An independent
14-state finite-word automaton checks the renewal witness mean. The
conditional-anchor and fixed-density boundary arguments remain written
proofs; this is not a Lean certificate or a priority claim.
"""
from fractions import Fraction
from math import comb
from pathlib import Path
import json

import sympy as sp


CUTOFF = 4
RADIUS = 10
EXPECTED_HISTOGRAM = [
    0, 0, 0, 7, 92, 571, 2221, 6059, 12292, 19183,
    23493, 22822, 17652, 10845, 5247, 1967, 556, 113, 15, 1,
]
EXPECTED_EDIT_COUNTS = [0, 61792, 49960, 10640, 744]
EXPECTED_BETA = [7, -20, 31, -33, 27, -18, 10, -4, 1]


def anchors(bits, cutoff=CUTOFF):
    for level in range(1, cutoff + 1):
        bits &= ~(bits << level)
    return bits


def direct_marker(word):
    """Independent position-by-position Boolean evaluation of an 11-bit word."""
    row = [bool(word & (1 << j)) for j in range(RADIUS + 1)]
    for level in range(1, CUTOFF + 1):
        row = [value and not (row[j - level] if j >= level else False)
               for j, value in enumerate(row)]
    return int(row[-1])


def birth_window_certificate():
    i = RADIUS + 3
    candidates = [j for j in range(i - RADIUS, i + RADIUS + 1)
                  if j not in (i - 1, i)]
    assert len(candidates) == 19
    table = [direct_marker(w) for w in range(1 << (RADIUS + 1))]
    word_mask = (1 << (RADIUS + 1)) - 1
    histogram = [0] * 20
    edit_counts = [0] * 12
    bits = 1 << (i - 1)
    last_gray = 0
    for t in range(1 << 19):
        gray = t ^ (t >> 1)
        if t:
            changed = last_gray ^ gray
            bits ^= 1 << candidates[changed.bit_length() - 1]
        last_gray = gray
        new_bits = bits | (1 << i)
        delta = anchors(bits) ^ anchors(new_bits)
        # The local truth table uses the direct Boolean definition, rather
        # than the bit-parallel recurrence used to build delta.
        independent_delta = 0
        for j in range(i, i + RADIUS + 1):
            old_word = (bits >> (j - RADIUS)) & word_mask
            new_word = (new_bits >> (j - RADIUS)) & word_mask
            if table[old_word] != table[new_word]:
                independent_delta |= 1 << j
        assert independent_delta == delta
        count = delta.bit_count()
        if count:
            histogram[gray.bit_count()] += 1
            edit_counts[count] += 1
    assert histogram == EXPECTED_HISTOGRAM
    assert edit_counts[:5] == EXPECTED_EDIT_COUNTS
    assert all(value == 0 for value in edit_counts[5:])
    assert sum(histogram) == 123136

    # Conditional on eta_(i-1)=1, eta_i=0, the remaining 19 bits are iid.
    # Their pivotal probability is c^3 beta(c); multiplying by cq gives
    # P(enabled source and a marker change)=c^4 q beta(c).
    coefficients = [0] * 17
    for k in range(3, 20):
        for j in range(20 - k):
            coefficients[k - 3 + j] += (
                histogram[k] * comb(19 - k, j) * (-1) ** j
            )
    assert coefficients[:9] == EXPECTED_BETA
    assert all(value == 0 for value in coefficients[9:])
    # Convert beta(x/4) into the Bernstein basis of degree eight on [0,1].
    powers = [Fraction(value, 4 ** j) for j, value in enumerate(EXPECTED_BETA)]
    bernstein = [sum(powers[k] * Fraction(comb(j, k), comb(8, k))
                     for k in range(j + 1)) for j in range(9)]
    assert all(0 <= value <= 7 for value in bernstein)
    return {
        'windows': 1 << 19,
        'independent_truth_table_comparisons': (1 << 19) * (RADIUS + 1),
        'pivotal_windows': sum(histogram),
        'free_excitation_histogram': histogram,
        'edit_histogram': edit_counts[:5],
        'beta_power_coefficients': EXPECTED_BETA,
        'beta_on_zero_to_quarter_bernstein': [str(x) for x in bernstein],
    }


def exact_renewal_and_word_automaton():
    c, z = sp.symbols('c z')
    q, p = 1 - c, c * (1 - c)
    G = c * z / (1 - q * z)
    probabilities = []
    expected = [c, p, p, p * (1 - p)]
    for level in range(1, 5):
        probability = sp.cancel(sp.diff(G, z, level).subs(z, 0) /
                                sp.factorial(level))
        assert sp.cancel(probability - expected[level - 1]) == 0
        probabilities.append(probability)
        G = sp.cancel((G - probability * z ** level) /
                      (1 - probability * z ** level))
    f = 1 / p - 2 + 5 * p / (1 - p) + 4 * p * (1 - p) / (1 - p + p ** 2)
    first = sp.cancel(sp.diff(G, z).subs(z, 1))
    second = sp.cancel(sp.diff(G, z, 2).subs(z, 1) + first)
    assert sp.cancel(first - 1 / (p * (1 - p) ** 2 * (1 - p + p ** 2))) == 0
    assert sp.cancel((second / first - 1) / 2 - f) == 0

    # Independent finite-word automaton, with the newest bit at the low end.
    # Minimize its deterministic output behavior before using probabilities.
    mask = (1 << RADIUS) - 1
    transitions, emissions = [], []
    for state in range(1 << RADIUS):
        next_states, outputs = [], []
        for bit in (0, 1):
            word = (state << 1) | bit
            row = [bool(word & (1 << j)) for j in range(RADIUS + 1)]
            for level in range(1, CUTOFF + 1):
                row = [value and not (row[j + level]
                                     if j + level < len(row) else False)
                       for j, value in enumerate(row)]
            outputs.append(int(row[0]))
            next_states.append(word & mask)
        transitions.append(next_states)
        emissions.append(outputs)
    classes = [0] * (1 << RADIUS)
    while True:
        identifiers, refined = {}, []
        for state in range(1 << RADIUS):
            signature = tuple((emissions[state][bit],
                               classes[transitions[state][bit]])
                              for bit in (0, 1))
            if signature not in identifiers:
                identifiers[signature] = len(identifiers)
            refined.append(identifiers[signature])
        if refined == classes:
            break
        classes = refined
    count = max(classes) + 1
    assert count == 14
    Q = sp.zeros(count)
    pi = sp.zeros(1, count)
    for a in range(count):
        state = classes.index(a)
        for bit, probability in ((0, q), (1, c)):
            if emissions[state][bit] == 0:
                Q[a, classes[transitions[state][bit]]] += probability
    for state, a in enumerate(classes):
        k = state.bit_count()
        pi[a] += c ** k * q ** (RADIUS - k)
    h = (sp.eye(count) - Q).inv() * sp.ones(count, 1)
    automaton_mean = sp.cancel((pi * h)[0] - 1)
    assert sp.cancel(automaton_mean - f) == 0
    d = 1 - 2 * c
    bracket = 1 - 5 * p ** 2 / (1 - p) ** 2 - (
        4 * p ** 2 * (1 - 2 * p) / (1 - p + p ** 2) ** 2
    )
    assert sp.cancel(-p * sp.diff(f, c) - d / p * bracket) == 0
    assert Fraction(2, 3) * (1 - 9 * Fraction(3, 13) ** 2) > Fraction(1, 3)
    return {'renewal_gap_probabilities': [str(sp.factor(x)) for x in probabilities],
            'word_automaton_states': count,
            'word_automaton_mean': str(sp.factor(automaton_mean)),
            'mean_identity': 'exact rational-function equality',
            'covariance_lower_constant': '1/3'}


def constants_certificate():
    rho = Fraction(81, 256)
    birth_left = 400 + 144 / rho + 32 / rho ** 2
    swap_left = 441 + 152 / rho + 32 / rho ** 2
    birth_right_scaled = Fraction(100, 16) + Fraction(75, 4) / rho + 50 / rho ** 2
    swap_right_scaled = Fraction(121, 16) + Fraction(85, 4) / rho + 50 / rho ** 2
    gap_second_scaled = Fraction(2816, 243)
    assert birth_left < 1200 and swap_left < 1250
    assert birth_right_scaled < 600 and swap_right_scaled < 600
    assert gap_second_scaled < 12
    birth_constant = 4 ** 2 * 1200 * 600 * 7
    swap_a = 12 ** 2 * 1250 * 600
    swap_b = 3 * 12 + 3 * 101 ** 2 * 600 + Fraction(3, 16)
    assert birth_constant <= 81000000
    assert swap_a + swap_b <= 130000000
    assert 9 * (81000000 + 130000000) < 2000000000
    return {
        'birth_left_second_moment_bound': str(birth_left),
        'swap_left_second_moment_bound': str(swap_left),
        'birth_right_second_moment_times_c_squared_bound': str(birth_right_scaled),
        'swap_right_second_moment_times_c_squared_bound': str(swap_right_scaled),
        'retained_gap_second_moment_times_c_squared_bound': str(gap_second_scaled),
        'computed_birth_constant': birth_constant,
        'computed_swap_constant': str(swap_a + swap_b),
        'rounded_birth_energy_constant': 81000000,
        'rounded_swap_energy_constant': 130000000,
        'rounded_matching_constant': 2000000000,
    }


def locations(bits):
    out = []
    while bits:
        bit = bits & -bits
        out.append(bit.bit_length() - 1)
        bits ^= bit
    return out


def triangular_value(marks, N):
    points = locations(marks) + [N + 1]
    return sum((b - a) * (b - a - 1) // 2
               for a, b in zip(points, points[1:]))


def finite_swap_geometry():
    a_cases = b_cases = 0
    for N in range(2, 15):
        for word in range(1 << N):
            bits = (word << 1) | 1
            old = anchors(bits)
            old_points = locations(old) + [N + 1]
            old_value = triangular_value(old, N)
            for i in range(1, N):
                if not bits & (1 << i) or bits & (1 << (i + 1)):
                    continue
                changed = bits ^ (1 << i) ^ (1 << (i + 1))
                new = anchors(changed)
                delta_marks = old ^ new
                assert delta_marks & ((1 << i) - 1) == 0
                assert delta_marks >> (i + RADIUS + 2) == 0
                left = max(j for j in old_points if j < i)
                right = min((j for j in old_points if j > i + RADIUS + 1),
                            default=N + 1)
                T = right - i
                jump = triangular_value(new, N) - old_value
                if not old & (1 << i):
                    a_cases += 1
                    assert abs(jump) <= 12 * (i - left + 11) * T
                else:
                    b_cases += 1
                    assert new & (1 << (i + 1))
                    nxt = min(j for j in old_points if j > i)
                    moved = old ^ (1 << i) ^ (1 << (i + 1))
                    assert triangular_value(moved, N) - old_value == (
                        i - left - (nxt - i) + 1
                    )
                    assert abs(jump) <= i - left + 101 * T + 1
    return {'sizes': [2, 14], 'swap_case_a': a_cases, 'swap_case_b': b_cases}


def main():
    report = {
        'status': 'all exact Boolean, symbolic and geometric checks passed',
        'birth_boolean_certificate': birth_window_certificate(),
        'renewal_and_automaton': exact_renewal_and_word_automaton(),
        'constants': constants_certificate(),
        'finite_geometry': finite_swap_geometry(),
        'scope': ('Supports the computer-assisted written bulk cutoff-four '
                  'theorem. The common-anchor conditioning, renewal theorem '
                  'and fixed-density boundary passage remain written proofs; '
                  'there is no Lean proof or new uniform finite-size threshold.'),
    }
    path = Path(__file__).with_name('cutoff_four_bulk_results.json')
    path.write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps(report, indent=2))


if __name__ == '__main__':
    main()
