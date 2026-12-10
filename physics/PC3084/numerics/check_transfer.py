#!/usr/bin/env python3
"""Finite floating-point diagnostic for the written chain construction.

This is not a proof for all chain sizes and is not the official checker.
Run: python3 numerics/check_transfer.py
"""
import json
import platform

import numpy as np
import scipy
from scipy.linalg import eigh


I = np.eye(2, dtype=complex)
X = np.array([[0, 1], [1, 0]], dtype=complex)
Y = np.array([[0, -1j], [1j, 0]], dtype=complex)
Z = np.diag([1, -1]).astype(complex)


def product(operators):
    out = np.ones((1, 1), dtype=complex)
    for operator in operators:
        out = np.kron(out, operator)
    return out


def on_site(operator, site, size):
    return product([operator if k == site else I for k in range(size)])


def main():
    g = 4.0
    records = []
    tolerance = 2e-10
    for n in (1, 3, 5):
        size = n + 1
        hamiltonian = np.zeros((2**size, 2**size), dtype=complex)
        for ell in range(1, size):
            weight = g * np.sqrt(ell * (size - ell)) / n
            xx = on_site(X, ell - 1, size) @ on_site(X, ell, size)
            yy = on_site(Y, ell - 1, size) @ on_site(Y, ell, size)
            hamiltonian -= 0.5 * weight * (xx + yy)
        a = on_site(X, 0, size)
        b = on_site(X, size - 1, size)
        parity = product([Z] * size)
        eigenvalues, vectors = eigh(hamiltonian)
        for temperature in (0.5, 1.0, 2.0):
            # Shifting all energies preserves the normalized Gibbs state.
            weights = np.exp(-(eigenvalues - eigenvalues.min()) / temperature)
            weights /= weights.sum()
            rho_half = (vectors * np.sqrt(weights)) @ vectors.conj().T
            for phase in (0.2, np.pi / 4, 1.1):
                time = n * phase / g
                evolution = (vectors * np.exp(1j * time * eigenvalues)) @ vectors.conj().T
                evolved_a = evolution @ a @ evolution.conj().T
                commutator = evolved_a @ b - b @ evolved_a
                amplitude = (-1j)**n * np.sin(phase)**n
                expected_operator = -2 * amplitude * parity
                operator_error = float(np.linalg.norm(commutator - expected_operator, ord=2))
                observed = np.trace(rho_half @ commutator.conj().T @ rho_half @ commutator)
                expected = float(4 * np.sin(phase)**(2*n))
                trace_error = float(abs(observed - expected))
                records.append({
                    "chain_separation": n,
                    "active_qubits": size,
                    "temperature": temperature,
                    "phase": float(phase),
                    "time": float(time),
                    "operator_error": operator_error,
                    "observed_correlator_real": float(observed.real),
                    "observed_correlator_imag": float(observed.imag),
                    "expected_correlator": expected,
                    "trace_error": trace_error,
                })
    result = {
        "scope": "Finite floating-point diagnostic, not formal proof or official checker",
        "python": platform.python_version(),
        "numpy": np.__version__,
        "scipy": scipy.__version__,
        "cases": len(records),
        "tolerance": tolerance,
        "maximum_operator_error": max(r["operator_error"] for r in records),
        "maximum_trace_error": max(r["trace_error"] for r in records),
        "passed": all(r["operator_error"] < tolerance and r["trace_error"] < tolerance
                      for r in records),
        "results": records,
    }
    print(json.dumps(result, indent=2))
    return 0 if result["passed"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
