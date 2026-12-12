#!/usr/bin/env python3
"""Exact checks for the finite cluster-start crossover theorem.

This verifies the documented finite calculations and symbolic inequalities.
It does not replace the arbitrary-size written run-domination proof, certify
novelty, or claim a full Lean formalization of this witness.

Research and code: ChatGPT. Project direction: Willy Nilsson.
"""
from __future__ import annotations

from fractions import Fraction as Q
from math import comb
from pathlib import Path
import json

import sympy as sp


def finite_mean_covariance(n, c):
    """Independent recurrence from H(z)=1/(1-z+c(1-c)z^2)."""
    q, p, d = 1 - c, c * (1 - c), 1 - 2 * c
    h, a = [Q(1), Q(1)], [Q(0), Q(0)]
    for r in range(2, n + 2):
        h.append(h[-1] - p * h[-2])
        a.append(a[-1] + d * h[-3] - p * a[-2])
    mean = sum((n-r)*h[r+1] + h[r] for r in range(1, n+1))
    covariance = -p * sum((n-r)*a[r+1] + a[r] for r in range(1, n+1))
    assert all(x >= 0 for x in a)
    return mean, covariance


def starts(n, state):
    return state & ~((state << 1) | 1) & ((1 << n) - 1)


def witness(n, state):
    marks, previous, value = starts(n, state), 0, 0
    while marks:
        bit = marks & -marks
        position = bit.bit_length()
        distance = position - previous
        value += distance * (distance - 1) // 2
        previous = position
        marks ^= bit
    distance = n + 1 - previous
    return value + distance * (distance - 1) // 2


def adjacent_marks(n, marks, position):
    left = (marks & ((1 << (position - 1)) - 1)).bit_length()
    right_bits = marks >> position
    right = (position + (right_bits & -right_bits).bit_length()
             if right_bits else n + 1)
    return left, right


def enumerate_coefficients(n):
    """Integer population polynomials, with direct actual-transition energy."""
    values = [witness(n, state) for state in range(1 << n)]
    mean, second = [0]*(n+1), [0]*(n+1)
    east = [[0]*(n+1) for _ in range(n)]
    swap = [{(a,b): [0]*(n+1) for a in range(2) for b in range(2)}
            for _ in range(n-1)]
    counts = dict(birth=0, swap=0, all_one_prefix_birth=0)
    mask = (1 << n)-1
    for state, f in enumerate(values):
        k = state.bit_count()
        mean[k] += f
        second[k] += f*f
        marks = starts(n, state)
        births = ((state << 1) | 1) & ~state & mask
        while births:
            bit = births & -births
            j = bit.bit_length()-1
            delta = values[state | bit] - f
            if j+1 < n and state & (1 << (j+1)):
                target = j+2
                left, right = adjacent_marks(n, marks, target)
                predicted = (target-left)*(right-target)
                if j >= 1 and (state & ((1 << j)-1)) == (1 << j)-1:
                    assert left == 0 and target-left == j+2
                    counts['all_one_prefix_birth'] += 1
            else:
                predicted = 0
            assert delta == predicted, ('birth',n,state,j,delta,predicted)
            east[j][k] += delta*delta
            counts['birth'] += 1
            births ^= bit
        moves = state & ~(state >> 1) & ((1 << (n-1))-1)
        while moves:
            bit = moves & -moves
            j = bit.bit_length()-1
            i = j+1  # physical site numbering
            a = 1 if j == 0 else (state >> (j-1)) & 1
            b = (state >> (j+2)) & 1 if j+2 < n else 0
            delta = values[state ^ (3 << j)] - f
            if (a,b) == (0,0):
                left, right = adjacent_marks(n, marks, i)
                predicted = (i-left) - (right-i-1)
            elif (a,b) == (0,1):
                left, _ = adjacent_marks(n, marks, i)
                _, right = adjacent_marks(n, marks, i+2)
                predicted = (i-left) + (right-i-2) - 1
            elif (a,b) == (1,0):
                left, right = adjacent_marks(n, marks, i+1)
                predicted = -(i+1-left)*(right-i-1)
            else:
                left, right = adjacent_marks(n, marks, i+2)
                predicted = (right-i-2)-(i+1-left)
            assert delta == predicted, ('swap',n,state,j,a,b,delta,predicted)
            swap[j][(a,b)][k] += delta*delta
            counts['swap'] += 1
            moves ^= bit
    return mean, second, east, swap, counts


def evaluate(coefficients, weights):
    return sum(Q(a)*w for a,w in zip(coefficients, weights))


def checked_finite_case(n, c, data):
    mean_coef, second_coef, east_coef, swap_coef, _ = data
    q, p, d = 1-c, c*(1-c), 1-2*c
    weights = [c**k*q**(n-k) for k in range(n+1)]
    assert sum(Q(comb(n,k))*weights[k] for k in range(n+1)) == 1
    mean = evaluate(mean_coef, weights)
    covariance = evaluate([k*x for k,x in enumerate(mean_coef)],weights)-n*c*mean
    variance = evaluate(second_coef,weights)-mean*mean
    assert (mean,covariance) == finite_mean_covariance(n,c)
    assert covariance <= 0
    assert -covariance >= n*d/p-d*(2-3*p)/(p*p)
    energy_a = Q(0)
    for j, coefficients in enumerate(east_coef):
        contribution = c*evaluate(coefficients,weights)
        if j == n-1:
            assert contribution == 0
        elif j == 0:
            assert contribution <= Q(32,3)
        else:
            assert contribution <= 32*c
        energy_a += contribution
    energy_b = Q(0)
    for j, cases in enumerate(swap_coef):
        total = Q(0)
        for (a,b), coefficients in cases.items():
            contribution = evaluate(coefficients,weights)
            if 1 <= j <= n-3:
                probability = c**(1+a+b)*q**(3-a-b)
                moment_bound = {(0,0):16,(0,1):18,(1,0):36,(1,1):10}[(a,b)]/c**2
                assert contribution <= probability*moment_bound
            elif j == 0:
                if a == 0:
                    assert contribution == 0
                elif b == 0:
                    assert contribution <= 12/c
                else:
                    assert contribution <= 9
            else:  # last bond, with no right outside bit
                assert b == 0 or contribution == 0
                if b == 0:
                    assert contribution <= (5/c if a == 0 else 12*c*c)
            total += contribution
        assert total <= 32/c
        energy_b += total
    assert energy_a <= 32*n*c+Q(32,3)
    assert energy_b <= 32*n/c
    variational_checks = []
    if n*c >= 4:
        assert -covariance >= Q(n,3)/c
        assert variance > 0
        for epsilon in [c*c,c,Q(1)]:
            energy = energy_a+epsilon*energy_b
            quotient = covariance**2/(n*p*energy)
            assert quotient >= 1/(312*c**4+288*epsilon*c*c)
            assert quotient >= 1/(600*epsilon*c*c)
            assert energy/variance <= 312*c**4+288*epsilon*c*c
            variational_checks.append({'epsilon':str(epsilon),
                'actual_witness_IAT_lower_bound':str(quotient),
                'claimed_bound':str(1/(600*epsilon*c*c)),
                'actual_witness_gap_upper_bound':str(energy/variance)})
    return {'N':n,'c':str(c),'mean':str(mean),'covariance':str(covariance),
            'East_energy':str(energy_a),'unit_swap_energy':str(energy_b),
            'all_finite_bounds_passed':True,'variational_checks':variational_checks}


def bernstein_certificate(polynomial,c):
    """Exact nonnegative Bernstein coefficients on 0<=c<=1/4."""
    t = sp.Symbol('t')
    poly = sp.Poly(sp.expand(polynomial.subs(c,t/4)),t)
    degree = poly.degree()
    coefficients = [sp.expand(poly.as_expr()).coeff(t,i) for i in range(degree+1)]
    bernstein = [sp.factor(sum(coefficients[i]*sp.binomial(k,i)/sp.binomial(degree,i)
                              for i in range(k+1))) for k in range(degree+1)]
    assert all(x >= 0 for x in bernstein),(polynomial,bernstein)
    return [str(x) for x in bernstein]


def symbolic_checks():
    c,z,x = sp.symbols('c z x')
    q,p,d = 1-c,c*(1-c),1-2*c
    generating = 1/((1-c*z)*(1-q*z))
    a_sum = -sp.diff(generating.subs(z,1)-2,c)
    weighted_h = sp.diff(generating,z).subs(z,1)-generating.subs(z,1)+1
    assert sp.simplify(a_sum-d/p**2) == 0
    assert sp.simplify(weighted_h-(1/p**2-3/p+1)) == 0
    assert sp.simplify(-sp.diff(weighted_h,c)-d*(2-3*p)/p**3) == 0
    for r in range(21):
        h = sum(c**k*q**(r-k) for k in range(r+1))
        even = sum(sp.binomial(r+1,2*j+1)*d**(2*j)
                   for j in range(r//2+1))/2**r
        assert sp.expand(h-even) == 0
    covariance_poly = 2-7*c-7*c*c+18*c**3
    assert sp.cancel(12*q*q*(d/q*(1-(2-3*p)/(4*q))-sp.Rational(1,3))-
                     covariance_poly) == 0
    assert sp.expand(covariance_poly.subs(c,(1-x)/4)-
                     (3+57*x+4*x*x+9*x*x*(1-x))/32) == 0
    mean_u,second_u = 1/q,(1+c)/q**2
    mean_w,second_w = 1/c,(2-c)/c**2
    moments = {
      'U_plus_2':(second_u+4*mean_u+4,12),
      'U_plus_1':(second_u+2*mean_u+1,6),
      'W_plus_1':(second_w+2*mean_w+1,3/c**2),
      'U_plus_Z_plus_1':(second_u+second_w+1+2*mean_u*mean_w+2*mean_u+2*mean_w,5/c**2),
      'V_plus_W':(second_u+second_w+2*mean_u*mean_w,4/c**2),
      'q_times_V_plus_W':(q*(second_u+second_w+2*mean_u*mean_w),sp.Rational(8,3)/c**2),
    }
    certs = {}
    for name,(actual,bound) in moments.items():
        positive_multiplier = c*c*q*q
        polynomial = sp.cancel((bound-actual)*positive_multiplier)
        assert sp.denom(polynomial) == 1 or sp.denom(polynomial).is_Rational
        certs[name]=bernstein_certificate(sp.expand(polynomial),c)
    certs['covariance_polynomial']=bernstein_certificate(covariance_poly,c)
    assert sp.Rational(241,8) < 32
    assert (sp.Rational(104,3)+32)*9 == 600
    assert sp.Rational(104,3)*9 == 312 and 32*9 == 288
    return {'finite_even_polynomial_identities_through_degree':20,
            'exact_series_and_covariance_identities':True,
            'Bernstein_nonnegative_coefficient_certificates':certs,
            'final_constants':True}


def main():
    rows=[]
    increment_counts=dict(birth=0,swap=0,all_one_prefix_birth=0)
    for n in list(range(1,11))+[12,16]:
        data=enumerate_coefficients(n)
        for name,value in data[-1].items():increment_counts[name]+=value
        for c in [Q(1,4),Q(1,5),Q(1,8),Q(1,16)]:
            rows.append(checked_finite_case(n,c,data))
    long_covariances=[]
    for n in [16,24,32,48,64,96,128,256]:
        for c in [Q(1,4),Q(1,8),Q(1,16),Q(1,32)]:
            if n*c < 4:continue
            _,covariance=finite_mean_covariance(n,c)
            assert -covariance >= Q(n,3)/c
            long_covariances.append({'N':n,'c':str(c),
                'minus_covariance_in_units_N_over_c':str(-covariance*c/n)})
    result={'status':'all exact checks passed',
            'finite_configuration_cases':len(rows),
            'distinct_transition_checks_before_density_evaluation':increment_counts,
            'long_chain_finite_covariance_cases':len(long_covariances),
            'direct_variational_cases_at_Nc_at_least_4':sum(len(r['variational_checks']) for r in rows),
            'symbolic':symbolic_checks(),
            'cases':rows,'long_covariance_cases':long_covariances,
            'scope':'Exact finite and symbolic support for the written finite-size theorem; no full Lean or novelty claim.'}
    target=Path(__file__).with_name('finite_cluster_start_results.json')
    target.write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps({k:v for k,v in result.items() if k not in ['cases','long_covariance_cases']},indent=2))


if __name__=='__main__':
    main()
