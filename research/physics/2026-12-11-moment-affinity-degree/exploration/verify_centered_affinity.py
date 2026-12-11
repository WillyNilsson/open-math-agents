#!/usr/bin/env python3
"""Deterministic finite diagnostics for the written centered-affinity theorem.

These floating-point checks are not a proof or a formal verification receipt.
Only NumPy is required. The output is written beside this script.
"""
from __future__ import annotations

import json
from pathlib import Path
import numpy as np

SEED = 20261211
TOL = 3e-11


def spectral(a: np.ndarray, f) -> np.ndarray:
    values, vectors = np.linalg.eigh(a)
    return (vectors * f(values)) @ vectors.conj().T


def gibbs(h: np.ndarray, beta: float) -> np.ndarray:
    values, vectors = np.linalg.eigh(h)
    z = -beta * values
    weights = np.exp(z-z.max())
    weights /= weights.sum()
    return (vectors * weights) @ vectors.conj().T


def random_hermitian(rng: np.random.Generator, n: int) -> np.ndarray:
    a = rng.normal(size=(n, n)) + 1j*rng.normal(size=(n, n))
    a = (a+a.conj().T)/2
    return a/max(1.0, np.linalg.norm(a, 2))


def affinity(rho: np.ndarray, sigma: np.ndarray) -> tuple[float, float, float]:
    product = spectral(rho, np.sqrt) @ spectral(sigma, np.sqrt)
    value = np.trace(product)
    fidelity = np.linalg.svd(product, compute_uv=False).sum()
    distance = np.abs(np.linalg.eigvalsh(rho-sigma)).sum()/2
    assert abs(value.imag) < TOL
    return float(value.real), float(fidelity), float(distance)


def main() -> None:
    rng = np.random.default_rng(SEED)
    maxima = {
        'weighted_partition_identity_error': 0.0,
        'weighted_overlap_identity_error': 0.0,
        'weighted_commutator_norm_identity_error': 0.0,
        'binary_endpoint_saturation_error': 0.0,
        'binary_gibbs_affinity_saturation_error': 0.0,
        'binary_gibbs_trace_saturation_error': 0.0,
    }
    margins = {key: float('inf') for key in [
        'weighted_affinity', 'centered_ratio_affinity',
        'gibbs_oscillation_affinity', 'gibbs_trace_distance',
        'root_fidelity_above_affinity',
    ]}
    counts = {'faithful_pairs': 0, 'weighted_blocks': 0,
              'gibbs_pairs': 0, 'binary_endpoint_pairs': 0,
              'binary_gibbs_pairs': 0}

    for n in [2, 3, 5, 8]:
        zero, eye = np.zeros((n, n), complex), np.eye(n)
        swap = np.block([[zero, eye], [eye, zero]])
        for _ in range(10):
            h, k = random_hermitian(rng, n), random_hermitian(rng, n)
            rho, sigma = gibbs(h, 2.0), gibbs(k, 1.5)
            ar, fidelity, _ = affinity(rho, sigma)
            log_rho, log_sigma = spectral(rho, np.log), spectral(sigma, np.log)
            ell = log_rho-log_sigma
            b, a = np.linalg.eigvalsh(ell)[[0, -1]]
            center = (a+b)/2
            ratio = np.cosh(center/2)/np.cosh((a-b)/4)
            margins['centered_ratio_affinity'] = min(
                margins['centered_ratio_affinity'], ar-ratio)
            margins['root_fidelity_above_affinity'] = min(
                margins['root_fidelity_above_affinity'], fidelity-ar)
            counts['faithful_pairs'] += 1
            for c in [-3.0, -1.0, 0.0, float(center), 1.0, 3.0]:
                block_h = np.block([[-log_rho+c*eye/2, zero],
                                    [zero, -log_sigma-c*eye/2]])
                raw_gibbs = spectral(block_h, lambda x: np.exp(-x))
                z = float(np.trace(raw_gibbs).real)
                block_sqrt = spectral(raw_gibbs/z, np.sqrt)
                overlap = float(np.trace(block_sqrt@swap@block_sqrt@swap).real)
                comm = block_h@swap-swap@block_h
                comm_norm = float(np.linalg.norm(comm, 2))
                maxima['weighted_partition_identity_error'] = max(
                    maxima['weighted_partition_identity_error'], abs(z-2*np.cosh(c/2)))
                maxima['weighted_overlap_identity_error'] = max(
                    maxima['weighted_overlap_identity_error'], abs(overlap-ar/np.cosh(c/2)))
                maxima['weighted_commutator_norm_identity_error'] = max(
                    maxima['weighted_commutator_norm_identity_error'],
                    abs(comm_norm-np.linalg.norm(ell-c*eye, 2)))
                margins['weighted_affinity'] = min(
                    margins['weighted_affinity'], ar-np.cosh(c/2)/np.cosh(comm_norm/2))
                counts['weighted_blocks'] += 1
            width = float(np.ptp(np.linalg.eigvalsh(h-k)))
            for beta in [-2.0, 0.0, 0.5, 3.0]:
                ar, _, distance = affinity(gibbs(h, beta), gibbs(k, beta))
                x = abs(beta)*width/4
                margins['gibbs_oscillation_affinity'] = min(
                    margins['gibbs_oscillation_affinity'], ar-1/np.cosh(x))
                margins['gibbs_trace_distance'] = min(
                    margins['gibbs_trace_distance'], np.tanh(x)-distance)
                counts['gibbs_pairs'] += 1

    for a in [0.05, 0.5, 2.0, 5.0]:
        for b in [-0.08, -0.7, -3.0, -6.0]:
            q = np.array([1-np.exp(b), np.exp(a)-1])/(np.exp(a)-np.exp(b))
            p = np.exp([a, b])*q
            assert abs(p.sum()-1) < TOL and abs(q.sum()-1) < TOL
            actual = float(np.sqrt(p*q).sum())
            predicted = np.cosh((a+b)/4)/np.cosh((a-b)/4)
            maxima['binary_endpoint_saturation_error'] = max(
                maxima['binary_endpoint_saturation_error'], abs(actual-predicted))
            counts['binary_endpoint_pairs'] += 1
    for delta in [0.0, 0.2, 1.0, 5.0]:
        h = np.diag([-delta/4, delta/4])
        for beta in [-3.0, 0.0, 0.4, 2.0]:
            ar, _, distance = affinity(gibbs(h, beta), gibbs(-h, beta))
            x = abs(beta)*delta/4
            maxima['binary_gibbs_affinity_saturation_error'] = max(
                maxima['binary_gibbs_affinity_saturation_error'], abs(ar-1/np.cosh(x)))
            maxima['binary_gibbs_trace_saturation_error'] = max(
                maxima['binary_gibbs_trace_saturation_error'], abs(distance-np.tanh(x)))
            counts['binary_gibbs_pairs'] += 1

    passed = all(x <= TOL for x in maxima.values()) and all(x >= -TOL for x in margins.values())
    receipt = {'passed': bool(passed), 'status': 'deterministic floating-point diagnostics; not proof',
               'seed': SEED, 'numpy_version': np.__version__, 'tolerance': TOL,
               'counts': counts, 'maximum_identity_errors': maxima,
               'minimum_inequality_margins': margins}
    path = Path(__file__).resolve().with_name('centered_affinity_diagnostics.json')
    path.write_text(json.dumps(receipt, indent=2)+'\n')
    print(json.dumps(receipt, indent=2))
    if not passed:
        raise SystemExit(1)


if __name__ == '__main__':
    main()
