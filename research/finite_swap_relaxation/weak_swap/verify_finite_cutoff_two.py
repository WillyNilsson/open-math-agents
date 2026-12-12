#!/usr/bin/env python3
"""Exact checks for the buffered finite second-marker crossover.

Research, derivation and code: ChatGPT. Project direction: Willy Nilsson.
The arbitrary-size argument is the accompanying written proof, not a
conclusion inferred from finitely many checked cases or a Lean certificate.
"""
from fractions import Fraction as Q
from itertools import product
from pathlib import Path
import json
import time
import sympy as sp


def retained(n, state):
    bits = (state << 1) | 1
    ordinary = bits & ~(bits << 1)
    second = ordinary & ~(ordinary << 2)
    mask = ((1 << (n+1))-1) & ~((1 << 5)-1)
    return (second & mask) | (1 << 4)


def value(n, marks):
    if n < 5:
        return 0
    last, total = 4, 0
    remaining = marks & ~((1 << 5)-1)
    while remaining:
        bit = remaining & -remaining
        j = bit.bit_length()-1
        gap = j-last
        total += gap*(gap-1)//2
        last = j
        remaining ^= bit
    gap = n+1-last
    return total+gap*(gap-1)//2


def neighbors(n, marks, j):
    left = (marks & ((1 << j)-1)).bit_length()-1
    remaining = marks >> (j+1)
    right = (j+1+(remaining & -remaining).bit_length()-1
             if remaining else n+1)
    return left, right


def no_marker_sequences(c, maximum):
    p = c*(1-c)
    v = [Q(1), 1-p+p*p, 1-2*p+2*p*p, 1-3*p+3*p*p]
    a = [Q(0), 1-2*p, 2-4*p, 3-6*p]
    for r in range(4, maximum+1):
        v.append(v[r-1]-p*v[r-3]+p*p*v[r-4])
        a.append(a[r-1]+v[r-3]-p*a[r-3]-2*p*v[r-4]+p*p*a[r-4])
    return v[:maximum+1], a[:maximum+1]


def exact_mean_covariance(n, c):
    m = max(0, n-4)
    v, a = no_marker_sequences(c, m)
    assert all(x >= 0 for x in v+a)
    mean = sum((m-r+1)*v[r] for r in range(1, m+1))
    cov = -c*(1-c)*(1-2*c)*sum((m-r+1)*a[r] for r in range(1, m+1))
    return mean, cov


def finite_checks():
    counts = dict(enabled_births=0, reservoir_births=0,
                  removal_edits=0, insertion_edits=0, simultaneous_edits=0,
                  oriented_swaps=0, swaps_at_bonds_one_through_four=0,
                  swaps_without_initial_mark=0, swaps_with_initial_mark=0)
    examples = []
    densities = [Q(1, 4), Q(1, 8), Q(1, 16), Q(1, 32)]
    for n in list(range(1, 13))+[14, 16]:
        marks = [retained(n, state) for state in range(1 << n)]
        vals = [value(n, mark) for mark in marks]
        mean_coeff = [0]*(n+1)
        second_coeff = [0]*(n+1)
        count_mean_coeff = [0]*(n+1)
        east_coeff = [0]*(n+1)
        swap_coeff = [0]*(n+1)
        for state in range(1 << n):
            old, before = marks[state], vals[state]
            k = state.bit_count()
            mean_coeff[k] += before
            second_coeff[k] += before*before
            count_mean_coeff[k] += k*before
            for i in range(1, n+1):
                bit = 1 << (i-1)
                if state & bit or (i > 1 and not state & (bit >> 1)):
                    continue
                changed = state | bit
                new = marks[changed]
                delta = vals[changed]-before
                east_coeff[k] += delta*delta
                counts['enabled_births'] += 1
                if i == 1:
                    assert delta == 0
                    counts['reservoir_births'] += 1
                mid = old
                first = second = 0
                remove = (5 <= i+1 <= n and bool(state & (1 << i))
                          and bool(state & (1 << (i-3))))
                insert = (5 <= i+3 <= n and bool(state & (1 << i))
                          and not state & (1 << (i+1))
                          and bool(state & (1 << (i+2))))
                if remove:
                    j = i+1
                    assert mid & (1 << j)
                    left, right = neighbors(n, mid, j)
                    first = (j-left)*(right-j)
                    mid &= ~(1 << j)
                if insert:
                    j = i+3
                    assert not mid & (1 << j)
                    left, right = neighbors(n, mid, j)
                    second = -(j-left)*(right-j)
                    mid |= 1 << j
                assert mid == new, (n, state, i)
                assert delta == first+second
                assert delta*delta <= 2*(first*first+second*second)
                counts['removal_edits'] += int(remove)
                counts['insertion_edits'] += int(insert)
                counts['simultaneous_edits'] += int(remove and insert)
            for i in range(1, n):
                if not state & (1 << (i-1)) or state & (1 << i):
                    continue
                changed = state ^ (3 << (i-1))
                new, delta = marks[changed], vals[changed]-before
                swap_coeff[k] += delta*delta
                counts['oriented_swaps'] += 1
                assert (old ^ new) & ~(((1 << 5)-1) << i) == 0
                if n < 5:
                    assert delta == 0
                    continue
                _, right = neighbors(n, old, i+4)
                assert right == n+1 or new & (1 << right)
                distance = right-i
                if i <= 4:
                    bound = 20*distance
                    counts['swaps_at_bonds_one_through_four'] += 1
                elif not old & (1 << i):
                    left, _ = neighbors(n, old, i)
                    assert new & (1 << left)
                    bound = 5*(i-left+4)*distance
                    counts['swaps_without_initial_mark'] += 1
                else:
                    assert new & (1 << (i+1))
                    left, _ = neighbors(n, old, i)
                    bound = i-left+10*distance+1
                    counts['swaps_with_initial_mark'] += 1
                assert abs(delta) <= bound, (n, state, i, delta, bound)
        for c in densities:
            q = 1-c
            weights = [c**k*q**(n-k) for k in range(n+1)]
            mean = sum(a*w for a, w in zip(mean_coeff, weights))
            second = sum(a*w for a, w in zip(second_coeff, weights))
            kf = sum(a*w for a, w in zip(count_mean_coeff, weights))
            covariance = kf-n*c*mean
            east = c*sum(a*w for a, w in zip(east_coeff, weights))
            swap = sum(a*w for a, w in zip(swap_coeff, weights))
            exact_mean, exact_covariance = exact_mean_covariance(n, c)
            assert mean == exact_mean and covariance == exact_covariance
            assert second >= mean*mean
            assert east <= 410*n*c*c
            assert swap <= 110000*n/c
            examples.append({'N': n, 'c': str(c), 'mean': str(mean),
                             'covariance': str(covariance),
                             'East_energy': str(east), 'unit_swap_energy': str(swap)})
    return counts, examples


def longer_covariance_checks():
    rows = []
    for c in [Q(1, 4), Q(1, 8), Q(1, 16), Q(1, 32)]:
        first = int(8/c)
        for n in [first, 2*first, 3*first]:
            _, cov = exact_mean_covariance(n, c)
            assert n*c >= 8
            assert -cov >= n/(3*c)
            rows.append({'N': n, 'c': str(c), 'normalized_negative_covariance': str(-c*cov/n),
                         'bound_one_third': True})
    return rows


def marker(memory, bit):
    a, b, last = (memory >> 2) & 1, (memory >> 1) & 1, memory & 1
    return bit*(1-last)*(1-b*(1-a))


def exact_pair_energy(n, c, kind, i):
    """Sum actual squared jumps by an exact paired-word moment DP."""
    if kind == 'birth' and i == 1:
        return Q(0), 1
    numerator, denominator = c.numerator, c.denominator
    weights = [denominator-numerator, numerator]
    fixed = ({i-1: 1, i: 0} if kind == 'birth' else {i: 1, i+1: 0})
    states = {(0, 0, 0, 0): (1, 0, 0)}
    peak = 1
    for j in range(1, n+1):
        after = {}
        choices = [fixed[j]] if j in fixed else [0, 1]
        for (oldmem, newmem, oldrun, newrun), (mass, first, second) in states.items():
            for oldbit in choices:
                if kind == 'birth':
                    newbit = 1 if j == i else oldbit
                else:
                    newbit = 1-oldbit if j in (i, i+1) else oldbit
                if j >= 5:
                    oldr = 0 if marker(oldmem, oldbit) else oldrun+1
                    newr = 0 if marker(newmem, newbit) else newrun+1
                else:
                    oldr = newr = 0
                inc = newr-oldr
                key = (((oldmem << 1) | oldbit) & 7,
                       ((newmem << 1) | newbit) & 7, oldr, newr)
                w = weights[oldbit]
                payload = (w*mass, w*(first+inc*mass),
                           w*(second+2*inc*first+inc*inc*mass))
                previous = after.get(key, (0, 0, 0))
                after[key] = tuple(a+b for a, b in zip(previous, payload))
        states = after
        peak = max(peak, len(states))
    result = Q(sum(row[2] for row in states.values()), denominator**n)
    return (c*result if kind == 'birth' else result), peak


def theorem_size_variational_checks():
    n, c = 32, Q(1, 4)
    east = swap = Q(0)
    peak = 0
    for i in range(1, n+1):
        contribution, states = exact_pair_energy(n, c, 'birth', i)
        east += contribution
        peak = max(peak, states)
    for i in range(1, n):
        contribution, states = exact_pair_energy(n, c, 'swap', i)
        swap += contribution
        peak = max(peak, states)
    assert east <= 410*n*c*c and swap <= 110000*n/c
    _, covariance = exact_mean_covariance(n, c)
    assert -covariance >= n/(3*c)
    rows = []
    for epsilon in [c**3, c**2, Q(1)]:
        quotient = covariance**2/(n*c*(1-c)*(east+epsilon*swap))
        bound = 1/(3690*c**5+990000*epsilon*c*c)
        assert quotient >= bound
        assert quotient >= 1/(1000000*epsilon*c*c)
        rows.append({'epsilon': str(epsilon), 'actual_witness_IAT_lower': str(quotient),
                     'finite_theorem_lower': str(bound)})
    return {'N': n, 'c': str(c), 'Nc': str(n*c),
            'method': 'exact paired-word dynamic programming for every actual transition',
            'maximum_pair_states': peak, 'East_energy': str(east),
            'unit_swap_energy': str(swap), 'covariance': str(covariance), 'checks': rows}


def bernstein(poly, c):
    t = sp.Symbol('t')
    f = sp.Poly(sp.expand(poly.subs(c, t/4)), t)
    degree = f.degree()
    result = [sp.factor(sum(f.nth(j)*sp.binomial(k, j)/sp.binomial(degree, j)
                            for j in range(k+1))) for k in range(degree+1)]
    assert all(x >= 0 for x in result), (poly, result)
    return [str(x) for x in result]


def rational_certificate(expression, c):
    numerator, denominator = sp.cancel(expression).as_numer_denom()
    if denominator.subs(c, sp.Rational(1, 8)) < 0:
        numerator, denominator = -numerator, -denominator
    result = {'numerator': bernstein(numerator, c),
              'denominator': bernstein(denominator, c)}
    assert denominator.subs(c, sp.Rational(1, 4)) > 0
    return result


def symbolic_checks():
    c, p, z = sp.symbols('c p z')
    q = 1-c
    D = 1-z+p*z**3-p*p*z**4
    V = (1-p*(1-p)*(z+z*z)+p*p*z**3)/D
    A = 1/p**2-2/(1-p)**2
    B = 2/p**3-3/p**2-(1+7*p)/(1-p)**3
    assert sp.cancel(-sp.diff(V, p)-z*(1-2*p-p*p*z**3)/D**2) == 0
    assert sp.cancel(V.subs(z, 1)-1-(1/p-2+2*p/(1-p))) == 0
    assert sp.cancel(-sp.diff(V.subs(z, 1), p)-A) == 0
    assert sp.cancel(-sp.diff(sp.diff(V, z).subs(z, 1), p)-B) == 0
    assert sp.cancel(2*A-p*B-(4*p**3+14*p*p-13*p+3)/(p*(1-p)**3)) == 0
    assert sp.expand(D.subs(p, c*q)-(1-q*z)*(1-c*z)*(1-c*q*z*z)) == 0
    assert sp.Rational(5, 8)*sp.Rational(27, 64)-sp.Rational(9, 256) == sp.Rational(117, 512)
    finite_factor = sp.Rational(2, 3)*sp.Rational(151, 169)*sp.Rational(55, 96)
    assert finite_factor == sp.Rational(8305, 24336) and finite_factor > sp.Rational(1, 3)
    # Independent eight-state automaton for the actual four-bit marker.
    # The vector recurrence proves the same rational series for every r.
    triples = list(product([0, 1], repeat=3))
    index = {x: i for i, x in enumerate(triples)}
    M = sp.zeros(8)
    for i, (a, b, last) in enumerate(triples):
        for nxt in [0, 1]:
            if not nxt*(1-last)*(1-b*(1-a)):
                M[i, index[(b, last, nxt)]] += c if nxt else q
    stationary = sp.Matrix([[c**sum(s)*q**(3-sum(s)) for s in triples]])
    one = sp.ones(8, 1)
    pp = c*q
    recurrence = (M**4-M**3+pp*M-pp*pp*sp.eye(8))*one
    assert all(sp.expand(x) == 0 for x in recurrence)
    targets = [1, 1-pp+pp*pp, 1-2*pp+2*pp*pp, 1-3*pp+3*pp*pp]
    for r, target in enumerate(targets):
        assert sp.expand((stationary*M**r*one)[0]-target) == 0
    eu, eu2 = 1/q, (1+c)/q**2
    ej, ej2 = pp/(1-pp), pp*(1+pp)/(1-pp)**2
    def moment(offset):
        return eu2+offset**2+4*ej2+2*offset*eu+4*eu*ej+4*offset*ej
    s2 = (2-3*pp)/(pp*pp*(1-pp))+4/(1-pp)**2
    rr = c*q*q
    t2 = 16+15/rr+18/rr**2
    certificates = {
        'removal_left_moment': rational_certificate(16-moment(2), c),
        'insertion_left_moment': rational_certificate(25-moment(3), c),
        'retained_gap_moment': rational_certificate(5/c**2-s2, c),
        'right_triple_moment': rational_certificate(116/c**2-t2, c),
    }
    assert 2*(16+25)*5 == 410
    assert 25*25*116 == 72500
    assert 3*5+300*116+sp.Rational(3, 16) < 35000
    assert 72500+35000 <= 110000
    assert 400*116 == 46400 < 110000
    assert 9*410 == 3690 and 9*110000 == 990000
    assert 3690+990000 < 1000000
    return {'no_marker_generating_function': str(V),
            'independent_eight_state_recurrence': True,
            'derivative_generating_function': True,
            'summed_derivative_identities': True,
            'coefficient_positivity_margin': '117/512',
            'finite_covariance_factor': str(finite_factor),
            'moment_certificates': certificates, 'all_constants': True}


def main():
    started = time.monotonic()
    geometry, cases = finite_checks()
    # Check the independent paired-word algorithm against direct enumeration
    # before applying it at an actual theorem-size chain.
    for n in [6, 8]:
        c = Q(1, 4)
        east = sum(exact_pair_energy(n, c, 'birth', i)[0] for i in range(1, n+1))
        swap = sum(exact_pair_energy(n, c, 'swap', i)[0] for i in range(1, n))
        reference = next(x for x in cases if x['N'] == n and x['c'] == str(c))
        assert east == Q(reference['East_energy']) and swap == Q(reference['unit_swap_energy'])
    result = {'status': 'all exact finite, symbolic and paired-word checks passed',
              'geometry': geometry, 'finite_cases': cases,
              'longer_covariance_cases': longer_covariance_checks(),
              'theorem_size_variational_checks': theorem_size_variational_checks(),
              'symbolic': symbolic_checks(),
              'scope': 'Supports the written finite c^3 crossover with Nc>=8; no complete Lean or priority claim.'}
    Path(__file__).with_name('finite_cutoff_two_results.json').write_text(json.dumps(result, indent=2)+'\n')
    print(json.dumps({'status': result['status'], 'geometry': geometry,
                      'finite_cases': len(cases),
                      'longer_covariance_cases': len(result['longer_covariance_cases']),
                      'theorem_size_variational_checks': len(result['theorem_size_variational_checks']['checks']),
                      'elapsed_seconds': time.monotonic()-started}, indent=2))


if __name__ == '__main__':
    main()
