#!/usr/bin/env python3
"""Exact finite and symbolic checks for the cluster-start weak-swap witness.

This verifies the actual finite-generator increments, polynomial expectation
and count covariance, symbolic bulk run moments, and separate exact Poisson
comparisons. It does not infer a thermodynamic theorem from numerical fitting.
Dependencies: standard library and SymPy. No network or workspace imports.
"""
from __future__ import annotations

from collections import Counter
from fractions import Fraction as F
import json
from pathlib import Path
import sympy as sp

HERE = Path(__file__).resolve().parent


def bits(x, n):
    return [(x >> i) & 1 for i in range(n)]


def anchors(eta):
    return [i+1 for i, value in enumerate(eta)
            if value and not (eta[i-1] if i else 1)]


def witness_direct(eta):
    marks = [value*(1-(eta[i-1] if i else 1))
             for i, value in enumerate(eta)]
    return sum(not any(marks[a:b+1])
               for a in range(len(eta)) for b in range(a, len(eta)))


def witness_gaps(eta):
    points = [0, *anchors(eta), len(eta)+1]
    return sum((b-a)*(b-a-1)//2 for a, b in zip(points, points[1:]))


def h(r, c):
    q = 1-c
    return sum(c**k*q**(r-k) for k in range(r+1))


def dh(r, c):
    q = 1-c
    return sum((k*c**(k-1)*q**(r-k) if k else 0)
               - ((r-k)*c**k*q**(r-k-1) if r-k else 0)
               for k in range(r+1))


def expected_witness(n, c):
    return sum((n-r)*h(r+1, c)+h(r, c) for r in range(1, n+1))


def covariance_formula(n, c):
    return c*(1-c)*sum((n-r)*dh(r+1, c)+dh(r, c)
                       for r in range(1, n+1))


def left_point(points, position):
    return max(a for a in points if a < position)


def right_point(points, position):
    return min(a for a in points if a > position)


def birth_increment(eta, i):
    """i is zero based; require an enabled birth at eta_i=0."""
    n = len(eta)
    if i == n-1 or not eta[i+1]:
        return 0
    position = i+2  # removed cluster start, now using one-based positions
    points = [0, *anchors(eta), n+1]
    assert position in points
    return ((position-left_point(points, position))
            * (right_point(points, position)-position))


def swap_increment(eta, i):
    """i is zero based, eta_i eta_(i+1)=10. Covers finite end bonds."""
    n = len(eta)
    a = eta[i-1] if i else 1
    b = eta[i+2] if i+2 < n else 0
    position = i+1
    points = [0, *anchors(eta), n+1]
    if (a, b) == (0, 0):
        left = position-left_point(points, position)
        right = right_point(points, position)-position
        return left-right+1, '00'
    if (a, b) == (0, 1):
        left = position-left_point(points, position)
        right = right_point(points, position+2)-(position+2)
        return left+right-1, '01'
    if (a, b) == (1, 0):
        left = position+1-left_point(points, position+1)
        right = right_point(points, position+1)-(position+1)
        return -left*right, '10'
    left = position+1-left_point(points, position+1)
    right = right_point(points, position+2)-(position+2)
    return right-left, '11'


def finite_checks():
    records = []
    increments = Counter()
    for n in range(1, 9):
        configurations = [bits(x, n) for x in range(1 << n)]
        values = [witness_direct(eta) for eta in configurations]
        assert all(value == witness_gaps(eta)
                   for eta, value in zip(configurations, values))
        for c in (F(1, 5), F(1, 4), F(2, 5), F(3, 5)):
            q = 1-c
            mean = second = kf = east = swap = F(0)
            local_east = local_swap = F(0)
            for x, eta in enumerate(configurations):
                k = sum(eta)
                probability = c**k*q**(n-k)
                value = values[x]
                mean += probability*value
                second += probability*value**2
                kf += probability*k*value
                for i in range(n):
                    if not eta[i] and (eta[i-1] if i else 1):
                        delta = values[x ^ (1 << i)]-value
                        predicted = birth_increment(eta, i)
                        assert delta == predicted, ('birth', n, x, i)
                        east += probability*c*delta**2
                        local_east += probability*c*predicted**2
                        increments['birth'] += 1
                for i in range(n-1):
                    if eta[i] and not eta[i+1]:
                        target = x ^ (1 << i) ^ (1 << (i+1))
                        delta = values[target]-value
                        predicted, case = swap_increment(eta, i)
                        assert delta == predicted, ('swap', n, x, i, case)
                        swap += probability*delta**2
                        local_swap += probability*predicted**2
                        increments['swap_'+case] += 1
            covariance = kf-n*c*mean
            variance = second-mean**2
            assert mean == expected_witness(n, c)
            assert covariance == covariance_formula(n, c)
            assert east == local_east and swap == local_swap
            assert covariance**2 <= n*c*q*variance
            if n >= 2:
                assert east > 0 and swap > 0
            records.append(dict(N=n, c=str(c), expectation=str(mean),
                                covariance=str(covariance), variance=str(variance),
                                East_energy=str(east), unit_swap_energy=str(swap)))
    return records, dict(increments)


def symbolic_checks():
    c = sp.symbols('c', positive=True)
    q = 1-c
    u1, u2 = 1/q, (1+c)/q**2
    z1, z2 = 1/c, (1+q)/c**2
    varu, varz = u2-u1**2, z2-z1**2
    m00 = u2-2*u1+1+2*varz
    m01 = 2*(varu+varz)+(2*(u1+z1)-1)**2
    m10 = (u2+2*u1+1)*(z2+2*z1+1)
    m11 = 2*varu+varz+(u1+z1-(u1+1))**2
    e_b = c*q**3*m00+c**2*q**2*m01+c**2*q**2*m10+c**3*q*m11
    e_a = c**3*q*(u2+2*u1+1)*(u2+z2+2*u1*z1)
    assert sp.factor(e_b-(2/(c*q)+4)) == 0
    assert sp.factor(e_a-c*(q*q+q+2)*(2-3*c*q)/q**3) == 0
    assert sp.factor((q**3/c-c**3/q)/(q-c)-(q/c+c/q)) == 0
    assert sp.factor(c*q*sp.diff(q/c+c/q, c)-(2*c-1)/(c*q)) == 0
    # Check the elementary gap-polynomial identities before any run moments.
    x, y = sp.symbols('x y')
    g = lambda d: d*(d-1)/2
    identities = [
        g(x+y)-g(x)-g(y)-x*y,
        g(x+1)+g(y-1)-g(x)-g(y)-(x-y+1),
        g(x+1)+g(y+1)-g(x)-g(2)-g(y)-(x+y-1),
        g(x)+g(y+1)-g(x+1)-g(y)-(y-x),
    ]
    assert all(sp.expand(identity) == 0 for identity in identities)
    assert sp.Rational(2048, 27)+sp.Rational(44, 3) < 128
    return dict(all_gap_increment_identities=True,
                geometric_East_coefficient=str(sp.factor(e_a)),
                geometric_swap_coefficient=str(sp.factor(e_b)),
                bulk_mean_and_count_covariance=True,
                universal_constant_128=True)


def full_poisson_comparisons():
    records = []
    for n in range(2, 6):
        size = 1 << n
        for c in (sp.Rational(1, 5), sp.Rational(1, 4)):
            q = 1-c
            probabilities = sp.Matrix([c**x.bit_count()*q**(n-x.bit_count())
                                       for x in range(size)])
            weight = sp.diag(*probabilities)
            ff = sp.Matrix([x.bit_count()-n*c for x in range(size)])
            witness = sp.Matrix([witness_direct(bits(x, n)) for x in range(size)])
            aa, bb = sp.zeros(size), sp.zeros(size)
            for x in range(size):
                eta = bits(x, n)
                for i in range(n):
                    if eta[i-1] if i else True:
                        rate = q if eta[i] else c
                        aa[x, x] += rate
                        aa[x, x ^ (1 << i)] -= rate
                for i in range(n-1):
                    if eta[i] != eta[i+1]:
                        bb[x, x] += 1
                        bb[x, x ^ (1 << i) ^ (1 << (i+1))] -= 1
            stationary = sp.ones(size, 1)*probabilities.T
            covariance = (ff.T*weight*witness)[0]
            for eps in (sp.Rational(1, 125), sp.Rational(1, 16), sp.Rational(1, 4)):
                operator = aa+eps*bb
                solution = (operator+stationary).inv()*ff
                iat = (ff.T*weight*solution)[0]/(n*c*q)
                energy = (witness.T*weight*operator*witness)[0]
                lower = covariance**2/(n*c*q*energy)
                assert 0 < lower <= iat
                records.append(dict(N=n, c=str(c), epsilon=str(eps),
                                    exact_count_IAT=str(iat),
                                    exact_cluster_witness_lower=str(lower)))
    return records


def main():
    finite, increments = finite_checks()
    result = {
        'scope': ('Exact finite checks of the cluster-start weak-swap witness; '
                  'thermodynamic conclusions use the written geometric-tail '
                  'and variational arguments. No full Lean or priority claim.'),
        'finite_cases': finite,
        'increment_comparisons': increments,
        'symbolic': symbolic_checks(),
        'full_Poisson_cases': full_poisson_comparisons(),
        'sympy': sp.__version__,
        'status': 'all exact checks passed',
    }
    (HERE/'cluster_start_results.json').write_text(json.dumps(result, indent=2)+'\n')
    print(json.dumps({
        'status': result['status'],
        'finite_expectation_covariance_energy_cases': len(finite),
        'local_increment_comparisons': increments,
        'full_Poisson_cases': len(result['full_Poisson_cases']),
        'symbolic_identities': result['symbolic'],
    }, indent=2))


if __name__ == '__main__':
    main()
