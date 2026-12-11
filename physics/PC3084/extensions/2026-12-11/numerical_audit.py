#!/usr/bin/env python3
"""Independent floating-point checks of the new robustness/XX-chain argument.

No numerical check here certifies an asymptotic theorem or replaces a proof.
Run with OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 for a small CPU footprint.
"""
from __future__ import annotations

import json
import math
from pathlib import Path
import numpy as np
from numpy.linalg import norm
from scipy.linalg import eigh
from scipy.special import jv, gammaln

OUT = Path(__file__).resolve().parent
I = np.eye(2, dtype=complex)
X = np.array([[0, 1], [1, 0]], dtype=complex)
Y = np.array([[0, -1j], [1j, 0]], dtype=complex)
Z = np.diag([1, -1]).astype(complex)


def tensor(factors):
    out = np.array([[1.0 + 0j]])
    for a in factors:
        out = np.kron(out, a)
    return out


def local(n, j, a):
    return tensor([a if k == j else I for k in range(n)])


def comm(a, b):
    return a @ b - b @ a


def thermal_data(h, beta):
    e, v = eigh(h)
    p = np.exp(-beta * (e - e.min()))
    p /= p.sum()
    return e, v, p


def thermal_quadratic(d, v, p):
    de = v.conj().T @ d @ v
    return float(np.sum(np.sqrt(p[:, None] * p[None, :]) * np.abs(de) ** 2).real)


def uniform_chain_checks():
    rows = []
    for n in (4, 6, 8):
        xs = [local(n, j, X) for j in range(n)]
        ys = [local(n, j, Y) for j in range(n)]
        h = sum((-0.5 * (xs[j] @ xs[j + 1] + ys[j] @ ys[j + 1])
                 for j in range(n - 1)), np.zeros((2 ** n, 2 ** n), complex))
        k = np.diag(np.ones(n - 1), 1) + np.diag(np.ones(n - 1), -1)
        ek, vk = eigh(k)
        e, v, _ = thermal_data(h, 1.0)
        ae = v.conj().T @ xs[0] @ v
        for m in range(2, n + 1, 2):
            for speed in (0.35, 0.6, 0.8):
                t = speed * m / 2
                at = v @ (np.exp(1j * t * (e[:, None] - e[None, :])) * ae) @ v.conj().T
                d = comm(at, xs[m - 1])
                u = vk @ np.diag(np.exp(-1j * t * ek)) @ vk.T
                tail = float(np.sum(np.abs(u[0, m - 1:]) ** 2))
                scalar_err = norm(d.conj().T @ d - 4 * tail * np.eye(2 ** n), 2)
                assert scalar_err < 2e-10
                parity = 1j * d / (2 * math.sqrt(tail))
                energy_comm = norm(comm(h, parity), 2)
                assert energy_comm <= 4 + 2e-10
                for beta in (0.2, 1.0, 3.0):
                    p = np.exp(-beta * (e - e.min()))
                    p /= p.sum()
                    c = thermal_quadratic(d, v, p)
                    overlap = c / (4 * tail)
                    assert math.exp(-beta * energy_comm / 2) <= overlap + 2e-10
                    assert overlap <= 1 + 2e-10
                    rows.append(dict(N=n, target=m, v=speed, beta=beta,
                                     scalar_identity_error=float(scalar_err),
                                     commutator_norm=float(energy_comm),
                                     thermal_overlap=overlap,
                                     thermal_lower_bound=math.exp(-beta * energy_comm / 2)))
    return rows


def random_stability_checks():
    rng = np.random.default_rng(3084)
    records = []
    for dim in (2, 4, 8):
        for _ in range(25):
            a = rng.normal(size=(dim, dim)) + 1j * rng.normal(size=(dim, dim))
            h = (a + a.conj().T) / 2
            h /= norm(h, 2)
            q, _ = np.linalg.qr(rng.normal(size=(dim, dim)) + 1j * rng.normal(size=(dim, dim)))
            parity = q @ np.diag([1 if j % 2 else -1 for j in range(dim)]) @ q.conj().T
            beta = float(rng.uniform(0.05, 4.0))
            e, v, p = thermal_data(h, beta)
            overlap = thermal_quadratic(parity, v, p)
            hp = comm(h, parity)
            he = v.conj().T @ hp @ v
            variance = float(np.sum(p[None, :] * np.abs(he) ** 2).real)
            defect_bound = min(1.0, beta * beta * variance / 8)
            assert 1 - overlap <= defect_bound + 2e-12
            assert math.exp(-beta * norm(hp, 2) / 2) <= overlap + 2e-12
            z = float(10 ** rng.uniform(-4, 0))
            r = rng.normal(size=(dim, dim)) + 1j * rng.normal(size=(dim, dim))
            r *= z * rng.uniform(0.001, 0.2) / norm(r, 2)
            d = z * parity + r
            c = thermal_quadratic(d, v, p)
            relative_error = abs(c / (z * z) - 1)
            qerr = float(norm(r, 2) / z)
            bound = (1 - overlap) + 2 * qerr + qerr * qerr
            assert relative_error <= bound + 2e-12
            records.append(dict(dim=dim, beta=beta, defect=1 - overlap,
                                defect_bound=defect_bound,
                                relative_error=relative_error, relative_bound=bound))
    return records


def bessel_profile(m, speed, tail_terms=320):
    orders = np.arange(m, m + tail_terms, dtype=float)
    x = m * speed
    vals = 2 * orders / x * jv(orders, x)
    assert vals[0] > 0
    ratios = vals / vals[0]
    s = float(np.sum(ratios ** 2))
    log_p = 2 * math.log(float(vals[0])) + math.log(s)
    return log_p, ratios / math.sqrt(s)


def asymptotic_checks():
    rows = []
    for speed in (0.25, 0.5, 0.75):
        r = math.sqrt(1 - speed * speed)
        alpha = math.acosh(1 / speed)
        phi = alpha - r
        decay = math.exp(-alpha)
        lead = 2 / (math.pi * r * speed ** 2 * (1 - decay ** 2))
        rate = 4 * r / speed
        for m in (16, 32, 64, 128, 256):
            lp0, v0 = bessel_profile(m, speed)
            leading_log = math.log(lead) - math.log(m) - 2 * m * phi
            width = m ** 0.25 / 2
            log_errors, orientation_errors = [], []
            for s in np.linspace(-width, width, 17):
                shifted_speed = speed + 2 * float(s) / m
                assert 0 < shifted_speed < 1
                lp, vec = bessel_profile(m, shifted_speed)
                log_errors.append(abs(lp - lp0 - rate * s))
                orientation_errors.append(float(norm(vec - v0)))
            rows.append(dict(v=speed, m=m, rate=rate,
                             leading_relative_error=math.expm1(lp0 - leading_log),
                             maximum_log_window_error=max(log_errors),
                             log_error_times_sqrt_m=max(log_errors) * math.sqrt(m),
                             maximum_orientation_change=max(orientation_errors)))
    return rows


def main():
    full = uniform_chain_checks()
    stability = random_stability_checks()
    asymptotic = asymptotic_checks()
    report = dict(
        status="PASS",
        warning="Floating-point diagnostics only; not a proof or a Lean check.",
        full_spin_cases=len(full), random_stability_cases=len(stability),
        asymptotic_cases=len(asymptotic),
        max_scalar_identity_error=max(r['scalar_identity_error'] for r in full),
        max_normalized_energy_commutator=max(r['commutator_norm'] for r in full),
        full_spin=full, random_stability=stability, asymptotic=asymptotic,
    )
    (OUT / 'numerical_audit.json').write_text(json.dumps(report, indent=2) + '\n', encoding='utf-8')
    print(json.dumps({k: v for k, v in report.items() if not isinstance(v, list)}, indent=2))
    print('Bessel profile convergence:')
    for r in asymptotic:
        print(json.dumps(r))


if __name__ == '__main__':
    main()
