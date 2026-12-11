#!/usr/bin/env python3
"""Independent bounded checks accompanying REVIEW.md.

Exact integer checks concern the AME state and cube rows. The billiard check
evaluates the nonlinear action's endpoint derivatives directly, then takes a
finite difference in epsilon. It is a numerical diagnostic, not a proof.
Only the selected output file is written; reviewed source files are read-only.
Requires Python 3, numpy, scipy.
"""
import argparse
from fractions import Fraction
from hashlib import sha256
from itertools import combinations
import json
from pathlib import Path
from types import ModuleType

import numpy as np
from scipy.optimize import brentq


if not __debug__:
    raise RuntimeError("Run without -O: assertions are part of this verification")

NODES, WEIGHTS = np.polynomial.legendre.leggauss(64)


def angle_increment(start, end, epsilon, q):
    start, end = np.broadcast_arrays(start, end)
    half = (end - start) / 2
    points = (start + end)[..., None] / 2 + half[..., None] * NODES
    values = np.exp(epsilon * np.cos(q * points)) / np.i0(epsilon)
    return half * (values @ WEIGHTS)


def endpoint_derivatives(x, y, epsilon, q):
    """D_1 and D_2 for the actual normalized action in equation (1)."""
    half_angle = float(angle_increment(x, y, epsilon, q)) / 2
    midpoint = brentq(
        lambda z: float(angle_increment(x, z, epsilon, q)) - half_angle,
        x, y, xtol=5e-15, rtol=1e-14,
    )
    shift = np.log(np.i0(epsilon))

    def integrate(lo, hi, left):
        half = (hi - lo) / 2
        points = (hi + lo) / 2 + half * NODES
        u = epsilon * np.cos(q * points) - shift
        angle = (angle_increment(x, points, epsilon, q) if left
                 else angle_increment(points, y, epsilon, q))
        return half * float(np.dot(WEIGHTS, np.sin(angle) * np.exp(-2 * u)))

    d1 = np.exp(epsilon * np.cos(q * x) - shift) * integrate(x, midpoint, True)
    d2 = -np.exp(epsilon * np.cos(q * y) - shift) * integrate(midpoint, y, False)
    return d1, d2


def euler_at_circle(q, x, epsilon):
    vertices = x + np.arange(q + 1) * (2 * np.pi / q)
    edges = [endpoint_derivatives(float(a), float(b), epsilon, q)
             for a, b in zip(vertices[:-1], vertices[1:])]
    return np.array([edges[j - 1][1] + edges[j][0] for j in range(1, q)])


def check_billiard():
    rows = []
    epsilon = 3e-5
    for q in (3, 4, 7, 16):
        x = np.pi / (2 * q)
        forcing = (euler_at_circle(q, x, epsilon)
                   - euler_at_circle(q, x, -epsilon)) / (2 * epsilon)
        expected_forcing = 6 * q * np.sin(np.pi / q) / (q * q - 1)
        second_difference = (np.diag(np.full(q - 1, -2.0))
                             + np.diag(np.ones(q - 2), 1)
                             + np.diag(np.ones(q - 2), -1))
        hessian = (np.sin(np.pi / q) / 2) * second_difference
        derivative = np.linalg.solve(hessian, -forcing)
        j = np.arange(1, q)
        expected_derivative = 6 * q * j * (q - j) / (q * q - 1)
        forcing_error = float(np.max(np.abs(forcing - expected_forcing)))
        derivative_relative_error = float(
            np.max(np.abs(derivative - expected_derivative))
            / np.max(expected_derivative)
        )
        assert forcing_error < 1e-7
        assert derivative_relative_error < 1e-7
        rows.append({
            "q": q,
            "forcing_max_absolute_error": forcing_error,
            "mesh_derivative_max_relative_error": derivative_relative_error,
            "predicted_max_mesh_derivative": float(np.max(expected_derivative)),
        })
    return {"passed": True, "status": "numerical diagnostic only",
            "quadrature_nodes": 64, "epsilon_difference_step": epsilon,
            "normalization": "u=epsilon*cos(q*x)-log(I0(epsilon))",
            "rows": rows}


def check_area(package_root):
    vectors = ((1, 0), (0, 1), (1, 1), (1, 2))
    determinants = []
    for i, j in combinations(range(4), 2):
        a, b = vectors[i]
        c, d = vectors[j]
        determinant = (a * d - b * c) % 3
        assert determinant != 0
        determinants.append({"coordinates": [i, j], "determinant_mod3": determinant})

    source = package_root / "area_law" / "check_three_families.py"
    module = ModuleType("reviewed_area_diagnostic")
    # Execute only definitions, without running __main__ or creating bytecode files.
    exec(compile(source.read_text(), str(source), "exec"), module.__dict__)
    marginal_check = module.check()
    assert marginal_check["passed"] and marginal_check["subsystems_checked"] == 16

    cube_cases = 0
    for dimension in range(2, 8):
        for side in range(1, 5):
            for depth in range(1, 9):
                row_size = ((side + 2 * depth) ** dimension
                            - (side + 2 * depth - 2) ** dimension)
                assert row_size >= 2 * dimension * depth ** (dimension - 1)
                cube_cases += 1
    a = Fraction(99999, 100000)
    exponents = {str(d): str((d - 1) * a) for d in range(3, 8)}
    assert all((d - 1) * a > 1 for d in range(3, 8))
    return {"passed": True, "status": "exact finite arithmetic",
            "pair_projection_determinants": determinants,
            "marginals_checked": marginal_check["subsystems_checked"],
            "I_B_Aj_in_units_log3": marginal_check["I_B_Aj_in_units_log3"],
            "TC_in_units_log3": marginal_check["total_correlation_in_units_log3"],
            "DTC_in_units_log3": marginal_check["dual_total_correlation_in_units_log3"],
            "cube_row_cases": cube_cases,
            "outer_row_exponents": exponents}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--package-root", type=Path, default=Path(__file__).resolve().parents[1])
    parser.add_argument("--output", type=Path, default=Path(__file__).with_name("review_checks.json"))
    args = parser.parse_args()
    files = [
        "area_law/ThreeFamilyObstruction.lean",
        "area_law/check_three_families.py",
        "area_law/AREA_LAW_ROUTE_AUDIT.md",
        "billiards/BIRKHOFF_REDUCTION.md",
        "billiards/check_billiard_linearization.py",
    ]
    report = {
        "passed": True,
        "reviewed_source_sha256": {name: sha256((args.package_root / name).read_bytes()).hexdigest()
                                    for name in files},
        "area": check_area(args.package_root),
        "billiard": check_billiard(),
        "lean_fresh_build_performed_in_this_review": False,
    }
    args.output.write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps({"passed": report["passed"], "output": str(args.output),
                      "billiard": report["billiard"]["rows"]}, indent=2))


if __name__ == "__main__":
    main()
