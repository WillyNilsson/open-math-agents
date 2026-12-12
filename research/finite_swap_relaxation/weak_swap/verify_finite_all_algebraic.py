#!/usr/bin/env python3
"""Exact support for the written finite arbitrary-cutoff theorem.

Derivation and code: ChatGPT. Project direction: Willy Nilsson.
Finite checks support, and do not replace, the universal written proof.
"""
from fractions import Fraction as Q
from math import comb
from pathlib import Path
from time import monotonic
import json
import sympy as sp


def prune(bits, cutoff):
    for level in range(1, cutoff+1):
        bits &= ~(bits << level)
    return bits


def parameters(s):
    R, b, m = s*(s+1)//2, s+1, s.bit_length()+1
    rho = Q(3, 4)
    a, w, L = R+1, 2*R+1, 2*((s+1)//2)
    CU = 4*R*R+(4*R*s-s*s)/rho+2*s*s/rho**2
    CV = Q(R*R, 16)+Q(2*R*b-b*b, 4)/rho+2*b*b/rho**2
    CT = Q(a*a, 16)+Q(2*a*b-b*b, 4)/rho+2*b*b/rho**2
    CUA = w*w+(2*w*s-s*s)/rho+2*s*s/rho**2
    CD = Q(4, 3)*(2+Q(R, 6))
    J = comb(2*R-1, m-1)
    A = L*L*J*CU*CV
    B = (R+2)**2*CUA*CT+3*CD+3*(1+R*R)**2*CT+Q(3, 16)
    M, D = 27*b**3+R, Q(536, 81)*b**3
    C = max(Q(2), 16*(A+B), Q(2*(4*s)**(m+1)))
    return dict(s=s, R=R, b=b, m=m, rho=rho, L=L, CU=CU, CV=CV,
                CT=CT, CUA=CUA, CD=CD, J=J, A=A, B=B, C=C, M=M, D=D)


def retained(n, state, s):
    R = s*(s+1)//2
    bits = prune((state << 1) | 1, s)
    return (bits & (((1 << (n+1))-1) & ~((1 << (R+2))-1))) | (1 << (R+1))


def value(n, marks, R):
    if n < R+2:
        return 0
    last, total = R+1, 0
    remaining = marks & ~((1 << (R+2))-1)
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
    right = (j+1+(remaining & -remaining).bit_length()-1 if remaining else n+1)
    return left, right


def renewal_histograms(maximum):
    histograms = [[]]
    for j in range(1, maximum+1):
        histogram = [0]*(j+1)
        for word in range(1 << j):
            if prune((word << 1) | 1, j-1) & (1 << j):
                assert word & (1 << (j-1))
                histogram[word.bit_count()] += 1
        histograms.append(histogram)
    return histograms


def event_value_derivative(histogram, c):
    n, q = len(histogram)-1, 1-c
    mean = derivative = Q(0)
    for k, count in enumerate(histogram):
        weight = count*c**k*q**(n-k)
        mean += weight
        derivative += weight*(k/c-(n-k)/q)
    return mean, derivative


def no_marker_sequences(s, c, maximum, histograms):
    # 1-G_s=(1-z)/D, D=(1-qz)*product_j(1-r_j*z^j).
    d, dp = [Q(1), c-1], [Q(0), Q(1)]
    for j in range(1, s+1):
        r, rp = event_value_derivative(histograms[j], c)
        after, afterp = [Q(0)]*(len(d)+j), [Q(0)]*(len(d)+j)
        for i in range(len(d)):
            after[i] += d[i]
            afterp[i] += dp[i]
            after[i+j] -= r*d[i]
            afterp[i+j] -= rp*d[i]+r*dp[i]
        d, dp = after, afterp
    degree, lam, lamp = len(d)-1, sum(d), sum(dp)
    v, dv = [], []
    for n in range(maximum+1):
        numerator = sum(d[:n+1])-(lam if n else 0) if n < degree else 0
        numeratorp = sum(dp[:n+1])-(lamp if n else 0) if n < degree else 0
        v.append(numerator-sum(d[j]*v[n-j] for j in range(1, min(n, degree)+1)))
        dv.append(numeratorp-sum(dp[j]*v[n-j]+d[j]*dv[n-j]
                                 for j in range(1, min(n, degree)+1)))
    return v, dv


def mean_covariance(s, n, c, histograms):
    length = max(0, n-s*(s+1)//2-1)
    v, dv = no_marker_sequences(s, c, length, histograms)
    mean = sum((length-r+1)*v[r] for r in range(1, length+1))
    cov = c*(1-c)*sum((length-r+1)*dv[r] for r in range(1, length+1))
    return mean, cov


def finite_checks(histograms):
    counts = dict(configurations=0, enabled_births=0, reservoir_births=0,
                  oriented_swaps=0, crossing_buffer_swaps=0,
                  interior_unretained_swaps=0, interior_retained_swaps=0)
    rows = []
    for s in range(1, 6):
        p = parameters(s)
        R = p['R']
        sizes = [8, 10, 12, 14, 16] if s <= 4 else [17, 18]
        for n in sizes:
            marks = [retained(n, word, s) for word in range(1 << n)]
            vals = [value(n, mark, R) for mark in marks]
            means, countmeans, east, swap = [[0]*(n+1) for _ in range(4)]
            for word in range(1 << n):
                old, before, k = marks[word], vals[word], word.bit_count()
                counts['configurations'] += 1
                means[k] += before
                countmeans[k] += k*before
                for i in range(1, n+1):
                    bit = 1 << (i-1)
                    if word & bit or (i > 1 and not word & (bit >> 1)):
                        continue
                    new, delta = marks[word | bit], vals[word | bit]-before
                    difference = old ^ new
                    assert difference & ~(((1 << R)-1) << (i+1)) == 0
                    assert difference.bit_count() <= p['L']
                    east[k] += delta*delta
                    counts['enabled_births'] += 1
                    if i == 1:
                        assert delta == 0
                        counts['reservoir_births'] += 1
                for i in range(1, n):
                    if not word & (1 << (i-1)) or word & (1 << i):
                        continue
                    changed = word ^ (3 << (i-1))
                    new, delta = marks[changed], vals[changed]-before
                    assert (old ^ new) & ~(((1 << (R+2))-1) << i) == 0
                    swap[k] += delta*delta
                    counts['oriented_swaps'] += 1
                    if n < R+2:
                        assert delta == 0
                        continue
                    right = neighbors(n, old, i+R+1)[1]
                    assert right == n+1 or new & (1 << right)
                    if i <= R+1:
                        bound = (R+2)*(R+1)*(right-i)
                        counts['crossing_buffer_swaps'] += 1
                    elif not old & (1 << i):
                        left = neighbors(n, old, i)[0]
                        assert new & (1 << left)
                        bound = (R+2)*(i-left+R+1)*(right-i)
                        counts['interior_unretained_swaps'] += 1
                    else:
                        assert new & (1 << (i+1))
                        left, first = neighbors(n, old, i)
                        moved = (old ^ (1 << i)) | (1 << (i+1))
                        assert value(n, moved, R)-before == i-left-(first-i)+1
                        bound = i-left+(1+R*R)*(right-i)+1
                        counts['interior_retained_swaps'] += 1
                    assert abs(delta) <= bound, (s, n, word, i, delta, bound)
            for c in [Q(1, 4*s), Q(1, 8*s)]:
                weights = [c**k*(1-c)**(n-k) for k in range(n+1)]
                mean = sum(a*w for a, w in zip(means, weights))
                cov = sum(a*w for a, w in zip(countmeans, weights))-n*c*mean
                EA = c*sum(a*w for a, w in zip(east, weights))
                EB = sum(a*w for a, w in zip(swap, weights))
                assert (mean, cov) == mean_covariance(s, n, c, histograms)
                assert EA <= p['A']*n*c**(p['m']-1)
                assert EB <= p['B']*n/c
                rows.append(dict(s=s, N=n, c=str(c), mean=str(mean), covariance=str(cov),
                                 East_energy=str(EA), unit_swap_energy=str(EB)))
    return counts, rows


def influence_checks(histograms):
    rows = []
    totals = dict(no_marker_words=0, coordinate_pairs=0, pivotal_pairs=0,
                  untouched_success_word_exclusions=0)
    for s in range(1, 5):
        R, b = s*(s+1)//2, s+1
        for r in range(1, 7):
            length = r+R
            output_mask = ((1 << r)-1) << R
            events = [not bool(prune(word, s) & output_mask) for word in range(1 << length)]
            histogram = [0]*(length+1)
            influences = [0]*length
            blocks = [(((1 << b)-1) << (R+j*b), 1 << (R+j*b+s))
                      for j in range(r//b)]
            for word, event in enumerate(events):
                k = word.bit_count()
                totals['no_marker_words'] += 1
                histogram[k] += event
                for i in range(length):
                    bit = 1 << i
                    if word & bit:
                        continue
                    totals['coordinate_pairs'] += 1
                    if event == events[word | bit]:
                        continue
                    totals['pivotal_pairs'] += 1
                    influences[k] += 1
                    for mask, success in blocks:
                        if mask & bit:
                            continue
                        assert word & mask != success
                        totals['untouched_success_word_exclusions'] += 1
            for c in [Q(1, 4*s), Q(1, 8*s)]:
                v, derivative = event_value_derivative(histogram, c)
                sequence, dsequence = no_marker_sequences(s, c, r, histograms)
                assert v == sequence[r] and derivative == dsequence[r]
                influence = sum(count*c**k*(1-c)**(length-1-k)
                                for k, count in enumerate(influences))
                t = 1-c*(1-c)**s
                bound = length*t**max(r//b-1, 0)
                assert abs(derivative) <= influence <= bound
                rows.append(dict(s=s, r=r, c=str(c), no_marker=str(v),
                                 derivative=str(derivative), total_influence=str(influence),
                                 block_bound=str(bound)))
    return totals, rows


def geometric_second(offset, step, success):
    return offset*offset+2*offset*step/success+step*step*(2-success)/success**2


def symbolic_and_constant_checks(histograms):
    s, t = sp.symbols('s t', positive=True)
    R, b, rho = s*(s+1)/2, s+1, sp.Rational(3, 4)
    D = 8*b**3/(3*rho**3)+b*b*R/(3*s*rho**2)
    assert sp.expand(D-sp.Rational(536, 81)*b**3) == 0
    M = 27*b**3+R
    assert sp.expand(M-4*D-R-sp.Rational(43, 81)*b**3) == 0
    assert sp.cancel(sp.diff(t/(1-t)**2, t)-(1+t)/(1-t)**3) == 0
    assert sp.Rational(16, 9)*(sp.Rational(1, 16)+sp.Rational(1, 192)) == sp.Rational(13, 108)
    assert (1-sp.Rational(13, 108))*sp.Rational(3, 4) == sp.Rational(95, 144)
    assert sp.Rational(95, 144) > sp.Rational(1, 2)
    rows = []
    for cutoff in range(1, 17):
        p = parameters(cutoff)
        R, b = p['R'], p['b']
        assert p['M'] >= 4*p['D']+R
        assert Q(1, 2)-(p['D']+Q(R, 8))/p['M'] >= Q(1, 4)
        assert p['CUA'] >= (R+1)**2
        assert (R+2)**2*(R+1)**2*p['CT'] <= p['B']
        assert p['M'] <= 217*cutoff**3
        for c in [Q(1, 4*cutoff), Q(1, 8*cutoff), Q(1, 16*cutoff)]:
            q, rho_c = 1-c, (1-c)**cutoff
            assert rho_c >= Q(3, 4)
            assert geometric_second(2*R, cutoff, rho_c) <= p['CU']
            assert c*c*geometric_second(R, b, c*rho_c) <= p['CV']
            assert c*c*geometric_second(R+1, b, c*rho_c) <= p['CT']
            assert geometric_second(2*R+1, cutoff, rho_c) <= p['CUA']
            assert (2+2*c*c*R/q)/rho_c <= p['CD']
            # Exact summed envelope of (10), before its universal rounding.
            failure = 1-c*rho_c
            envelope = (b**3*(1+failure)/(1-failure)**3+b*b*R/(1-failure)**2)/failure
            assert envelope <= p['D']/c**3
            if cutoff < len(histograms):
                derivative = -1/c**2
                for j in range(1, cutoff+1):
                    r, rp = event_value_derivative(histograms[j], c)
                    assert 0 <= r <= c and abs(rp) <= 1+c*(j-1)
                    derivative += j*rp/(1-r)**2
                assert -c*q*derivative >= Q(95, 144)/c
        rows.append({key: str(value) for key, value in p.items()})
    return {'universal_Wiener_constant_identity': True,
            'universal_threshold_margin': '43*(s+1)^3/81',
            'universal_covariance_density_factor': '95/144',
            'constant_cutoffs': rows}


def theorem_size_covariances(histograms):
    rows = []
    for s, denominator in [(1, 4), (1, 8), (2, 8)]:
        p, c = parameters(s), Q(1, denominator)
        n = denominator*p['M']
        _, covariance = mean_covariance(s, n, c, histograms)
        ratio = -c*covariance/n
        assert ratio >= Q(1, 4)
        # Hex records the entire exact value, including very large integers.
        rows.append(dict(s=s, N=n, c=str(c), Nc=str(n*c),
                         normalized_negative_covariance_numerator_hex=hex(ratio.numerator),
                         normalized_negative_covariance_denominator_hex=hex(ratio.denominator),
                         lower_bound='1/4', exact_comparison_passed=True))
    return rows


def main():
    started = monotonic()
    histograms = renewal_histograms(8)
    geometry, finite = finite_checks(histograms)
    influence_counts, influences = influence_checks(histograms)
    result = {'status': 'PASS', 'geometry': geometry, 'finite_cases': finite,
              'influence_counts': influence_counts, 'influence_cases': influences,
              'symbolic_and_constants': symbolic_and_constant_checks(histograms),
              'theorem_size_covariances': theorem_size_covariances(histograms),
              'scope': 'Exact support for the written finite theorem at every fixed cutoff. Universal influence, conditional-anchor, pivotal-barrier and variational arguments are proved in writing; not a complete Lean certificate.'}
    Path(__file__).with_name('finite_all_algebraic_results.json').write_text(json.dumps(result, indent=2)+'\n')
    print(json.dumps({'status': result['status'], 'geometry': geometry,
                      'finite_cases': len(finite), 'influence_counts': influence_counts,
                      'influence_cases': len(influences),
                      'constant_cutoffs': len(result['symbolic_and_constants']['constant_cutoffs']),
                      'theorem_size_covariances': len(result['theorem_size_covariances']),
                      'elapsed_seconds': monotonic()-started}, indent=2))


if __name__ == '__main__':
    main()
