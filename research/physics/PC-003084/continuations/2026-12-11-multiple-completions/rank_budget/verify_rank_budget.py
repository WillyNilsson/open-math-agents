#!/usr/bin/env python3
"""Finite diagnostics for PARITY_RESPONSE_THEOREM.md; not a universal proof."""
from __future__ import annotations

import hashlib
import json
import platform
from pathlib import Path
import time

import numpy as np
import scipy
from scipy.linalg import expm


ROOT = Path(__file__).resolve().parent
RNG = np.random.default_rng(20261211)
I2 = np.eye(2, dtype=complex)
X = np.array([[0, 1], [1, 0]], dtype=complex)
Y = np.array([[0, -1j], [1j, 0]], dtype=complex)
Z = np.diag([1, -1]).astype(complex)
ROWS = []


def tensor(factors):
    out = np.ones((1, 1), dtype=complex)
    for factor in factors:
        out = np.kron(out, factor)
    return out


def majoranas(n):
    return [tensor([Z if p < j else (a if p == j else I2)
                    for p in range(n)]) for j in range(n) for a in (X, Y)]


def field(v, gs):
    return sum((x * g for x, g in zip(v, gs)), np.zeros_like(gs[0]))


def opnorm(a):
    return float(np.linalg.norm(a, 2))


def sqrt_psd(a):
    vals, vecs = np.linalg.eigh((a + a.conj().T) / 2)
    return (vecs * np.sqrt(np.maximum(vals, 0))) @ vecs.conj().T


def response(a, bs, srho):
    ds = [a @ b - b @ a for b in bs]
    qs = [float(np.trace(srho @ d.conj().T @ srho @ d).real) for d in ds]
    return sum(qs), qs, ds


def check_close(label, actual, expected, scale=1, **metadata):
    error = float(abs(actual - expected))
    tolerance = 3e-10 * max(1.0, abs(expected), scale)
    ROWS.append(dict(label=label, actual=float(actual), expected=float(expected),
                     error=error, tolerance=float(tolerance), passed=bool(error <= tolerance),
                     **metadata))
    assert error <= tolerance, ROWS[-1]


def check_le(label, actual, bound, **metadata):
    tolerance = 3e-10 * max(1.0, abs(bound))
    ROWS.append(dict(label=label, actual=float(actual), bound=float(bound),
                     tolerance=float(tolerance), passed=bool(actual <= bound + tolerance),
                     **metadata))
    assert actual <= bound + tolerance, ROWS[-1]


def make_state(d, rank):
    a = RNG.normal(size=(d, rank)) + 1j * RNG.normal(size=(d, rank))
    rho = a @ a.conj().T
    return rho / np.trace(rho)


def run():
    start = time.monotonic()
    for n in range(1, 6):
        gs = majoranas(n)
        eye = np.eye(2**n, dtype=complex)
        bs = [1j * gs[2*j] @ gs[2*j+1] for j in range(n)]
        for sample in range(3):
            orthogonal, _ = np.linalg.qr(RNG.normal(size=(2*n, 2*n)))
            for k in range(2*n+1):
                us = orthogonal[:, :k]
                proj = us @ us.T
                a = eye.copy() * (1j ** (k*(k-1)//2))
                for u in us.T:
                    a = a @ field(u, gs)
                meta = dict(n=n, degree=k, sample=sample)
                check_close('source_hermitian', opnorm(a-a.conj().T), 0, **meta)
                check_close('source_involution', opnorm(a@a-eye), 0, **meta)
                norm_sum = 0.0
                local_budget = 0.0
                for j, b in enumerate(bs):
                    d = a @ b - b @ a
                    actual = opnorm(d)**2
                    ev = np.clip(np.linalg.eigvalsh(proj[2*j:2*j+2, 2*j:2*j+2]), 0, 1)
                    expected = 4*(np.sqrt(ev[0]*(1-ev[1])) +
                                  np.sqrt(ev[1]*(1-ev[0])))**2
                    # Near an exactly zero eigenvalue the formula has a sqrt,
                    # so use a separate zero-rounding tolerance below.
                    ev[np.abs(ev) < 3e-14] = 0
                    ev[np.abs(ev-1) < 3e-14] = 1
                    expected = 4*(np.sqrt(ev[0]*(1-ev[1])) +
                                  np.sqrt(ev[1]*(1-ev[0])))**2
                    check_close('exact_pair_norm', actual, expected, **meta, site=j)
                    w = float(np.trace(proj[2*j:2*j+2, 2*j:2*j+2]))
                    check_le('local_rank_budget', actual, 4*w*(2-w), **meta, site=j)
                    norm_sum += actual
                    local_budget += 4*w*(2-w)
                budget = 4*k*(2-k/n)
                check_le('summed_rank_budget', norm_sum, budget, **meta)
                check_le('projection_budget', local_budget, budget, **meta)
                if k == 1:
                    check_close('degree_one_exact', norm_sum, 4, **meta)
                for rank in sorted({1, max(1, 2**n//3), 2**n}):
                    rho = make_state(2**n, rank)
                    srho = sqrt_psd(rho)
                    total, qs, _ = response(a, bs, srho)
                    check_le('all_state_upper', total, norm_sum, **meta, state_rank=rank)
                    check_le('all_state_nonnegative', -min(qs), 0, **meta, state_rank=rank)
                # Direct perturbation check of the Hilbert-sum Lipschitz bound.
                e = RNG.normal(size=eye.shape)+1j*RNG.normal(size=eye.shape)
                e = (e+e.conj().T)/2
                e *= 0.07/opnorm(e)
                srho = sqrt_psd(make_state(2**n, 2**n))
                sa = response(a, bs, srho)[0]
                se = response(a+e, bs, srho)[0]
                check_le('response_lipschitz', abs(np.sqrt(max(sa,0))-np.sqrt(max(se,0))),
                         2*np.sqrt(n)*opnorm(e), **meta)
        # Complex Fourier subspaces saturate the operator-norm bound at even degree.
        fourier = np.exp(2j*np.pi*np.outer(np.arange(n),np.arange(n))/n)/np.sqrt(n)
        for r in range(n+1):
            a = eye.copy()
            for v in fourier[:, :r].T:
                ux = np.empty(2*n)
                uy = np.empty(2*n)
                ux[0::2], ux[1::2] = v.real, v.imag
                uy[0::2], uy[1::2] = -v.imag, v.real
                a = a @ (1j*field(ux,gs)@field(uy,gs))
            total, _, ds = response(a, bs, eye/np.sqrt(2**n))
            expected = 16*r*(1-r/n)
            check_close('even_degree_norm_saturation', sum(opnorm(d)**2 for d in ds),
                        expected, n=n, rank=r)
            check_close('maximally_mixed_half_norm', total, expected/2, n=n, rank=r)
    # Exact parity-preserving quartic witness, including genuine Gibbs states.
    n = 4
    z1 = tensor([Z,I2,I2,I2])
    a = tensor([X,X,X,X])
    h = 1j*a@z1
    bs = [tensor([Z if p == j else I2 for p in range(n)]) for j in range(n)]
    eye = np.eye(2**n)
    u = expm(-1j*np.pi*h/4)
    check_close('quartic_source_rotation', opnorm(u@z1@u.conj().T-a), 0)
    check_close('quartic_pauli_identity', opnorm(h-tensor([Y,X,X,X])), 0)
    check_close('quartic_global_parity', opnorm(h@tensor([Z]*n)-tensor([Z]*n)@h), 0)
    for beta in (0.0, 0.2, 1.0, 3.0, -1.0):
        rho = expm(-beta*h)
        rho /= np.trace(rho)
        total, _, ds = response(a, bs, sqrt_psd(rho))
        check_close('quartic_gibbs_response', total, 4*n, beta=beta)
        check_le('quartic_witness_positive_gap', 16*(1-1/n)+3.99, total, beta=beta)
        for j,d in enumerate(ds):
            check_close('quartic_conserved_commutator', opnorm(h@d-d@h), 0, beta=beta, site=j)
    data = dict(scope='Finite matrix diagnostics, not the universally quantified proof',
                date='2026-12-11', seed=20261211, python=platform.python_version(),
                numpy=np.__version__, scipy=scipy.__version__,
                script_sha256=hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
                theorem_sha256=hashlib.sha256((ROOT/'PARITY_RESPONSE_THEOREM.md').read_bytes()).hexdigest(),
                assertions=len(ROWS), passed=all(row['passed'] for row in ROWS),
                seconds=round(time.monotonic()-start,3), cases=ROWS)
    (ROOT/'rank_budget_checks.json').write_text(json.dumps(data,indent=2)+'\n')
    print(json.dumps({key: value for key,value in data.items() if key != 'cases'},indent=2))


if __name__ == '__main__':
    run()
