#!/usr/bin/env python3
"""Exact checks for the buffered finite fourth-level crossover.

Research, derivation and code: ChatGPT. Project direction: Willy Nilsson.
The arbitrary-size argument is the accompanying proof, not an inference
from finitely many checks or a complete Lean certificate. The preceding
fourth-level Boolean certificate supplies the local pivotal bound.
"""
from fractions import Fraction as Q
from pathlib import Path
from time import monotonic
import json
import sympy as sp


def retained(n, state):
    bits = (state << 1) | 1
    for level in range(1, 5):
        bits &= ~(bits << level)
    mask = ((1 << (n+1))-1) & ~((1 << 12)-1)
    return (bits & mask) | (1 << 11)


def value(n, marks):
    if n < 12:
        return 0
    last, total = 11, 0
    remaining = marks & ~((1 << 12)-1)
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


def denominator_coefficients(p):
    r, s = p*(1-p), 1-2*p
    d = [Q(1), Q(-1), Q(0), Q(0), Q(0), r, -p*p,
         p**3, -r*r, Q(0), r*p*p, -r*p**3]
    dp = [Q(0)]*12
    dp[5], dp[6], dp[7], dp[8] = s, -2*p, 3*p*p, -2*r*s
    dp[10], dp[11] = s*p*p+2*r*p, -s*p**3-3*r*p*p
    return d, dp


def no_marker_sequences(c, maximum):
    p = c*(1-c)
    d, dp = denominator_coefficients(p)
    lam, lamp = sum(d), sum(dp)
    v, a = [], []
    for n in range(maximum+1):
        numerator = sum(d[:n+1])-(lam if n >= 1 else 0) if n <= 10 else 0
        derivative = sum(dp[:n+1])-(lamp if n >= 1 else 0) if n <= 10 else 0
        v.append(numerator-sum(d[j]*v[n-j] for j in range(1, min(n, 11)+1)))
        a.append(-derivative+sum(dp[j]*v[n-j]-d[j]*a[n-j]
                                 for j in range(1, min(n, 11)+1)))
    return v, a


def exact_mean_covariance(n, c):
    m = max(0, n-11)
    v, a = no_marker_sequences(c, m)
    assert all(x >= 0 for x in v+a)
    mean = sum((m-r+1)*v[r] for r in range(1, m+1))
    cov = -c*(1-c)*(1-2*c)*sum((m-r+1)*a[r] for r in range(1, m+1))
    return mean, cov


def finite_checks():
    counts = dict(configurations=0, enabled_births=0, reservoir_births=0,
                  births_with_changed_marker=0, maximum_birth_marker_changes=0,
                  oriented_swaps=0, swaps_with_empty_window=0,
                  swaps_at_bonds_one_through_eleven=0,
                  swaps_without_initial_mark=0, swaps_with_initial_mark=0)
    examples = []
    densities = [Q(1, 4), Q(1, 8), Q(1, 16), Q(1, 32)]
    for n in list(range(1, 15))+[16, 18]:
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
            counts['configurations'] += 1
            mean_coeff[k] += before
            second_coeff[k] += before*before
            count_mean_coeff[k] += k*before
            for i in range(1, n+1):
                bit = 1 << (i-1)
                if state & bit or (i > 1 and not state & (bit >> 1)):
                    continue
                changed = state | bit
                new, delta = marks[changed], vals[changed]-before
                east_coeff[k] += delta*delta
                counts['enabled_births'] += 1
                difference = old ^ new
                edits = difference.bit_count()
                assert difference & ~(((1 << 10)-1) << (i+1)) == 0
                assert edits <= 4
                counts['maximum_birth_marker_changes'] = max(
                    edits, counts['maximum_birth_marker_changes'])
                counts['births_with_changed_marker'] += bool(edits)
                if i == 1:
                    assert delta == 0
                    counts['reservoir_births'] += 1
                if n >= 12:
                    left = 11 if i <= 11 else neighbors(n, old, i)[0]
                    right = neighbors(n, old, i+10)[1]
                    assert new & (1 << left)
                    assert right == n+1 or new & (1 << right)
                    bound = 4*(i+10-left)*(right-i)
                    assert abs(delta) <= bound, (n, state, i, delta, bound)
            for i in range(1, n):
                if not state & (1 << (i-1)) or state & (1 << i):
                    continue
                changed = state ^ (3 << (i-1))
                new, delta = marks[changed], vals[changed]-before
                swap_coeff[k] += delta*delta
                counts['oriented_swaps'] += 1
                assert (old ^ new) & ~(((1 << 12)-1) << i) == 0
                if n < 12:
                    assert delta == 0
                    counts['swaps_with_empty_window'] += 1
                    continue
                right = neighbors(n, old, i+11)[1]
                assert right == n+1 or new & (1 << right)
                if i <= 11:
                    bound = 132*(right-i)
                    counts['swaps_at_bonds_one_through_eleven'] += 1
                elif not old & (1 << i):
                    left = neighbors(n, old, i)[0]
                    assert new & (1 << left)
                    bound = 12*(i-left+11)*(right-i)
                    counts['swaps_without_initial_mark'] += 1
                else:
                    assert new & (1 << (i+1))
                    left, first_right = neighbors(n, old, i)
                    moved = (old ^ (1 << i)) | (1 << (i+1))
                    assert value(n, moved)-before == i-left-(first_right-i)+1
                    bound = i-left+101*(right-i)+1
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
            assert east <= 81000000*n*c**3
            assert swap <= 130000000*n/c
            examples.append({'N': n, 'c': str(c), 'mean': str(mean),
                             'covariance': str(covariance),
                             'East_energy': str(east), 'unit_swap_energy': str(swap)})
    return counts, examples


def longer_covariance_checks():
    rows = []
    for c in [Q(1, 4), Q(1, 8), Q(1, 16), Q(1, 32)]:
        first = int(20/c)
        for n in [first, 2*first, 3*first]:
            _, cov = exact_mean_covariance(n, c)
            assert n*c >= 20 and -cov >= n/(4*c)
            rows.append({'N': n, 'c': str(c),
                         'normalized_negative_covariance': str(-c*cov/n),
                         'bound_one_fourth': True})
    return rows


def automaton():
    """Minimize the actual radius-ten Boolean marker, checking all histories."""
    transitions, outputs = [], []
    for state in range(1024):
        transition, output = [], []
        for bit in (0, 1):
            word = (state << 1) | bit
            row = word
            for level in range(1, 5):
                row &= ~(row >> level)
            emission = row & 1
            direct = [(word >> j) & 1 for j in range(11)]
            for level in range(1, 5):
                direct = [direct[j]*(1-direct[j+level])
                          for j in range(len(direct)-level)]
            assert direct == [emission]
            output.append(emission)
            transition.append(word & 1023)
        transitions.append(transition)
        outputs.append(output)
    classes = [0]*1024
    while True:
        ids, new = {}, []
        for i in range(1024):
            signature = tuple((outputs[i][b], classes[transitions[i][b]]) for b in (0, 1))
            if signature not in ids:
                ids[signature] = len(ids)
            new.append(ids[signature])
        if new == classes:
            break
        classes = new
    assert max(classes)+1 == 14
    transition, emission = [], []
    for a in range(14):
        i = classes.index(a)
        transition.append([classes[x] for x in transitions[i]])
        emission.append(outputs[i])
    for i in range(1024):
        a = classes[i]
        assert emission[a] == outputs[i]
        assert transition[a] == [classes[x] for x in transitions[i]]
    return transition, emission, classes


def exact_pair_energy(n, c, kind, i, transition, emission, start):
    """Actual squared jumps by exact integer-numerator paired-word moments."""
    if kind == 'birth' and i == 1:
        return Q(0), 1
    numerator, denominator = c.numerator, c.denominator
    weights = (denominator-numerator, numerator)
    fixed = {i-1: 1, i: 0} if kind == 'birth' else {i: 1, i+1: 0}
    states = {(start, start, 0, 0): (1, 0, 0)}
    peak = 1
    for j in range(1, n+1):
        after = {}
        choices = (fixed[j],) if j in fixed else (0, 1)
        for (old, new, oldrun, newrun), (mass, first, second) in states.items():
            for x in choices:
                if kind == 'birth':
                    y = 1 if j == i else x
                else:
                    y = 1-x if j in (i, i+1) else x
                u = (0 if emission[old][x] else oldrun+1) if j >= 12 else 0
                v = (0 if emission[new][y] else newrun+1) if j >= 12 else 0
                delta = v-u
                key = (transition[old][x], transition[new][y], u, v)
                w = weights[x]
                aa, bb, cc = after.get(key, (0, 0, 0))
                after[key] = (aa+w*mass, bb+w*(first+delta*mass),
                              cc+w*(second+2*delta*first+delta*delta*mass))
        states = after
        peak = max(peak, len(states))
    result = Q(sum(x[2] for x in states.values()), denominator**n)
    return (c*result if kind == 'birth' else result), peak


def all_pair_energies(n, c, transition, emission, classes):
    east = swap = Q(0)
    peak = 0
    for kind, stop in [('birth', n+1), ('swap', n)]:
        total = Q(0)
        for i in range(1, stop):
            contribution, states = exact_pair_energy(n, c, kind, i,
                                                     transition, emission, classes[0])
            total += contribution
            peak = max(peak, states)
        if kind == 'birth':
            east = total
        else:
            swap = total
    return east, swap, peak


def theorem_size_variational_checks(transition, emission, classes):
    n, c = 80, Q(1, 4)
    east, swap, peak = all_pair_energies(n, c, transition, emission, classes)
    assert east <= 81000000*n*c**3 and swap <= 130000000*n/c
    _, covariance = exact_mean_covariance(n, c)
    assert -covariance >= n/(4*c)
    rows = []
    for epsilon in [c**4, c**3, Q(1)]:
        quotient = covariance**2/(n*c*(1-c)*(east+epsilon*swap))
        bound = 1/(1296000000*c**6+2080000000*epsilon*c*c)
        assert quotient >= bound
        assert quotient >= 1/(4000000000*epsilon*c*c)
        rows.append({'epsilon': str(epsilon), 'actual_witness_IAT_lower': str(quotient),
                     'finite_theorem_lower': str(bound)})
    return {'N': n, 'c': str(c), 'Nc': str(n*c),
            'method': 'exact paired-word dynamic programming for every actual transition',
            'maximum_pair_states': peak, 'East_energy': str(east),
            'unit_swap_energy': str(swap), 'covariance': str(covariance), 'checks': rows}


def bernstein(poly, variable, endpoint):
    x = sp.Symbol('x')
    f = sp.Poly(sp.expand(poly.subs(variable, endpoint*x)), x)
    degree = f.degree()
    result = [sp.factor(sum(f.nth(j)*sp.binomial(k, j)/sp.binomial(degree, j)
                            for j in range(k+1))) for k in range(degree+1)]
    assert all(v > 0 for v in result), (poly, result)
    return result


def automaton_generating_function(transition, emission, classes, c, p, z, D, V):
    """Vector annihilator plus all initial terms proves the GF for every r."""
    q, pp = 1-c, c*(1-c)
    killed = sp.zeros(14)
    for a in range(14):
        for bit in (0, 1):
            if not emission[a][bit]:
                killed[a, transition[a][bit]] += c if bit else q
    popcounts = [[0]*11 for _ in range(14)]
    for state, group in enumerate(classes):
        popcounts[group][state.bit_count()] += 1
    stationary = sp.Matrix([[sum(count*c**k*q**(10-k) for k, count in enumerate(row))
                             for row in popcounts]])
    vectors = [sp.ones(14, 1)]
    for _ in range(11):
        vectors.append((killed*vectors[-1]).applyfunc(sp.expand))
    coefficients = [sp.expand(D).coeff(z, j) for j in range(12)]
    annihilator = sp.zeros(14, 1)
    for j, coefficient in enumerate(coefficients):
        annihilator += coefficient.subs(p, pp)*vectors[11-j]
    assert all(sp.expand(entry) == 0 for entry in annihilator)
    numerator = sp.Poly(sp.cancel(V*D), z)
    sequence = []
    for n in range(11):
        sequence.append(sp.expand(numerator.nth(n)-sum(coefficients[j]*sequence[n-j]
                                                   for j in range(1, min(n, 11)+1))))
        actual = (stationary*vectors[n])[0]
        assert sp.expand(actual-sequence[n].subs(p, pp)) == 0
    return {'original_histories': 1024, 'minimized_states': 14,
            'all_boolean_emissions_checked': 2048,
            'vector_annihilator_degree': 11, 'initial_terms_checked': 11,
            'all_lengths_generating_function_proved_by_recurrence': True}


def symbolic_checks(transition, emission, classes):
    c, p, z = sp.symbols('c p z')
    q, h = 1-c, 1-p+p*p
    D = (1-z+p*z*z)*(1-p*z*z)*(1-p*z**3)*(1-p*(1-p)*z**4)
    lam = p*(1-p)**2*h
    V = sp.cancel((D-lam*z)/((1-z)*D))
    assert sp.expand(D.subs(z, 1)-lam) == 0
    d, dp = denominator_coefficients(p)
    assert all(sp.expand(sp.expand(D).coeff(z, j)-d[j]) == 0 for j in range(12))
    assert all(sp.expand(sp.diff(d[j], p)-dp[j]) == 0 for j in range(12))
    f = 1/p-2+5*p/(1-p)+4*p*(1-p)/h
    M = 55+(16*p-46)/h+16/h**2-34/(1-p)+19/(1-p)**2-3/p+1/p**2
    A = 1/p**2-5/(1-p)**2-4*(1-2*p)/h**2
    B = -sp.diff(M, p)
    assert sp.cancel(V.subs(z, 1)-1-f) == 0
    assert sp.cancel(sp.diff(V, z).subs(z, 1)-M) == 0
    assert sp.cancel(-sp.diff(f, p)-A) == 0
    u = [sp.Integer(0)]*11
    u[0] = (1-p)*(1-5*p+7*p*p-5*p**3)
    u[5] = -p*p*(1-p)**2*(3*p*p-4*p+2)
    u[6] = p*p*(1-p)*(6*p**3-10*p*p+7*p-1)
    u[7] = -p*p*(1-p)**4*(1-2*p)
    u[8] = u[9] = p**3*(2-p)*(1-p)**4
    u[10] = -p**4*(1-p)**2*(2*p*p-4*p+3)
    T = sum(coefficient*z**j for j, coefficient in enumerate(u))
    assert sp.cancel(-sp.diff(V, p)-z*T/D**2) == 0
    assert sp.cancel(T-(sp.diff(lam, p)*D-lam*sp.diff(D, p))/(1-z)) == 0
    assert sp.expand(D.subs(p, c*q)-(1-q*z)*(1-c*z)*(1-c*q*z*z)*
                     (1-c*q*z**3)*(1-c*q*(1-c*q)*z**4)) == 0
    R0 = 1-10*c+44*c**2-124*c**3+251*c**4-387*c**5+460*c**6-415*c**7+273*c**8-124*c**9+35*c**10-5*c**11
    R1 = 1-9*c+33*c*c-74*c**3+120*c**4-150*c**5+136*c**6-83*c**7+30*c**8-5*c**9
    P0 = (q**7*u[0]+q*q*u[5]+u[7]).subs(p, c*q)
    P1 = P0+(q*u[6]).subs(p, c*q)
    assert sp.expand(P0-q*q*(1-c*q)*R0) == 0
    assert sp.expand(P1-q*q*(1-c*q)**2*R1) == 0
    J = 47*p**9-226*p**8+592*p**7-759*p**6+452*p**5+58*p**4-241*p**3+148*p*p-36*p+3
    assert sp.cancel(2*A-p*B-J/(p*(1-p)**3*h**3)) == 0
    certificates = {
        'R0': bernstein(R0, c, sp.Rational(1, 4)),
        'R1': bernstein(R1, c, sp.Rational(1, 4)),
        'J': bernstein(J, p, sp.Rational(3, 16))}
    expected = {
        'R0': '1 17/22 131/220 241/528 9769/28160 123121/473088 90557/473088 738241/5406720 1001633/10813440 10335/180224 30265/1048576 24071/4194304',
        'R1': '1 3/4 107/192 1097/2688 131/448 1453/7168 273/2048 47053/589824 11395/294912 1859/262144',
        'J': '3 9/4 421/256 133575/114688 363381/458752 267317/524288 142269579/469762048 5301141/33554432 137896631/2147483648 855350157/68719476736'}
    for key in certificates:
        assert certificates[key] == [sp.Rational(x) for x in expected[key].split()]
    tail_margin = sp.Rational(3, 4)*sp.Rational(29, 16)*sp.Rational(13, 16)**2-sp.Rational(9, 16)
    assert tail_margin == sp.Rational(5487, 16384)
    assert 1-9*sp.Rational(3, 13)**2 == sp.Rational(88, 169)
    assert sp.Rational(2, 3)*sp.Rational(88, 169) == sp.Rational(176, 507)
    finite_factor = sp.Rational(176, 507)*sp.Rational(89, 120)
    assert finite_factor == sp.Rational(1958, 7605) and finite_factor > sp.Rational(1, 4)
    rho = sp.Rational(81, 256)
    moment_bounds = {
        'birth_left': 400+144/rho+32/rho**2,
        'birth_right_times_c_squared': sp.Rational(100, 16)+75/(4*rho)+50/rho**2,
        'swap_left': 441+152/rho+32/rho**2,
        'swap_right_times_c_squared': sp.Rational(121, 16)+85/(4*rho)+50/rho**2,
        'retained_gap_times_c_squared': sp.Rational(2816, 243)}
    assert moment_bounds['birth_left'] < 1200
    assert moment_bounds['birth_right_times_c_squared'] < 600
    assert moment_bounds['swap_left'] < 1250
    assert moment_bounds['swap_right_times_c_squared'] < 600
    assert moment_bounds['retained_gap_times_c_squared'] < 12
    assert 16*1200*600*7 == 80640000 <= 81000000
    assert 144*1250*600+3*12+3*101**2*600+sp.Rational(3, 16) <= 130000000
    assert 132**2*600 == 10454400 < 130000000
    assert 16*81000000 == 1296000000 and 16*130000000 == 2080000000
    assert 1296000000+2080000000 == 3376000000 < 4000000000
    return {'no_marker_generating_function': str(V),
            'independent_marker_automaton': automaton_generating_function(
                transition, emission, classes, c, p, z, D, V),
            'derivative_generating_function': True,
            'summed_derivative_identities': True,
            'Bernstein_certificates': {k: list(map(str, v)) for k, v in certificates.items()},
            'delayed_tail_pairing_margin': str(tail_margin),
            'finite_covariance_factor': str(finite_factor),
            'geometric_moment_bounds': {k: str(v) for k, v in moment_bounds.items()},
            'all_constants': True}


def main():
    started = monotonic()
    geometry, cases = finite_checks()
    transition, emission, classes = automaton()
    for n in [12, 14]:
        c = Q(1, 4)
        east, swap, _ = all_pair_energies(n, c, transition, emission, classes)
        reference = next(x for x in cases if x['N'] == n and x['c'] == str(c))
        assert east == Q(reference['East_energy']) and swap == Q(reference['unit_swap_energy'])
    result = {'status': 'all exact finite, symbolic, automaton and paired-word checks passed',
              'geometry': geometry, 'finite_cases': cases,
              'longer_covariance_cases': longer_covariance_checks(),
              'theorem_size_variational_checks': theorem_size_variational_checks(transition, emission, classes),
              'symbolic': symbolic_checks(transition, emission, classes),
              'scope': 'Supports the written finite c^4 crossover with Nc>=20; no complete Lean or priority claim. The local c^4 pivotal probability certificate is in the preceding bulk checker.'}
    Path(__file__).with_name('finite_cutoff_four_results.json').write_text(json.dumps(result, indent=2)+'\n')
    print(json.dumps({'status': result['status'], 'geometry': geometry,
                      'finite_cases': len(cases),
                      'longer_covariance_cases': len(result['longer_covariance_cases']),
                      'theorem_size_variational_checks': len(result['theorem_size_variational_checks']['checks']),
                      'maximum_pair_states': result['theorem_size_variational_checks']['maximum_pair_states'],
                      'elapsed_seconds': monotonic()-started}, indent=2))


if __name__ == '__main__':
    main()
