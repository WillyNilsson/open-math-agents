"""Exact certificates for the finite East chain's infinite-swap limit.

Run with Python 3 and SymPy. No other project file or private data is needed.
The arbitrary-N proof is in FAST_SWAP_EAST.md; finite checks do not replace it.
This solves a restricted stochastic model, not the glass-transition problem.
"""
from __future__ import annotations

import json
from pathlib import Path

import sympy as sp

ROOT = Path(__file__).resolve().parent


def reduced_generator(n, c):
    q = sp.zeros(n + 1)
    for k in range(n + 1):
        if k < n:
            q[k, k + 1] = c * (n - k) * (k + 1) / n
        if k:
            q[k, k - 1] = (1 - c) * k * k / n
        q[k, k] = -sum(q[k, j] for j in range(n + 1) if j != k)
    return q


def full_generators(n, c):
    """Row generators; site 0 has a permanently excited left neighbour."""
    size = 1 << n
    east, swap = sp.zeros(size), sp.zeros(size)
    counts = [x.bit_count() for x in range(size)]
    pi = sp.Matrix([c**k * (1 - c)**(n - k) for k in counts])
    for x in range(size):
        for i in range(n):
            if i == 0 or ((x >> (i - 1)) & 1):
                east[x, x ^ (1 << i)] += (1 - c) if ((x >> i) & 1) else c
        for i in range(n - 1):
            if ((x >> i) & 1) != ((x >> (i + 1)) & 1):
                swap[x, x ^ (1 << i) ^ (1 << (i + 1))] += 1
    for matrix in (east, swap):
        for x in range(size):
            matrix[x, x] = -sum(matrix[x, y] for y in range(size) if y != x)
    return east, swap, pi, counts


def integrated_time(q, pi, f):
    """Exact Poisson solve, with the stationary rank-one projector."""
    one = sp.ones(q.rows, 1)
    u = (-q + one * pi.T).inv() * f
    variance = (f.T * sp.diag(*pi) * f)[0]
    return sp.factor((f.T * sp.diag(*pi) * u)[0] / variance)


def symbolic_certificates():
    n, k = sp.symbols("N k", positive=True, integer=True)
    c = sp.symbols("c", positive=True)
    birth = lambda j: c * (n - j) * (j + 1) / n
    death = lambda j: (1 - c) * j**2 / n
    h = lambda j: 1 / ((j + 1) * (j + 2))
    # The k=0 Poisson equation is checked separately below in finite matrices.
    poisson = sp.factor(birth(k) * n / (k + 1) - death(k) * n / k)
    assert sp.simplify(poisson - (n * c - k)) == 0
    potential = sp.factor(birth(k) + death(k + 1)
                          - birth(k + 1) * h(k + 1) / h(k)
                          - death(k) * h(k - 1) / h(k))
    expected = (1 - c) / n + c * (n + 2) * (k + 1) / (n * (k + 3))
    assert sp.factor(potential - expected) == 0
    increment = sp.factor(expected.subs(k, k + 1) - expected)
    assert sp.factor(increment - 2 * c * (n + 2) / (n * (k + 3) * (k + 4))) == 0
    lower = sp.factor(expected.subs(k, 0))
    assert sp.factor(lower - (3 + c * (n - 1)) / (3 * n)) == 0
    # Detailed balance, after cancelling the binomial mass at k.
    ratio = (n - k) * c / ((k + 1) * (1 - c))
    assert sp.factor(birth(k) - ratio * death(k + 1)) == 0
    finite_rows = []
    for size in range(1, 9):
        q = reduced_generator(size, c)
        pi = sp.Matrix([sp.binomial(size, j) * c**j * (1 - c)**(size - j)
                        for j in range(size + 1)])
        f = sp.Matrix([j - size * c for j in range(size + 1)])
        u = sp.Matrix([size * sp.harmonic(j) for j in range(size + 1)])
        assert all(sp.factor(v) == 0 for v in -q * u - f)
        assert all(sp.factor(v) == 0 for v in pi.T * q)
        variance = size * c * (1 - c)
        tau = sp.factor((f.T * sp.diag(*pi) * u)[0] / variance)
        target = (1 - (1 - c)**size) / c
        assert sp.factor(tau - target) == 0
        gradient = sp.zeros(size, size + 1)
        for j in range(size):
            gradient[j, j] = -1
            gradient[j, j + 1] = 1
        edge = sp.zeros(size)
        for j in range(size):
            # The edge diagonal is -(b_j + d_{j+1}).
            edge[j, j] = -(c * (size - j) * (j + 1) / size
                           + (1 - c) * (j + 1)**2 / size)
            if j + 1 < size:
                edge[j, j + 1] = c * (size - j - 1) * (j + 2) / size
            if j:
                edge[j, j - 1] = (1 - c) * j**2 / size
        assert all(sp.factor(v) == 0 for v in gradient * q - edge * gradient)
        weights = sp.Matrix([sp.Rational(1, (j + 1) * (j + 2)) for j in range(size)])
        for j in range(size):
            vj = sp.factor((-edge * weights)[j] / weights[j])
            assert sp.factor(vj - expected.subs({n: size, k: j})) == 0
        finite_rows.append({"N": size, "tau_polynomial": str(tau)})
    return {"poisson_generator_action": str(poisson),
            "weighted_gradient_potential": str(expected),
            "potential_increment": str(increment),
            "gap_lower_bound": str(lower),
            "symbolic_N_1_through_8": finite_rows}


def exact_sector_averaging():
    rows = []
    for n in range(1, 9):
        sectors = [[] for _ in range(n + 1)]
        for x in range(1 << n):
            sectors[x.bit_count()].append(x)
        for k, states in enumerate(sectors):
            births = deaths = 0
            for x in states:
                for i in range(n):
                    if i == 0 or ((x >> (i - 1)) & 1):
                        if (x >> i) & 1:
                            deaths += 1
                        else:
                            births += 1
            assert sp.Rational(births, len(states)) == sp.Rational((n - k) * (k + 1), n)
            assert sp.Rational(deaths, len(states)) == sp.Rational(k * k, n)
            # Connectedness of every adjacent-swap sector, including singleton sectors.
            seen, stack = {states[0]}, [states[0]]
            while stack:
                x = stack.pop()
                for i in range(n - 1):
                    if ((x >> i) & 1) != ((x >> (i + 1)) & 1):
                        y = x ^ (1 << i) ^ (1 << (i + 1))
                        if y not in seen:
                            seen.add(y)
                            stack.append(y)
            assert seen == set(states)
        rows.append({"N": n, "states": 1 << n,
                     "all_sector_rates_and_connectivity_exact": True})
    return rows


def exact_finite_rate_checks():
    rows = []
    for n, c in [(2, sp.Rational(1, 10)), (3, sp.Rational(1, 5)),
                 (4, sp.Rational(1, 5))]:
        east, swap, pi, counts = full_generators(n, c)
        f = sp.Matrix([k - n * c for k in counts])
        assert swap * f == sp.zeros(len(counts), 1)
        assert pi.T * east == sp.zeros(1, len(counts))
        assert pi.T * swap == sp.zeros(1, len(counts))
        w = sp.diag(*pi)
        assert w * east == east.T * w
        assert w * swap == swap.T * w
        limit = (1 - (1 - c)**n) / c
        previous = None
        values = []
        for epsilon in (0, 1, 10, 100, 1000):
            tau = integrated_time(east + epsilon * swap, pi, f)
            assert tau > limit
            if previous is not None:
                assert tau < previous
            previous = tau
            values.append({"epsilon": epsilon, "tau_exact": str(tau),
                           "tau_decimal": float(tau),
                           "excess_above_limit": float(tau - limit)})
        rows.append({"N": n, "c": str(c), "tau_limit_exact": str(limit),
                     "tau_limit_decimal": float(limit), "values": values})
    return rows


def main():
    result = {
        "scope": "Fixed finite N first, then swap rate tends to infinity; not the glass landmark.",
        "dependencies": {"python": "3.10+", "sympy": sp.__version__},
        "symbolic_certificates": symbolic_certificates(),
        "sector_averaging": exact_sector_averaging(),
        "finite_swap_rate_exact_checks": exact_finite_rate_checks(),
        "N8_c_0_1_limit": str((1 - sp.Rational(9, 10)**8) / sp.Rational(1, 10)),
        "all_exact_assertions_passed": True,
    }
    (ROOT / "fast_swap_results.json").write_text(json.dumps(result, indent=2) + "\n")
    print(json.dumps({"all_exact_assertions_passed": True,
                      "N8_c_0_1_limit": result["N8_c_0_1_limit"],
                      "finite_rate_examples": [
                          {"N": row["N"], "c": row["c"],
                           "limit": row["tau_limit_decimal"],
                           "tau_at_epsilon_1000": row["values"][-1]["tau_decimal"]}
                          for row in result["finite_swap_rate_exact_checks"]]}, indent=2))


if __name__ == "__main__":
    main()
