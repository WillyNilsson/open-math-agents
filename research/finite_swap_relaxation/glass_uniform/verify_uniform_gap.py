"""Exact certificates for the finite-swap uniform spectral-gap comparison.

Dependencies: Python 3.10+ and SymPy. No other workspace files or network.
The arbitrary-graph and infinite-volume proofs are in UNIFORM_GAP_COMPARISON.md.
Finite exact checks below are verification aids, not extrapolated proofs.
"""
from __future__ import annotations

import json
from pathlib import Path

import sympy as sp

ROOT = Path(__file__).resolve().parent


def zero_matrix(matrix):
    return all(sp.simplify(entry) == 0 for entry in matrix)


def local_symbolic_certificate():
    c, epsilon, z = sp.symbols("c epsilon z", positive=True)
    q = 1 - c
    psi = sp.Matrix([sp.sqrt(q), sp.sqrt(c)])
    v = sp.Matrix([sp.sqrt(c), -sp.sqrt(q)])
    heatbath = v * v.T
    occupied = sp.diag(0, 1)
    swap = sp.Matrix([[1, 0, 0, 0], [0, 0, 1, 0],
                      [0, 1, 0, 0], [0, 0, 0, 1]])
    h = sp.kronecker_product(occupied, heatbath) + epsilon * (sp.eye(4) - swap)
    empty = sp.Matrix([1, 0, 0, 0])
    u = sp.Matrix([0, sp.sqrt(q), sp.sqrt(q), sp.sqrt(c)]) / sp.sqrt(2 - c)
    projector = sp.eye(4) - empty * empty.T - u * u.T
    assert zero_matrix(projector * projector - projector)
    assert sp.simplify(sp.trace(projector) - 2) == 0
    assert zero_matrix(h * empty)
    assert zero_matrix(h * sp.kronecker_product(psi, psi))
    assert zero_matrix(h * projector - h)
    assert zero_matrix(projector * h - h)
    expected_characteristic = z**2 * (z**2 - (1 + 2 * epsilon) * z
                                      + epsilon * (2 - c))
    assert sp.simplify(h.charpoly(z).as_expr().subs(h.charpoly(z).gen, z)
                       - expected_characteristic) == 0
    antisymmetric = sp.Matrix([0, 1, -1, 0]) / sp.sqrt(2)
    range_vector = sp.kronecker_product(sp.Matrix([0, 1]), v)
    assert sp.simplify((range_vector.T * antisymmetric)[0]**2 - c / 2) == 0
    r, birth = q / (2 - c), c / (2 - c)
    pair = sp.zeros(4)
    for x, y, rate in [(1, 2, r), (2, 1, r),
                       (1, 3, birth), (2, 3, birth),
                       (3, 1, r), (3, 2, r)]:
        pair[x, y] += rate
    for x in range(4):
        pair[x, x] = -sum(pair[x, y] for y in range(4) if x != y)
    weight = sp.diag(q, sp.sqrt(c) * sp.sqrt(q),
                     sp.sqrt(c) * sp.sqrt(q), c)
    assert zero_matrix(-weight * pair * weight.inv() - projector)
    # Pure algebraic form of the weighted dual row calculation.
    s = sp.symbols("s", positive=True)
    R = 1 / (1 + s**2)
    cut_row = R * s + (s**2 * R) / s - (R + s**2 * R)
    boundary_row = (s**2 * R) / s - R
    delta = (1 - s)**2 / (1 + s**2)
    assert sp.factor(cut_row + delta) == 0
    assert sp.factor(boundary_row + delta + s * (1 - s) / (1 + s**2)) == 0
    return {
        "characteristic_polynomial": str(expected_characteristic),
        "squared_overlap": "c/2",
        "nonzero_local_eigenvalue_product": "epsilon*(2-c)",
        "projector_and_comparator_identical": True,
        "cut_row_sum": str(sp.factor(cut_row)),
        "boundary_row_sum": str(sp.factor(boundary_row)),
        "all_symbolic_assertions_passed": True,
    }


def finish_generator(matrix):
    for x in range(matrix.rows):
        matrix[x, x] = -sum(matrix[x, y] for y in range(matrix.cols) if y != x)
    return matrix


def build_generators(n, oriented_edges, anchor, c, epsilon):
    size = 1 << n
    q = 1 - c
    original, comparator = sp.zeros(size), sp.zeros(size)
    r, birth = q / (2 - c), c / (2 - c)
    for state in range(size):
        # The original reservoir has unit heat-bath clock; the comparator
        # reservoir has clock 1/(2-c).
        target = state ^ (1 << anchor)
        original[state, target] += q if ((state >> anchor) & 1) else c
        comparator[state, target] += r if ((state >> anchor) & 1) else birth
        for tail, head in oriented_edges:
            tail_bit, head_bit = (state >> tail) & 1, (state >> head) & 1
            if tail_bit:
                original[state, state ^ (1 << head)] += q if head_bit else c
            if tail_bit != head_bit:
                exchanged = state ^ (1 << tail) ^ (1 << head)
                original[state, exchanged] += epsilon
                comparator[state, exchanged] += r
                empty_site = head if tail_bit else tail
                comparator[state, state ^ (1 << empty_site)] += birth
            elif tail_bit:
                comparator[state, state ^ (1 << tail)] += r
                comparator[state, state ^ (1 << head)] += r
    finish_generator(original)
    finish_generator(comparator)
    pi = sp.Matrix([c**state.bit_count() * q**(n - state.bit_count())
                    for state in range(size)])
    return original, comparator, pi


def empty_set_dual(n, edges, anchor, c):
    size = 1 << n
    q = 1 - c
    R, r = 1 / (2 - c), q / (2 - c)
    dual = sp.zeros(size - 1)
    functions = sp.zeros(size - 1, size)
    weights = []
    for subset in range(1, size):
        row = subset - 1
        weights.append(q**sp.Rational(subset.bit_count(), 2))
        for state in range(size):
            functions[row, state] = int((subset & state) == 0) - q**subset.bit_count()
        for u, v in edges:
            in_u, in_v = (subset >> u) & 1, (subset >> v) & 1
            if in_u == in_v:
                continue
            inside, outside = (u, v) if in_u else (v, u)
            larger = subset | (1 << outside)
            smaller = subset ^ (1 << inside)
            dual[row, larger - 1] += R
            if smaller:  # phi_empty=0: omit, rather than invent, this state.
                dual[row, smaller - 1] += r
            dual[row, row] -= R + r
        if (subset >> anchor) & 1:
            smaller = subset ^ (1 << anchor)
            if smaller:
                dual[row, smaller - 1] += r
            dual[row, row] -= R
    return functions, dual, sp.Matrix(weights)


def exact_graph_checks():
    cases = [(f"path_{n}", n, [(i, i + 1) for i in range(n - 1)], 0)
             for n in range(1, 6)]
    cases += [
        ("reversed_path_4", 4, [(1, 0), (2, 1), (3, 2)], 3),
        ("cycle_4", 4, [(0, 1), (1, 2), (2, 3), (3, 0)], 2),
        ("inward_star_5", 5, [(i, 0) for i in range(1, 5)], 1),
        ("mixed_triangle_3", 3, [(0, 1), (2, 1), (2, 0)], 0),
        ("bow_tie_5", 5, [(0, 1), (1, 2), (2, 0), (0, 3), (3, 4), (4, 0)], 4),
    ]
    # Square rational q makes every weighted row check rational, not floating.
    parameters = [(sp.Rational(19, 100), sp.Rational(1, 3)),
                  (sp.Rational(3, 4), sp.Rational(5, 2))]
    records = []
    for name, n, edges, anchor in cases:
        for c, epsilon in parameters:
            original, comparator, pi = build_generators(n, edges, anchor, c, epsilon)
            stationary_weight = sp.diag(*pi)
            for generator in (original, comparator):
                assert generator * sp.ones(generator.rows, 1) == sp.zeros(generator.rows, 1)
                assert pi.T * generator == sp.zeros(1, generator.rows)
                assert stationary_weight * generator == generator.T * stationary_weight
            functions, dual, weights = empty_set_dual(n, edges, anchor, c)
            assert functions * pi == sp.zeros(functions.rows, 1)
            assert functions * comparator.T == dual * functions
            # Centering the tensor monomial basis does not change its full
            # determinant. Checking it also catches indexing errors.
            augmented = sp.ones(1, 1 << n).col_join(functions)
            assert abs(augmented.det()) == 1
            assert all(dual[i, j] >= 0 for i in range(dual.rows)
                       for j in range(dual.cols) if i != j)
            delta = (1 - sp.sqrt(1 - c))**2 / (2 - c)
            scaled_rows = [(dual * weights)[i] / weights[i] for i in range(dual.rows)]
            assert all(sp.simplify(value + delta) <= 0 for value in scaled_rows)
            records.append({
                "graph": name, "vertices": n, "oriented_edges": edges,
                "reservoir_vertex": anchor, "c": str(c), "epsilon": str(epsilon),
                "states": 1 << n,
                "comparator_gap_lower": str(delta),
                "largest_scaled_dual_row_sum": str(max(scaled_rows)),
                "simple_original_gap_lower": str(epsilon * c**2 / (4 * (1 + 2 * epsilon))),
                "all_stationarity_reversibility_duality_and_row_checks_exact": True,
            })
    return records


def main():
    result = {
        "scope": "Exact finite algebraic certificates accompanying an arbitrary-graph proof; not the glass landmark.",
        "dependencies": {"python": "3.10+", "sympy": sp.__version__},
        "local_symbolic_certificate": local_symbolic_certificate(),
        "exact_graph_checks": exact_graph_checks(),
        "all_exact_assertions_passed": True,
    }
    (ROOT / "uniform_gap_results.json").write_text(json.dumps(result, indent=2) + "\n")
    print(json.dumps({
        "all_exact_assertions_passed": True,
        "exact_graph_parameter_cases": len(result["exact_graph_checks"]),
        "universal_bound": "gamma >= epsilon*c^2/[4*(1+2*epsilon)]",
        "scope": "All N and finite epsilon>0; additive oriented facilitation with one reservoir.",
    }, indent=2))


if __name__ == "__main__":
    main()
