#!/usr/bin/env python3
"""Independent numerical diagnostics. These checks are not a proof certificate."""

import json
from pathlib import Path

import numpy as np
import sympy as sp


def spectral_power(a, exponent):
    w, u = np.linalg.eigh(a)
    return (u * (w ** exponent)) @ u.conj().T


def random_state(rng, d):
    z = rng.normal(size=(d, d)) + 1j * rng.normal(size=(d, d))
    a = z @ z.conj().T + 0.1 * np.eye(d)
    return a / np.trace(a).real


def main():
    t, x, u = sp.symbols("t x u", positive=True)
    g = t * sp.log(sp.sinh(t * x) / t)
    numerator = 2 * u * sp.sinh(u) * sp.cosh(u) - sp.sinh(u) ** 2 - u**2
    target_gdd = numerator.subs(u, t * x) / (t * sp.sinh(t * x) ** 2)
    symbolic = {
        "g_second_derivative_identity": sp.simplify(sp.diff(g, t, 2) - target_gdd) == 0,
        "numerator_derivative_identity": sp.simplify(sp.diff(numerator, u) - 4 * u * sp.sinh(u) ** 2) == 0,
    }
    rng = np.random.default_rng(20261211)
    minima = {key: float("inf") for key in ["quantum_minus_spectral", "spectral_minus_chord", "chord_minus_amgm", "amgm_minus_sech"]}
    max_chord_formula_error = 0.0
    max_preparation_error = 0.0
    min_prepared_state_eigenvalue = float("inf")
    count = 0
    for d in range(2, 8):
        for _ in range(100):
            rho, sigma = random_state(rng, d), random_state(rng, d)
            invsqrt = spectral_power(sigma, -0.5)
            rel = invsqrt @ rho @ invsqrt
            eigenvalues, eigenvectors = np.linalg.eigh(rel)
            q = np.diag(eigenvectors.conj().T @ sigma @ eigenvectors).real
            a, b = eigenvalues[[0, -1]]
            xx, cc = (np.log(b) - np.log(a)) / 2, (np.log(a) + np.log(b)) / 2
            qa, qb = (b - 1) / (b - a), (1 - a) / (b - a)
            taua, taub = (b * sigma - rho) / (b - 1), (rho - a * sigma) / (1 - a)
            max_preparation_error = max(max_preparation_error, float(np.linalg.norm(qa * taua + qb * taub - sigma)), float(np.linalg.norm(a * qa * taua + b * qb * taub - rho)))
            min_prepared_state_eigenvalue = min(min_prepared_state_eigenvalue, float(np.linalg.eigvalsh(taua)[0]), float(np.linalg.eigvalsh(taub)[0]))
            for s in [0.001, 0.01, 0.1, 0.3, 0.5, 0.7, 0.9, 0.99, 0.999, float(rng.uniform(0.001, 0.999))]:
                quantum = np.trace(spectral_power(rho, s) @ spectral_power(sigma, 1 - s)).real
                spectral = np.dot(q, eigenvalues**s)
                chord = qa * a**s + qb * b**s
                aa, bb = np.sinh((1 - s) * xx), np.sinh(s * xx)
                hyperbolic = (np.exp(s * cc) * aa + np.exp(-(1 - s) * cc) * bb) / np.sinh(xx)
                amgm = np.exp((1 - s) * np.log(aa / (1 - s)) + s * np.log(bb / s) - np.log(np.sinh(xx)))
                sech = 1 / np.cosh(xx / 2)
                for key, value in zip(minima, [quantum - spectral, spectral - chord, chord - amgm, amgm - sech]):
                    minima[key] = min(minima[key], float(value))
                max_chord_formula_error = max(max_chord_formula_error, abs(float(chord - hyperbolic)))
                count += 1
    report = {
        "status": "diagnostic_checks_passed" if all(symbolic.values()) and all(v > -1e-10 for v in minima.values()) and max_chord_formula_error < 1e-10 and max_preparation_error < 1e-10 and min_prepared_state_eigenvalue > -1e-10 else "diagnostic_failure",
        "proof_certificate": False,
        "seed": 20261211,
        "state_pairs": 600,
        "fixed_s_comparisons": count,
        "dimensions": list(range(2, 8)),
        "symbolic_identities": symbolic,
        "minimum_observed_inequality_slacks": minima,
        "maximum_chord_formula_error": max_chord_formula_error,
        "maximum_binary_preparation_error": max_preparation_error,
        "minimum_prepared_state_eigenvalue": min_prepared_state_eigenvalue,
    }
    output = Path(__file__).with_name("diagnostic_results.json")
    output.write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()
