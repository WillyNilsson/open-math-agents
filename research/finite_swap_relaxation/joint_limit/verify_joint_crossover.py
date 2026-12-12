#!/usr/bin/env python3
"""Exact certificates for the joint density/swap crossover proof.

These finite rational and symbolic checks support, rather than replace, the
arbitrary-size written argument. No numerical eigenvalue extrapolation.
Dependencies: Python and SymPy only; no network or other workspace files.
"""
from __future__ import annotations

from fractions import Fraction as F
from itertools import combinations
import json
from math import comb
from pathlib import Path
import sympy as sp

HERE = Path(__file__).resolve().parent


def generators(n, c, *, reservoir=True, active_only=False):
    states = list(range(1 if active_only else 0, 1 << n))
    index = {x: j for j, x in enumerate(states)}
    size = len(states)
    aa, bb, rr = sp.zeros(size), sp.zeros(size), sp.zeros(size)
    probabilities = []
    for row, x in enumerate(states):
        weight = c**x.bit_count()*(1-c)**(n-x.bit_count())
        if active_only:
            weight /= 1-(1-c)**n
        probabilities.append(weight)
        for i in range(n):
            if (i == 0 and reservoir) or (i > 0 and ((x >> (i-1)) & 1)):
                rate = 1-c if ((x >> i) & 1) else c
                target = x ^ (1 << i)
                aa[row, row] += rate
                aa[row, index[target]] -= rate
                if i == 0:
                    rr[row, row] += rate
                    rr[row, index[target]] -= rate
        for i in range(n-1):
            if ((x >> i) ^ (x >> (i+1))) & 1:
                target = x ^ (1 << i) ^ (1 << (i+1))
                bb[row, row] += 1
                bb[row, index[target]] -= 1
    counts = [x.bit_count() for x in states]
    count_values = list(range(1 if active_only else 0, n+1))
    uu = sp.zeros(size, len(count_values))
    for row, k in enumerate(counts):
        uu[row, count_values.index(k)] = 1
    averaging = sp.diag(*[sp.Rational(1, comb(n, k)) for k in count_values])*uu.T
    projection = uu*averaging
    return states, probabilities, aa, bb, rr, uu, averaging, projection


def swap_inverse_on_residual(bb, residual, counts):
    answer = sp.zeros(*residual.shape)
    for k in sorted(set(counts)):
        ids = [i for i, count in enumerate(counts) if count == k]
        block = bb.extract(ids, ids)
        right = residual.extract(ids, list(range(residual.cols)))
        assert sp.ones(1, len(ids))*right == sp.zeros(1, residual.cols)
        inverse = (block+sp.ones(len(ids))/len(ids)).inv()
        solution = inverse*right
        for row, original in enumerate(ids):
            for col in range(residual.cols):
                answer[original, col] = solution[row, col]
    return answer


def closed_block_checks():
    records = []
    for n in range(2, 7):
        for c in (sp.Rational(1, 4), sp.Rational(1, 2)):
            states, probabilities, aa, bb, _, uu, averaging, projection = generators(
                n, c, reservoir=False, active_only=True)
            weight = sp.diag(*probabilities)
            assert weight*aa == aa.T*weight
            assert weight*bb == bb.T*weight
            averaged = averaging*aa*uu
            expected = sp.zeros(n)
            for k in range(1, n+1):
                birth, death = c*k*(n-k)/n, (1-c)*k*(k-1)/n
                expected[k-1, k-1] = birth+death
                if k < n:
                    expected[k-1, k] = -birth
                if k > 1:
                    expected[k-1, k-2] = -death
            assert averaged == expected
            residual = aa*uu-uu*averaged
            assert projection*residual == sp.zeros(*residual.shape)
            solved = swap_inverse_on_residual(bb, residual, [x.bit_count() for x in states])
            cross = residual.T*weight*solved
            energy = uu.T*weight*aa*uu
            comparison = sp.Rational(4*n, 3)*energy-cross
            assert comparison == comparison.T
            assert comparison*sp.ones(n, 1) == sp.zeros(n, 1)
            # Fix the additive constant by setting u(1)=0. All leading minors
            # are positive, proving positive definiteness on this complement.
            reduced = comparison[1:, 1:]
            minors = [sp.factor(reduced[:j, :j].det()) for j in range(1, n)]
            assert all(value > 0 for value in minors)
            records.append(dict(N=n, c=str(c), active_states=len(states),
                                exact_cross_comparison_positive=True,
                                leading_principal_minors=[str(x) for x in minors]))
    return records


def symbolic_checks():
    n, k, c = sp.symbols('n k c', positive=True)
    q = 1-c
    birth = lambda j: c*j*(n-j)/n
    death = lambda j: q*j*(j-1)/n
    interior = birth(k)+death(k+1)-birth(k+1)*k/(k+2)-death(k)*(k+1)/(k-1)
    assert sp.factor(interior-c*(n+1)*k/(n*(k+2))) == 0
    boundary = birth(1)+death(2)-birth(2)/3
    assert sp.factor(boundary-c*(n+1)/(3*n)-2*q/n) == 0
    s, t = sp.symbols('s t', positive=True)
    cut = (1-s*s)/(1-s*s*t*t)*t+s*(1-t*t)/(1-s*s*t*t)
    assert sp.factor(cut-1+(1-s)*(1-t)/(1+s*t)) == 0
    eps = sp.symbols('epsilon', positive=True)
    root = sp.sqrt(c*c+4*c*eps)
    ratio = (c+2*eps-root)/(2*eps)
    endpoint = 1/(1-c+root)
    assert sp.simplify((1+2*eps)*endpoint-2*eps*endpoint*ratio-1) == 0
    assert sp.simplify((2*c+4*eps)*ratio-2*eps*(1+ratio**2)) == 0
    return dict(closed_gradient_rows=True, heterogeneous_cut_row=True,
                half_line_endpoint_and_bulk=True)


def quadratic_energy_checks():
    records = []
    for n in range(4, 8):
        pairs = list(combinations(range(n), 2))
        incidence = sp.zeros(n, len(pairs))
        raw = sp.Matrix([sp.Rational((3*i+5*j) % 7-3, 5) for i, j in pairs])
        for col, (i, j) in enumerate(pairs):
            incidence[i, col] = incidence[j, col] = 1
        projection = sp.eye(len(pairs))-incidence.T*(incidence*incidence.T).inv()*incidence
        zz = projection*raw
        assert incidence*zz == sp.zeros(n, 1)
        values = sp.Matrix([sum(zz[col]*((x >> i) & 1)*((x >> j) & 1)
                                for col, (i, j) in enumerate(pairs)) for x in range(1 << n)])
        for c in (sp.Rational(1, 4), sp.Rational(1, 2), sp.Rational(3, 4)):
            _, probabilities, aa, _, _, _, _, _ = generators(n, c)
            exact = (values.T*sp.diag(*probabilities)*aa*values)[0]
            v = c*(1-c)
            predicted = v*v*(2*c*(zz.T*zz)[0]
                +(1-c)*sum(zz[col]**2 for col, (i, _) in enumerate(pairs) if i == 0)
                +(1-2*c)*sum(zz[col]**2 for col, (i, j) in enumerate(pairs) if j == i+1))
            assert sp.factor(exact-predicted) == 0
            records.append(dict(N=n, c=str(c), exact_energy=str(exact)))
    return records


def reservoir_checks():
    records = []
    for n in range(1, 7):
        for c in (sp.Rational(1, 5), sp.Rational(1, 2)):
            states, probabilities, aa, bb, rr, _, _, projection = generators(n, c)
            weight = sp.diag(*probabilities)
            ff = sp.Matrix([x.bit_count()-n*c for x in states])
            raw_u0 = sp.Matrix([n*sp.harmonic(x.bit_count()) for x in states])
            residual = ff-aa*raw_u0
            assert projection*residual == sp.zeros(len(states), 1)
            bsol = swap_inverse_on_residual(bb, residual, [x.bit_count() for x in states])
            var = n*c*(1-c)
            coefficient = (residual.T*weight*bsol)[0]/var
            stationary = sp.ones(len(states), 1)*sp.Matrix(1, len(states), probabilities)
            for eps in (sp.Rational(1, 3), sp.Rational(1), sp.Rational(16)):
                lifetimes = [n+sp.Rational((i-1)*(2*n-i), 2)/eps for i in range(1, n+1)]
                linear = sp.Matrix([sum(lifetimes[i]*(((x >> i) & 1)-c)
                                        for i in range(n)) for x in states])
                assert (rr+eps*bb)*linear == ff
                reservoir_iat = sp.simplify((ff.T*weight*linear)[0]/var)
                envelope = n+sp.Rational((n-1)*(2*n-1), 6)/eps
                assert reservoir_iat == envelope
                # The actual full-model solve is independent of the comparison
                # formulas. Keep these dense exact solves through five sites.
                row = dict(N=n, c=str(c), epsilon=str(eps), exact_reservoir_IAT=str(envelope))
                if n <= 5:
                    full = (aa+eps*bb+stationary).inv()*ff
                    iat = sp.simplify((ff.T*weight*full)[0]/var)
                    excess = iat-(1-(1-c)**n)/c
                    assert 0 <= excess <= coefficient/eps
                    assert iat <= envelope
                    row.update(exact_full_IAT=str(iat),
                               all_rate_corrector_upper_checked=True)
                records.append(row)
    return records


def inhomogeneous_empty_set_checks():
    records = []
    for qs in ((sp.Rational(1, 4), sp.Rational(4, 9)),
               (sp.Rational(1, 4), sp.Rational(1, 9), sp.Rational(4, 9)),
               (sp.Rational(4, 9), sp.Rational(1, 4), sp.Rational(1, 9), sp.Rational(1, 4))):
        n = len(qs)
        size = 1 << n
        generator = sp.zeros(size)
        pi = sp.Matrix([sp.prod((1-qs[i]) if ((x >> i) & 1) else qs[i] for i in range(n))
                        for x in range(size)])
        for x in range(size):
            generator[x, x ^ 1] += qs[0] if x & 1 else 1-qs[0]
            for i in range(n-1):
                j = i+1
                if not (((x >> i) & 1) or ((x >> j) & 1)):
                    continue
                denominator = 1-qs[i]*qs[j]
                for bits in (1, 2, 3):
                    y = (x & ~(1 << i) & ~(1 << j)) | ((bits & 1) << i) | (((bits >> 1) & 1) << j)
                    if y != x:
                        probability = ((1-qs[i]) if bits & 1 else qs[i])*((1-qs[j]) if bits & 2 else qs[j])
                        generator[x, y] += probability/denominator
            generator[x, x] = -sum(generator[x, y] for y in range(size) if y != x)
        basis, dual = sp.zeros(size-1, size), sp.zeros(size-1)
        weights = []
        for subset in range(1, size):
            row = subset-1
            mean = sp.prod(qs[i] for i in range(n) if (subset >> i) & 1)
            weights.append(sp.sqrt(mean))
            for x in range(size):
                basis[row, x] = int((subset & x) == 0)-mean
            for i in range(n-1):
                j = i+1
                if ((subset >> i) & 1) == ((subset >> j) & 1):
                    continue
                inside, outside = (i, j) if ((subset >> i) & 1) else (j, i)
                denom = 1-qs[inside]*qs[outside]
                rate_up = (1-qs[inside])/denom
                rate_down = qs[inside]*(1-qs[outside])/denom
                larger = subset | (1 << outside)
                smaller = subset ^ (1 << inside)
                dual[row, larger-1] += rate_up
                if smaller:
                    dual[row, smaller-1] += rate_down
                dual[row, row] -= rate_up+rate_down
            if subset & 1:
                smaller = subset ^ 1
                if smaller:
                    dual[row, smaller-1] += qs[0]
                dual[row, row] -= 1
        assert sp.diag(*pi)*generator == generator.T*sp.diag(*pi)
        assert basis*pi == sp.zeros(size-1, 1)
        assert basis*generator.T == dual*basis
        weights = sp.Matrix(weights)
        rows = [sp.simplify((dual*weights)[i]/weights[i]) for i in range(size-1)]
        assert max(rows) <= -sp.Rational(1, 24)
        records.append(dict(blocks=n, q=[str(x) for x in qs],
                            maximum_weighted_row=str(max(rows))))
    return records


def main():
    result = dict(
        scope='Exact finite certificates for written joint-crossover and joint-error theorems; no formal proof-assistant or molecular-glass claim.',
        symbolic=symbolic_checks(),
        closed_block=closed_block_checks(),
        quadratic_energy=quadratic_energy_checks(),
        reservoir_and_finite_rate=reservoir_checks(),
        inhomogeneous_empty_set=inhomogeneous_empty_set_checks(),
        dependency={'sympy': sp.__version__},
        status='all exact checks passed',
    )
    (HERE/'joint_crossover_results.json').write_text(json.dumps(result, indent=2)+'\n')
    print(json.dumps({
        'status': result['status'],
        'closed_block_cross_matrix_cases':len(result['closed_block']),
        'quadratic_energy_cases':len(result['quadratic_energy']),
        'reservoir_cases':len(result['reservoir_and_finite_rate']),
        'full_model_finite_rate_cases':sum('exact_full_IAT' in x for x in result['reservoir_and_finite_rate']),
        'inhomogeneous_comparator_cases':len(result['inhomogeneous_empty_set']),
        'all_symbolic_identities':result['symbolic'],
    }, indent=2))


if __name__ == '__main__':
    main()
