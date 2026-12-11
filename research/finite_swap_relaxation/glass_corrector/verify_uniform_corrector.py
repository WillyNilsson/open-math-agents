#!/usr/bin/env python3
"""Independent checks for UNIFORM_FAST_SWAP_CORRECTOR.md.

Exact rational checks: residual identities, slice moments, harmonic graph
corrector, local flows, and full-generator Poisson solutions at small sizes.
Floating diagnostics: resolvents and the large-N expansion coefficient.
The all-size uniform theorem is the written proof, not an extrapolation from
these examples. Dependencies: Python 3, SymPy, NumPy, SciPy.
"""
from __future__ import annotations

from collections import defaultdict
from fractions import Fraction as F
from itertools import combinations, product
import json
import math
from pathlib import Path

import numpy as np
import scipy
from scipy.sparse import coo_matrix, eye as sparse_eye
from scipy.sparse.linalg import spsolve
from scipy.stats import binom
import sympy as sp


HERE = Path(__file__).resolve().parent


def inner_pi(x, y, probabilities):
    return sum(p*a*b for p, a, b in zip(probabilities, x, y))


def full_operators(n, c):
    states = list(product((0, 1), repeat=n))
    index = {x: j for j, x in enumerate(states)}
    size = len(states)
    aa, bb = sp.zeros(size), sp.zeros(size)
    probabilities = [c**sum(x)*(1-c)**(n-sum(x)) for x in states]
    for row, x in enumerate(states):
        for i in range(n):
            if i == 0 or x[i-1]:
                y = list(x)
                y[i] = 1-y[i]
                rate = c if not x[i] else 1-c
                aa[row, row] += rate
                aa[row, index[tuple(y)]] -= rate
        for i in range(n-1):
            if x[i] != x[i+1]:
                y = list(x)
                y[i], y[i+1] = y[i+1], y[i]
                bb[row, row] += 1
                bb[row, index[tuple(y)]] -= 1
    counts = [sum(x) for x in states]
    pp = sp.zeros(size)
    for row, k in enumerate(counts):
        for col, j in enumerate(counts):
            if j == k:
                pp[row, col] = sp.Rational(1, math.comb(n, k))
    return states, probabilities, aa, bb, pp


def pair_data(n, exact=True):
    pairs = list(combinations(range(n), 2))
    index = {pair: j for j, pair in enumerate(pairs)}
    rows, cols, values = [], [], []
    diagonal = [0]*len(pairs)
    for row, pair in enumerate(pairs):
        occupied = set(pair)
        for i in pair:
            for step in (-1, 1):
                j = i+step
                if 0 <= j < n and j not in occupied:
                    target = tuple(sorted((occupied-{i}) | {j}))
                    rows.append(row)
                    cols.append(index[target])
                    values.append(-1)
                    diagonal[row] += 1
    for i, d in enumerate(diagonal):
        rows.append(i)
        cols.append(i)
        values.append(d)
    if exact:
        bb = sp.zeros(len(pairs))
        for i, j, v in zip(rows, cols, values):
            bb[i, j] += v
        mm = sp.zeros(n, len(pairs))
        for col, (i, j) in enumerate(pairs):
            mm[i, col] = mm[j, col] = 1
        inverse_gram = (sp.eye(n)-sp.ones(n)/(2*(n-1)))/(n-2)
        projection = sp.eye(len(pairs))-mm.T*inverse_gram*mm
        q = sp.Matrix([int(j == i+1) for i, j in pairs])
        w = sp.Matrix([
            int(j == i+1)-sp.Rational(int(0 < i < n-1)+int(0 < j < n-1), n-2)
            for i, j in pairs
        ])
        return pairs, bb, mm, projection, q, w
    bb = coo_matrix((values, (rows, cols)), shape=(len(pairs), len(pairs))).tocsr()
    w = np.array([
        int(j == i+1)-(int(0 < i < n-1)+int(0 < j < n-1))/(n-2)
        for i, j in pairs
    ], dtype=float)
    return pairs, bb, w


def moments_exact(n, c):
    fn = sp.Rational(0)
    m11 = sp.Rational(0)
    mnn = sp.Rational(0)
    m1n = sp.Rational(0)
    first_moment = sp.Rational(0)
    for k in range(1, n):
        probability = math.comb(n, k)*c**k*(1-c)**(n-k)
        alpha = n*(k+1-c)/(k*(k+1))
        beta = n*c/(k+1)
        lam = sp.Rational(k-1, n-2)
        ell1 = -alpha*(1-lam)
        elln = alpha*lam-beta
        sigma1 = sp.Rational(k*(n-k), n*(n-1))
        sigma2 = (sp.Rational(k*(k-1)*(n-k)*(n-k-1),
                              n*(n-1)*(n-2)*(n-3)) if n >= 4 else 0)
        fn += probability*alpha**2*sigma2
        first_moment += probability*alpha*sigma2
        m11 += probability*sigma1*ell1**2
        mnn += probability*sigma1*elln**2
        m1n += probability*sigma1*ell1*elln
    return tuple(map(sp.simplify, (fn, m11, mnn, m1n, first_moment)))


def expansion_exact(n, c):
    if n == 1:
        return sp.Rational(0)
    if n == 2:
        return (1-c)**2/2
    fn, m11, mnn, m1n, _ = moments_exact(n, c)
    gn = sp.Rational((n-1)*(2*n-1), 6*n)
    jn = -sp.Rational(n*n-1, 6*n)
    quad = fn*sp.Rational((n-1)*(n-3), 6)
    return sp.simplify((quad+gn*(m11+mnn)+2*jn*m1n)/(n*c*(1-c)))


graph_checks = []
for n in range(4, 11):
    pairs, bb, mm, projection, q, w = pair_data(n)
    distance = sp.Matrix([j-i for i, j in pairs])
    assert mm*w == sp.zeros(n, 1)
    assert projection*q == w
    assert projection**2 == projection
    assert projection*bb == bb*projection
    corrector = -projection*distance/2
    assert bb*corrector == w
    assert (w.T*corrector)[0] == sp.Rational((n-1)*(n-3), 6)
    assert (w.T*w)[0] == n-3
    graph_checks.append(dict(N=n, pairs=len(pairs),
                             exact_swap_poisson_energy=str((w.T*corrector)[0])))


# Enumerate the actual conditional laws, independently of the moment formulas.
slice_checks = []
for n in range(3, 9):
    pairs = list(combinations(range(n), 2))
    w = [F(int(j == i+1))-F(int(0 < i < n-1)+int(0 < j < n-1), n-2)
         for i, j in pairs]
    for c in (F(1, 3), F(1, 7)):
        grouped = defaultdict(list)
        for x in product((0, 1), repeat=n):
            k = sum(x)
            qh = sum(weight*x[i]*x[j] for weight, (i, j) in zip(w, pairs))
            e1, en = F(x[0])-F(k, n), F(x[-1])-F(k, n)
            if k == 0:
                residual = F(0)
            else:
                alpha = n*(k+1-c)/(k*(k+1))
                beta = n*c/(k+1)
                deaths = x[0]+sum(x[i]*x[i+1] for i in range(n-1))
                residual = k-alpha*deaths-beta*x[-1]
                lam = F(k-1, n-2)
                assert residual == -alpha*qh-alpha*(1-lam)*e1+(alpha*lam-beta)*en
            grouped[k].append((qh, e1, en, residual))
        for k, values in grouped.items():
            average = lambda function: sum(function(row) for row in values)/len(values)
            assert average(lambda row: row[0]) == 0
            assert average(lambda row: row[0]*row[1]) == 0
            assert average(lambda row: row[0]*row[2]) == 0
            assert average(lambda row: row[3]) == 0
            sigma1 = F(k*(n-k), n*(n-1))
            assert average(lambda row: row[1]**2) == sigma1*F(n-1, n)
            assert average(lambda row: row[1]*row[2]) == -sigma1/F(n)
            if n >= 4:
                sigma2 = F(k*(k-1)*(n-k)*(n-k-1), n*(n-1)*(n-2)*(n-3))
                assert average(lambda row: row[0]**2) == sigma2*sum(weight**2 for weight in w)
        fn, m11, mnn, _, first_moment = moments_exact(n, sp.Rational(c.numerator, c.denominator))
        assert fn <= sp.Rational(n, n-1)
        assert m11+mnn <= 4/sp.Rational(c.numerator, c.denominator)
        assert first_moment <= 1
        slice_checks.append(dict(N=n, c=str(c), configurations=2**n))


# Explicit local flows: their divergences, disjoint edges and norm bounds.
flow_checks = []
for n in range(4, 33):
    pairs = list(combinations(range(n), 2))
    index = {pair: j for j, pair in enumerate(pairs)}
    for length in range(1, n//2+1):
        target = [F(0)]*len(pairs)
        divergence = [F(0)]*len(pairs)
        source = [F(int(j == i+1)) for i, j in pairs]
        used_edges = set()
        energy = F(0)
        for i in range(n-1):
            path = ([(i, i+d) for d in range(1, length+1)]
                    if i < n//2
                    else [(i+1-d, i+1) for d in range(1, length+1)])
            for vertex in path:
                target[index[vertex]] += F(1, length)
            for j in range(1, length):
                before, after = index[path[j-1]], index[path[j]]
                edge = tuple(sorted((before, after)))
                assert edge not in used_edges
                used_edges.add(edge)
                flow = F(length-j, length)
                divergence[before] += flow
                divergence[after] -= flow
                energy += flow*flow
        assert divergence == [a-b for a, b in zip(source, target)]
        assert max(target) <= F(2, length)
        assert sum(x*x for x in target) <= F(2*(n-1), length)
        assert energy == F((n-1)*(length-1)*(2*length-1), 6*length)
        assert energy <= (n-1)*length
    flow_checks.append(dict(N=n, tested_lengths=n//2))


full_checks = []
for n in range(1, 6):
    c = sp.Rational(1, 3)
    states, probabilities, aa, bb, pp = full_operators(n, c)
    size = len(states)
    ff = sp.Matrix([sum(x)-n*c for x in states])
    raw_u = sp.Matrix([n*sp.harmonic(sum(x)) for x in states])
    mean_u = sum(probabilities[j]*raw_u[j] for j in range(size))
    u0 = raw_u-sp.ones(size, 1)*mean_u
    residual = ff-aa*u0
    assert pp*residual == sp.zeros(size, 1)
    var = n*c*(1-c)
    fast = (1-(1-c)**n)/c
    assert inner_pi(ff, u0, probabilities)/var == fast
    coefficient = sp.simplify(inner_pi(residual, (bb+pp).inv()*residual, probabilities)/var)
    assert coefficient == expansion_exact(n, c)
    stationary_projection = sp.ones(size, 1)*sp.Matrix(1, size, probabilities)
    for eps in (sp.Rational(1), sp.Rational(10)):
        hh = aa+eps*bb
        inverse = (hh+stationary_projection).inv()
        iat = sp.simplify(inner_pi(ff, inverse*ff, probabilities)/var)
        excess = sp.simplify(inner_pi(residual, inverse*residual, probabilities)/var)
        assert iat-fast == excess and excess >= 0
        full_checks.append(dict(N=n, c=str(c), epsilon=str(eps), iat=str(iat),
                                fast_iat=str(fast), excess=str(excess),
                                exact_inverse_swap_coefficient=str(coefficient)))


# Symbolic check of the reflected half-line endpoint Green function.
eps_symbol = sp.symbols("epsilon", positive=True)
root = sp.sqrt(1+4*eps_symbol)
ratio = (1+2*eps_symbol-root)/(2*eps_symbol)
endpoint = 1/(1+root)
assert sp.simplify((2+2*eps_symbol)*endpoint-2*eps_symbol*endpoint*ratio-1) == 0
assert sp.simplify((2+4*eps_symbol)*ratio-2*eps_symbol*(1+ratio**2)) == 0


resolvent_diagnostics = []
for n in (4, 8, 16, 32, 64):
    pairs, bb, w = pair_data(n, exact=False)
    for eps in (1., 16., 256.):
        operator = 2*sparse_eye(len(pairs), format="csr")+eps*bb
        solution = spsolve(operator, w)
        relative_residual = float(np.linalg.norm(operator@solution-w)/np.linalg.norm(w))
        assert relative_residual < 1e-9
        value = float(w@solution)
        bound = 4*(n-1)/math.sqrt(2*eps)
        assert value <= bound+1e-10
        resolvent_diagnostics.append(dict(N=n, epsilon=eps,
             quadratic_resolvent_per_site=value/n, proved_uniform_bound_per_site=bound/n,
             relative_linear_solve_residual=relative_residual,
             half_line_limit_lower_value=1/(1+math.sqrt(1+4*eps))))


expansion_diagnostics = []
c = .3
for n in (16, 64, 256, 1024):
    k = np.arange(1, n, dtype=float)
    probabilities = binom.pmf(k, n, c)
    alpha = n*(k+1-c)/(k*(k+1))
    beta = n*c/(k+1)
    lam = (k-1)/(n-2)
    ell1, elln = -alpha*(1-lam), alpha*lam-beta
    sigma1 = k*(n-k)/(n*(n-1))
    sigma2 = k*(k-1)*(n-k)*(n-k-1)/(n*(n-1)*(n-2)*(n-3))
    fn = np.sum(probabilities*alpha**2*sigma2)
    m11 = np.sum(probabilities*sigma1*ell1**2)
    mnn = np.sum(probabilities*sigma1*elln**2)
    m1n = np.sum(probabilities*sigma1*ell1*elln)
    gn = (n-1)*(2*n-1)/(6*n)
    jn = -(n*n-1)/(6*n)
    coefficient = (fn*(n-1)*(n-3)/6+gn*(m11+mnn)+2*jn*m1n)/(n*c*(1-c))
    expansion_diagnostics.append(dict(N=n, c=c, coefficient_per_site=float(coefficient/n),
                                      predicted_limit=(1-c)/(6*c)))


out = dict(
    status="all exact checks and separate floating diagnostics passed",
    scope="Written all-size theorem; finite checks are not a formal proof-assistant certificate or a glass-landmark solution",
    gap_input="Companion uniform gap: g=delta_c*lambda_minus(c,epsilon/2)",
    uniform_error_bound="(4c+4pi/3)/(c^2*(1-c)*sqrt(g*epsilon/2))",
    thermodynamic_lower_bound="(1-c)/(c*(1+sqrt(1+4*epsilon)))",
    optimal_worst_size_exponent="epsilon^(-1/2), fixed 0<c<1",
    fixed_size_expansion_limit="a_N(c)/N -> (1-c)/(6c)",
    exact_pair_graph_checks=graph_checks,
    exact_slice_checks=slice_checks,
    exact_flow_checks=flow_checks,
    exact_full_generator_checks=full_checks,
    half_line_green_identity="exact symbolic verification passed",
    floating_pair_resolvents=resolvent_diagnostics,
    floating_expansion_coefficients=expansion_diagnostics,
    dependencies=dict(sympy=sp.__version__, numpy=np.__version__, scipy=scipy.__version__),
)
(HERE/"uniform_corrector_results.json").write_text(json.dumps(out, indent=2)+"\n")
print(json.dumps({
    "status": out["status"],
    "exact_pair_graph_sizes": [row["N"] for row in graph_checks],
    "exact_slice_models": len(slice_checks),
    "local_flow_models": sum(row["tested_lengths"] for row in flow_checks),
    "full_generator_comparisons": len(full_checks),
    "expansion_coefficients": expansion_diagnostics,
    "output": str(HERE/"uniform_corrector_results.json"),
}, indent=2))
