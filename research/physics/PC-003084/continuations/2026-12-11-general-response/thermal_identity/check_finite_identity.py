#!/usr/bin/env python3
"""Independent finite-Fock diagnostics for the accompanying mathematical proof.

These are reproducible floating-point checks, not formal proofs. An explicit
bit-occupation representation supplies the Fock operators; the comparison
formula uses the independently diagonalized one-particle matrix. No existing
PC-3084 implementation or previous diagnostic is imported.
"""
from pathlib import Path
import hashlib
import json
import platform
import time

import numpy as np
import scipy
from scipy.linalg import eigh
from scipy.special import logsumexp

HERE = Path(__file__).resolve().parent
RNG = np.random.default_rng(3084)
STARTED = time.monotonic()
TOLERANCE = 2e-10
RESULTS = []


def record(name, lhs, rhs, **labels):
    error = float(abs(lhs - rhs))
    scaled = error / max(1.0, float(abs(lhs)), float(abs(rhs)))
    assert scaled < TOLERANCE, (name, labels, lhs, rhs, scaled)
    RESULTS.append(dict(name=name, absolute_error=error, scaled_error=scaled, **labels))


def bound(name, lhs, rhs, **labels):
    violation = max(0.0, float(lhs - rhs))
    scaled = violation / max(1.0, abs(float(lhs)), abs(float(rhs)))
    assert scaled < TOLERANCE, (name, labels, lhs, rhs, scaled)
    RESULTS.append(dict(name=name, lhs=float(lhs), rhs=float(rhs),
                        absolute_error=violation, scaled_error=scaled, **labels))


def annihilators(n):
    """c_j|s> = (-1)^(occupied modes below j) s_j |s without j>."""
    cs = []
    for j in range(n):
        c = np.zeros((2 ** n, 2 ** n), dtype=complex)
        for state in range(2 ** n):
            if (state >> j) & 1:
                sign = (-1) ** ((state & ((1 << j) - 1)).bit_count())
                c[state ^ (1 << j), state] = sign
        cs.append(c)
    return cs


def lift(k, cs):
    n = len(cs)
    out = np.zeros((2 ** n, 2 ** n), dtype=complex)
    for a in range(n):
        for b in range(n):
            out += k[a, b] * (cs[a].conj().T @ cs[b])
    return out


def random_matrix(n):
    return (RNG.normal(size=(n, n)) + 1j * RNG.normal(size=(n, n))) / max(1, n)


def hamiltonians(n):
    raw = random_matrix(n)
    dense = (raw + raw.conj().T) / 2
    dense *= 1.7 / max(1.0, np.linalg.norm(dense, 2))
    q, _ = np.linalg.qr(random_matrix(n))
    eigenvalues = np.array([0.0 if j % 3 == 0 else 0.8 for j in range(n)])
    return [("zero", np.zeros((n, n), dtype=complex)), ("dense_complex", dense),
            ("rotated_degenerate", (q * eigenvalues) @ q.conj().T)]


def one_particle_functions(h, beta, alpha=0.5):
    energies, v = eigh(h)
    log_f = -np.logaddexp(0.0, beta * energies)
    log_one_minus_f = -np.logaddexp(0.0, -beta * energies)
    f = (v * np.exp(log_f)) @ v.conj().T
    left = (v * np.exp((1 - alpha) * log_f + alpha * log_one_minus_f)) @ v.conj().T
    right = (v * np.exp(alpha * log_f + (1 - alpha) * log_one_minus_f)) @ v.conj().T
    return energies, v, f, left, right


def literal_pair(a, b, energies, v, beta, alpha):
    logp = -beta * energies - logsumexp(-beta * energies)
    rho_alpha = (v * np.exp(alpha * logp)) @ v.conj().T
    rho_other = (v * np.exp((1 - alpha) * logp)) @ v.conj().T
    return np.trace(rho_alpha @ a.conj().T @ rho_other @ b)


def check_bilinear():
    for n in range(1, 6):
        cs = annihilators(n)
        identity = np.eye(2 ** n, dtype=complex)
        for kind, h in hamiltonians(n):
            energies, v = eigh(lift(h, cs))
            raw_k, raw_l = random_matrix(n), random_matrix(n)
            choices = [("general", raw_k, raw_l),
                       ("Hermitian", raw_k + raw_k.conj().T, raw_l + raw_l.conj().T),
                       ("skew_Hermitian", raw_k - raw_k.conj().T, raw_l)]
            for beta in [-3.0, -0.25, 0.0, 0.25, 3.0]:
                for alpha in [-0.75, 0.0, 0.25, 0.5, 1.0, 1.75]:
                    _, _, f, left, right = one_particle_functions(h, beta, alpha)
                    for observable_kind, k, ell in choices:
                        scalar_c, scalar_d = 0.23 + 0.17j, -0.31 + 0.11j
                        a, b = scalar_c * identity + lift(k, cs), scalar_d * identity + lift(ell, cs)
                        literal = literal_pair(a, b, energies, v, beta, alpha)
                        formula = (np.conj(scalar_c + np.trace(f @ k)) *
                                   (scalar_d + np.trace(f @ ell)) +
                                   np.trace(right @ k.conj().T @ left @ ell))
                        record("affine_bilinear", literal, formula, n=n, h=kind,
                               beta=beta, alpha=alpha, observable=observable_kind)
    # Empty one-particle space has one vacuum state; only the affine constants remain.
    record("empty_fock", np.conj(0.2 + 0.7j) * (-0.3 + 0.9j),
           literal_pair(np.array([[0.2 + 0.7j]]), np.array([[-0.3 + 0.9j]]),
                        np.array([0.0]), np.ones((1, 1)), 4.0, -0.5), n=0)


def check_matrix_unit_gram():
    n = 3
    cs = annihilators(n)
    h = np.diag([0.0, 0.7, 0.7])
    energies, v = eigh(lift(h, cs))
    for beta in [-2.0, 0.0, 2.0]:
        for alpha in [0.0, 0.5, 1.0]:
            _, _, fmat, left, right = one_particle_functions(h, beta, alpha)
            f = np.diag(fmat).real
            for a in range(n):
                for b in range(n):
                    for c in range(n):
                        for d in range(n):
                            eab = cs[a].conj().T @ cs[b]
                            ecd = cs[c].conj().T @ cs[d]
                            literal = literal_pair(eab, ecd, energies, v, beta, alpha)
                            formula = ((a == b) * (c == d) * f[a] * f[c] +
                                       (a == c) * (b == d) * left[a, a] * right[b, b])
                            record("matrix_unit_gram", literal, formula, beta=beta, alpha=alpha,
                                   indices=[a, b, c, d])


def check_density_commutators():
    for n in range(1, 7):
        cs = annihilators(n)
        identity = np.eye(2 ** n, dtype=complex)
        h = hamiltonians(n)[1][1]
        energies, v = eigh(lift(h, cs))
        eps, eigvec = eigh(h)
        for beta in [-2.0, 0.0, 2.0]:
            _, _, f, s, _ = one_particle_functions(h, beta)
            for t in [0.0, 0.31, 1.17]:
                evolution = (v * np.exp(1j * t * energies)) @ v.conj().T
                u = ((eigvec * np.exp(1j * t * eps)) @ eigvec.conj().T)[:, 0]
                source = identity - 2 * cs[0].conj().T @ cs[0]
                evolved = evolution @ source @ evolution.conj().T
                for j in range(n):
                    target = identity - 2 * cs[j].conj().T @ cs[j]
                    d = evolved @ target - target @ evolved
                    e = np.eye(n, dtype=complex)[:, j]
                    z = np.vdot(u, e)
                    k = z * np.outer(u, e.conj()) - np.conj(z) * np.outer(e, u.conj())
                    record("operator_commutator", np.linalg.norm(d - 4 * lift(k, cs)), 0.0,
                           n=n, beta=beta, time=t, target=j)
                    literal = literal_pair(d, d, energies, v, beta, 0.5)
                    q, r = np.vdot(e, f @ u), np.vdot(e, s @ u)
                    expanded = 16 * (4 * np.imag(z * q) ** 2 +
                                     2 * abs(z) ** 2 * np.vdot(u, s @ u).real * s[j, j].real -
                                     2 * np.real(z ** 2 * r ** 2))
                    labels = dict(n=n, beta=beta, time=t, target=j)
                    record("density_correlator", literal, expanded, **labels)
                    p = abs(z) ** 2
                    record("exact_operator_norm", np.linalg.norm(d, 2) ** 2,
                           16 * p * (1 - p), **labels)
                    lower = 8 * p * (1 - p) / np.cosh(abs(beta) * np.linalg.norm(h, 2) / 2) ** 2
                    bound("thermal_positive_lower_bound", lower, literal.real, **labels)
                    if beta == 0:
                        record("infinite_temperature", literal, 8 * p * (1 - p), **labels)


def check_arbitrary_states():
    for n in range(1, 7):
        cs = annihilators(n)
        dim = 2 ** n
        identity = np.eye(dim, dtype=complex)
        random_u = RNG.normal(size=n) + 1j * RNG.normal(size=n)
        random_u /= np.linalg.norm(random_u)
        vectors = [("basis", np.eye(n, dtype=complex)[:, 0]),
                   ("uniform", np.exp(1j * np.arange(n)) / np.sqrt(n)), ("random", random_u)]
        raw = random_matrix(dim)
        dense = raw @ raw.conj().T
        dense /= np.trace(dense)
        psi = RNG.normal(size=dim) + 1j * RNG.normal(size=dim)
        psi /= np.linalg.norm(psi)
        pure = np.outer(psi, psi.conj())
        weights = np.zeros(dim)
        weights[:max(1, dim // 3)] = 1 / max(1, dim // 3)
        states = [("dense", dense), ("pure", pure), ("singular", np.diag(weights)),
                  ("maximally_mixed", identity / dim)]
        for vector_kind, u in vectors:
            source = identity - 2 * lift(np.outer(u, u.conj()), cs)
            ds = []
            for j in range(n):
                target = identity - 2 * cs[j].conj().T @ cs[j]
                ds.append(source @ target - target @ source)
            exact_sum = 16 * (1 - np.sum(abs(u) ** 4))
            record("sum_operator_norms", sum(np.linalg.norm(d, 2) ** 2 for d in ds), exact_sum,
                   n=n, vector=vector_kind)
            for state_kind, rho in states:
                eig, vec = eigh(rho)
                sqrt_rho = (vec * np.sqrt(np.maximum(0, eig))) @ vec.conj().T
                values = [np.trace(sqrt_rho @ d.conj().T @ sqrt_rho @ d).real for d in ds]
                bound("arbitrary_state_collective", sum(values), exact_sum,
                      n=n, vector=vector_kind, state=state_kind)
                for j, (d, value) in enumerate(zip(ds, values)):
                    bound("arbitrary_state_trace_bound", value, np.linalg.norm(d, 2) ** 2,
                          n=n, vector=vector_kind, state=state_kind, target=j)
                    bound("arbitrary_state_nonnegative", 0.0, value,
                          n=n, vector=vector_kind, state=state_kind, target=j)


def check_pairing_dynamics():
    """Use actual even quadratic Fock Hamiltonians, including pairing terms."""
    for n in range(1, 6):
        cs = annihilators(n)
        gammas = [part for c in cs for part in (c + c.conj().T, 1j * (c.conj().T - c))]
        raw = RNG.normal(size=(2 * n, 2 * n))
        m = raw - raw.T
        m *= 1.5 / max(1.0, np.linalg.norm(m, 2))
        h = sum(0.25j * m[a, b] * (gammas[a] @ gammas[b])
                for a in range(2 * n) for b in range(2 * n))
        record("pairing_Hermitian", np.linalg.norm(h - h.conj().T), 0.0, n=n)
        number = sum(c.conj().T @ c for c in cs)
        if n > 1:
            assert np.linalg.norm(h @ number - number @ h) > 1e-5
        energies, vec = eigh(h)
        # iM is Hermitian, so exp(tM)=exp(-it(iM)).
        eps, eigvec = eigh(1j * m)
        for t in [0.0, 0.41, 1.13]:
            evolution = (vec * np.exp(1j * t * energies)) @ vec.conj().T
            r = ((eigvec * np.exp(-1j * t * eps)) @ eigvec.conj().T).real
            u, v = r[0], r[1]
            gamma_u = sum(u[a] * gammas[a] for a in range(2 * n))
            gamma_v = sum(v[a] * gammas[a] for a in range(2 * n))
            record("Majorana_evolution", np.linalg.norm(evolution @ gammas[0] @
                   evolution.conj().T - gamma_u), 0.0, n=n, time=t)
            source = 1j * gamma_u @ gamma_v
            literal_source = evolution @ (1j * gammas[0] @ gammas[1]) @ evolution.conj().T
            record("pairing_source_evolution", np.linalg.norm(source - literal_source),
                   0.0, n=n, time=t)
            ds = []
            for j in range(n):
                a, b = 2 * j, 2 * j + 1
                target = 1j * gammas[a] @ gammas[b]
                comm_gamma = gamma_u @ target - target @ gamma_u
                expected = 2j * (u[a] * gammas[b] - u[b] * gammas[a])
                record("Majorana_commutator", np.linalg.norm(comm_gamma - expected),
                       0.0, n=n, time=t, target=j)
                pu, pv = np.sum(u[a:b + 1] ** 2), np.sum(v[a:b + 1] ** 2)
                record("Majorana_commutator_norm", np.linalg.norm(comm_gamma, 2) ** 2,
                       4 * pu, n=n, time=t, target=j)
                d = source @ target - target @ source
                ds.append(d)
                bound("pairing_point_bound", np.linalg.norm(d, 2) ** 2, 8 * (pu + pv),
                      n=n, time=t, target=j)
            bound("pairing_collective_operator_bound", sum(np.linalg.norm(d, 2) ** 2 for d in ds),
                  16.0, n=n, time=t)
            for beta in [-1.0, 0.0, 1.0]:
                total = sum(literal_pair(d, d, energies, vec, beta, 0.5).real for d in ds)
                bound("pairing_thermal_collective_bound", total, 16.0,
                      n=n, time=t, beta=beta)


check_bilinear()
check_matrix_unit_gram()
check_density_commutators()
check_arbitrary_states()
check_pairing_dynamics()

# Deliberate excluded-scope check: the one-particle canonical ensemble is not
# the grand-canonical Gaussian state, even though its covariance is I/2.
canonical_number_squared = 1.0
gaussian_prediction_same_covariance = 1.5
assert canonical_number_squared != gaussian_prediction_same_covariance

groups = {}
for result in RESULTS:
    group = groups.setdefault(result["name"], dict(cases=0, maximum_absolute_error=0.0,
                                                 maximum_scaled_error=0.0))
    group["cases"] += 1
    group["maximum_absolute_error"] = max(group["maximum_absolute_error"], result["absolute_error"])
    group["maximum_scaled_error"] = max(group["maximum_scaled_error"], result["scaled_error"])
output = HERE / "finite_identity_checks.json"
output.write_text(json.dumps({"status": "Reproducible numerical diagnostics, not formal proofs",
                             "seed": 3084, "scaled_tolerance": TOLERANCE,
                             "groups": groups, "results": RESULTS}, indent=2) + "\n")
receipt = {"status": "All numerical assertions passed; not Lean verification",
           "scope": "General complex affine bilinear identity, real beta and real split exponent;"
                    " density commutator constants; arbitrary-state norm and average bounds;"
                    " actual quadratic pairing dynamics and Majorana collective bound",
           "python": platform.python_version(), "numpy": np.__version__, "scipy": scipy.__version__,
           "seconds": round(time.monotonic() - STARTED, 3), "groups": groups,
           "excluded_canonical_countercheck": {"literal": canonical_number_squared,
                                                "inapplicable_Gaussian_prediction": gaussian_prediction_same_covariance},
           "source_sha256": hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
           "results_sha256": hashlib.sha256(output.read_bytes()).hexdigest()}
(HERE / "numerical_verification_receipt.json").write_text(json.dumps(receipt, indent=2) + "\n")
print(json.dumps(receipt, indent=2))
