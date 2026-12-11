#!/usr/bin/env python3
"""Reproducible diagnostics for the fully proved homogeneous-chain theorem.

The checks are numerical evidence, not a proof or interval certificate.
Large finite-chain propagators use 90-digit sine-spectral sums, while their
bounded thermal coefficient uses float64 sine-spectral sums. Full-Fock spin
matrices independently check the thermal reduction at small N.
"""
from pathlib import Path
import hashlib
import json
import math
import platform
import time

import mpmath as mp
import numpy as np
import scipy
from scipy.linalg import eigh
from scipy.special import expit

HERE = Path(__file__).resolve().parent
START = time.monotonic()
mp.mp.dps = 90
TOL = 3e-10
CHECKS = []
PROFILES = []
CALIBRATION = []


def check(name, lhs, rhs, **labels):
    err = float(abs(lhs - rhs))
    scaled = err / max(1.0, float(abs(lhs)), float(abs(rhs)))
    assert scaled < TOL, (name, labels, lhs, rhs, scaled)
    CHECKS.append(dict(name=name, absolute_error=err, scaled_error=scaled, **labels))


def check_bound(name, lhs, rhs, **labels):
    violation = max(0.0, float(lhs - rhs))
    scaled = violation / max(1.0, float(abs(lhs)), float(abs(rhs)))
    assert scaled < TOL, (name, labels, lhs, rhs, scaled)
    CHECKS.append(dict(name=name, violation=violation, scaled_error=scaled, **labels))


I = np.eye(2, dtype=complex)
X = np.array([[0, 1], [1, 0]], dtype=complex)
Y = np.array([[0, -1j], [1j, 0]], dtype=complex)
Z = np.diag([1, -1]).astype(complex)


def tensor(factors):
    out = np.ones((1, 1), dtype=complex)
    for factor in factors:
        out = np.kron(out, factor)
    return out


def site(n, j, matrix):
    return tensor([matrix if k == j else I for k in range(n)])


def spectral_data(n, i, j, beta, g=1.0):
    """Physical site labels i,j are 1,...,N."""
    theta = np.pi * np.arange(1, n + 1) / (n + 1)
    energy = 2 * g * np.cos(theta)
    vi = np.sqrt(2 / (n + 1)) * np.sin(i * theta)
    vj = np.sqrt(2 / (n + 1)) * np.sin(j * theta)
    weights = vi * vj
    fermif = expit(-beta * energy)
    thermals = 0.5 / np.cosh(0.5 * beta * energy)
    return energy, weights, fermif, thermals, float(vi @ (thermals * vi)), float(vj @ (thermals * vj))


def finite_formula(data, t):
    energy, weights, fermif, thermals, sii, sjj = data
    phase = np.exp(1j * t * energy)
    z = np.dot(weights, phase.conj())
    q = np.dot(weights * fermif, phase)
    r = np.dot(weights * thermals, phase)
    c = 16 * (4 * (z * q).imag ** 2 + 2 * abs(z) ** 2 * sii * sjj
              - 2 * (z * z * r * r).real)
    return z, q, r, float(c)


def full_fock_checks():
    for n in range(2, 8):
        xs, ys, zs = [site(n, j, X) for j in range(n)], [site(n, j, Y) for j in range(n)], [site(n, j, Z) for j in range(n)]
        h = sum(0.5 * (xs[j] @ xs[j + 1] + ys[j] @ ys[j + 1]) for j in range(n - 1))
        energy, vec = eigh(h)
        pairs = sorted(set([(1, n), (max(1, n // 3), max(1, n // 3) + 1)]))
        for beta in [0.25, 1.0, 4.0]:
            logp = -beta * energy
            weights = np.exp(logp - np.max(logp))
            weights /= weights.sum()
            sqrt_rho = (vec * np.sqrt(weights)) @ vec.conj().T
            for i, j in pairs:
                data = spectral_data(n, i, j, beta)
                for t in [0.13, 0.77]:
                    evolution = (vec * np.exp(1j * t * energy)) @ vec.conj().T
                    evolved = evolution @ zs[i - 1] @ evolution.conj().T
                    d = evolved @ zs[j - 1] - zs[j - 1] @ evolved
                    literal = np.trace(sqrt_rho @ d.conj().T @ sqrt_rho @ d)
                    z, q, r, formula = finite_formula(data, t)
                    check("literal_finite_spin_Gibbs", literal, formula, N=n, i=i, j=j, beta=beta, time=t)
                    check("pointwise_commutator_norm", np.linalg.norm(d, 2) ** 2,
                          16 * abs(z) ** 2 * (1 - abs(z) ** 2), N=n, i=i, j=j, time=t)


def image_checks():
    grid_size = 32768
    theta = 2 * np.pi * np.arange(grid_size) / grid_size
    energy_grid = 2 * np.cos(theta)
    image_cutoff = 4
    for n in [12, 24, 48, 96]:
        i, distance = n // 3, max(1, n // 12)
        j, ell = i + distance, n + 1
        for beta in [0.5, 2.0]:
            data = spectral_data(n, i, j, beta)
            energy, weights, fermif, thermals, _, _ = data
            kappa = min(1.0, math.asinh(math.pi / (4 * beta)))
            nu = 2 * math.sinh(kappa)
            for t in [0.0, 0.37 * distance]:
                for symbol in ["propagator", "fermi_time", "thermal_time"]:
                    if symbol == "propagator":
                        grid = np.exp(-1j * t * energy_grid)
                        finite = np.dot(weights, np.exp(-1j * t * energy))
                    elif symbol == "fermi_time":
                        grid = expit(-beta * energy_grid) * np.exp(1j * t * energy_grid)
                        finite = np.dot(weights * fermif, np.exp(1j * t * energy))
                    else:
                        grid = 0.5 / np.cosh(0.5 * beta * energy_grid) * np.exp(1j * t * energy_grid)
                        finite = np.dot(weights * thermals, np.exp(1j * t * energy))
                    coefficients = np.fft.ifft(grid)
                    def coefficient(order):
                        return coefficients[order % grid_size]
                    images = sum(coefficient(i - j + 2 * m * ell) -
                                 coefficient(i + j + 2 * m * ell)
                                 for m in range(-image_cutoff, image_cutoff + 1))
                    omitted_image_bound = (2 * math.exp(nu * abs(t)) *
                        (math.exp(-kappa * (2 * (image_cutoff + 1) * ell - abs(i - j))) +
                         math.exp(-kappa * (2 * (image_cutoff + 1) * ell - abs(i + j)))) /
                        (1 - math.exp(-2 * kappa * ell)))
                    # Fourier-grid alias errors are exponentially smaller than
                    # float64 rounding for this fixed grid and these parameters.
                    check_bound("finite_image_formula", abs(finite - images),
                                omitted_image_bound, N=n, beta=beta, time=t, symbol=symbol)
                    boundary_bound = 4 * math.exp(nu * abs(t) - kappa * n / 2) / (1 - math.exp(-2 * kappa * ell))
                    check_bound("finite_boundary_bound", abs(finite - coefficient(i - j)),
                                boundary_bound, N=n, beta=beta, time=t, symbol=symbol)


def debye_constant(v):
    upper = (1 + v) / 2
    bmin = mp.sqrt(1 - upper ** 2)
    c = 2 * bmin / mp.pi ** 2
    return (1 / (32 * c ** mp.mpf("2.5")) +
            5 / (192 * c ** mp.mpf("3.5")) +
            8 / (mp.e * mp.pi ** 2 * bmin ** mp.mpf("1.5"))) / mp.sqrt(2)


def uniform_debye_checks():
    for alpha_string in ["0.2", "0.7", "1.443635475178810342493276740273105269405553003156981558983054506321818", "2.4"]:
        alpha = mp.mpf(alpha_string)
        v = 1 / mp.cosh(alpha)
        cd = debye_constant(v)
        for order in [4, 16, 64, 256]:
            for w in [v / 2, v, (1 + v) / 2]:
                b = mp.sqrt(1 - w * w)
                a = mp.acosh(1 / w)
                leading = mp.exp(order * (b - a)) / mp.sqrt(2 * mp.pi * order * b)
                relative_error = abs(mp.besselj(order, order * w) / leading - 1)
                check_bound("explicit_uniform_Debye_bound", relative_error, cd / order,
                            alpha=float(alpha), d=order, w=float(w),
                            observed_relative_error=float(relative_error),
                            proved_upper_bound=float(cd / order))


def high_precision_propagator_data(n, i, j):
    """Pair the exact sine-spectrum terms; N is even in the profile tests."""
    assert n % 2 == 0
    ell = mp.mpf(n + 1)
    energies, weights = [], []
    for r in range(1, n // 2 + 1):
        theta = mp.pi * r / ell
        energies.append(2 * mp.cos(theta))
        weights.append(2 * mp.sin(i * theta) * mp.sin(j * theta) / ell)
    return energies, weights, (j - i) % 2


def high_precision_propagator(data, t):
    energies, weights, odd = data
    if odd:
        return -2j * mp.fsum(w * mp.sin(t * e) for w, e in zip(weights, energies))
    return 2 * mp.fsum(w * mp.cos(t * e) for w, e in zip(weights, energies))


def finite_profile_convergence():
    alpha = mp.asinh(2)
    v, beta = 1 / mp.cosh(alpha), 1.0
    b = mp.tanh(alpha)
    s0 = mp.quad(lambda k: 1 / (2 * mp.cosh(mp.cos(k))), [-mp.pi, 0, mp.pi]) / (2 * mp.pi)
    a0 = 16 * s0 * s0 / (mp.pi * b)
    for distance in [5, 10, 20, 40, 80, 160]:
        n = 32 * distance
        i, j = n // 3, n // 3 + distance
        data = spectral_data(n, i, j, beta)
        energy, weights, fermif, thermals, sii, sjj = data
        mp_data = high_precision_propagator_data(n, i, j)
        center = v * distance / 2
        width = mp.mpf(distance) ** mp.mpf("0.25") / 4
        samples = []
        for sample in range(9):
            shift = width * (mp.mpf(sample) / 4 - 1)
            t = center + shift
            z = high_precision_propagator(mp_data, t)
            infinite_z = (-mp.j) ** distance * mp.besselj(distance, 2 * t)
            phase = np.exp(1j * float(t) * energy)
            q = np.dot(weights * fermif, phase)
            r = np.dot(weights * thermals, phase)
            direction = complex(z / abs(z))
            coefficient = 16 * (4 * (direction * q).imag ** 2 + 2 * sii * sjj -
                                2 * (direction ** 2 * r ** 2).real)
            assert coefficient > 0
            log_actual = 2 * mp.log(abs(z)) + mp.log(coefficient)
            log_fit = mp.log(a0) - mp.log(distance) - 2 * alpha * distance + 8 * t
            delta = log_actual - log_fit
            samples.append(dict(time=float(t), log_signal=float(log_actual),
                                relative_fit_error=float(abs(mp.expm1(delta))),
                                log_fit_error=float(abs(delta)),
                                finite_vs_infinite_amplitude_relative_error=float(abs(z / infinite_z - 1)),
                                thermal_coefficient=float(coefficient),
                                relative_thermal_coefficient_error=float(abs(coefficient / (32 * s0 * s0) - 1))))
        PROFILES.append(dict(N=n, d=distance, beta=beta, g=1.0, alpha=float(alpha), rate=8.0,
                             center=float(center), half_width=float(width), samples=samples,
                             max_sampled_relative_fit_error=max(s["relative_fit_error"] for s in samples),
                             max_sampled_log_fit_error=max(s["log_fit_error"] for s in samples),
                             max_relative_boundary_error=max(s["finite_vs_infinite_amplitude_relative_error"] for s in samples)))
        # This checks the actual finite path and the derived analytic relative
        # boundary estimate, not just an infinite-chain approximation.
        kappa = min(mp.mpf(1), mp.asinh(mp.pi / 4))
        nu = 2 * mp.sinh(kappa)
        lower_arg = v / 2
        i_minus = mp.acosh(1 / lower_arg) - mp.sqrt(1 - lower_arg ** 2)
        cd = debye_constant(v)
        if distance >= 2 * cd:
            min_amp = mp.exp(-distance * i_minus) / (2 * mp.sqrt(2 * mp.pi * distance))
            boundary = 4 * mp.exp(nu * (center + width) - kappa * n / 2) / (1 - mp.exp(-2 * kappa * (n + 1)))
            check_bound("profile_relative_boundary_bound", PROFILES[-1]["max_relative_boundary_error"],
                        boundary / min_amp, N=n, d=distance)


def rounded_calibration_checks():
    for alpha in [mp.mpf("0.4"), mp.asinh(2), mp.mpf("2.4")]:
        beta = mp.mpf(1)
        s0 = mp.quad(lambda k: 1 / (2 * mp.cosh(beta * mp.cos(k))), [-mp.pi, 0, mp.pi]) / (2 * mp.pi)
        a0 = 16 * s0 * s0 / (mp.pi * mp.tanh(alpha))
        for power in [8, 16, 32, 64, 128, 256, 512, 1024, 2048, 4096]:
            n = 1 << power
            ell = power * mp.log(2)
            raw = int(mp.floor((ell - mp.log(ell)) / (2 * alpha)))
            d = min(n // 12, max(1, raw))
            q = ell - mp.log(ell) - 2 * alpha * d
            na = mp.exp(ell) * a0 / d * mp.exp(-2 * alpha * d)
            calibrated = a0 * ell / d * mp.exp(q)
            check("rounded_prefactor_exact_identity", na, calibrated,
                  log2_N=power, alpha=float(alpha), d=d)
            sufficient = d == raw and ell / (4 * alpha) <= d <= ell / (2 * alpha)
            if sufficient:
                check_bound("prefactor_lower", 2 * alpha * a0, na,
                            log2_N=power, alpha=float(alpha), d=d)
                check_bound("prefactor_upper", na, 4 * alpha * a0 * mp.exp(2 * alpha),
                            log2_N=power, alpha=float(alpha), d=d)
            CALIBRATION.append(dict(log2_N=power, alpha=float(alpha), d=d,
                                    N_times_prefactor=float(na),
                                    bounded_rounding_error=float(q),
                                    sufficient_two_sided_condition=bool(sufficient)))


full_fock_checks()
image_checks()
uniform_debye_checks()
finite_profile_convergence()
rounded_calibration_checks()

groups = {}
for item in CHECKS:
    g = groups.setdefault(item["name"], dict(cases=0, maximum_scaled_error_or_violation=0.0))
    g["cases"] += 1
    g["maximum_scaled_error_or_violation"] = max(g["maximum_scaled_error_or_violation"], item["scaled_error"])

payload = dict(status="Numerical diagnostics only; not a universal proof or interval certificate",
               precision=dict(spectral_propagator_decimal_digits=mp.mp.dps,
                              thermal_coefficient="float64", scaled_assertion_tolerance=TOL),
               groups=groups, checks=CHECKS, finite_path_profile_convergence=PROFILES,
               rounding_calibration=CALIBRATION,
               profile_scope="The convergence table uses N=32d to test the full finite-chain local profile. "
                             "It is not the final inverse-N calibrated sequence; rounding is checked separately and proved in the paper.")
output = HERE / "homogeneous_validation.json"
output.write_text(json.dumps(payload, indent=2) + "\n")
receipt = dict(status="All numerical assertions passed; full finite-model sampled convergence recorded",
               python=platform.python_version(), numpy=np.__version__, scipy=scipy.__version__,
               mpmath=mp.__version__, seconds=round(time.monotonic() - START, 3),
               groups=groups,
               finite_profile_summary=[{k: row[k] for k in
                   ["N", "d", "max_sampled_relative_fit_error", "max_sampled_log_fit_error", "max_relative_boundary_error"]}
                   for row in PROFILES],
               source_sha256=hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
               results_sha256=hashlib.sha256(output.read_bytes()).hexdigest(),
               scope=payload["profile_scope"])
(HERE / "numerical_verification_receipt.json").write_text(json.dumps(receipt, indent=2) + "\n")
print(json.dumps(receipt, indent=2))
