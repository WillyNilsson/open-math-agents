"""Exploratory numerical checks; not Lean proofs or asymptotic certificates.

Checks the newly derived exact finite-Fock regularized quadratic identity,
its rank-two density-commutator specialization, the homogeneous bulk thermal
factor, and the Debye exponential-window constants.
"""

from pathlib import Path
import json
import math
import numpy as np
from scipy.linalg import eigh
from scipy.special import jv, expit
from scipy.integrate import quad
import mpmath as mp

OUT = Path(__file__).with_suffix('.json')
I2 = np.eye(2, dtype=complex)
Z = np.diag([1, -1]).astype(complex)
LOWER = np.array([[0, 0], [1, 0]], dtype=complex)

def tensor(mats):
    out = np.ones((1, 1), dtype=complex)
    for mat in mats:
        out = np.kron(out, mat)
    return out

def fields(n):
    return [tensor([Z] * j + [LOWER] + [I2] * (n - j - 1)) for j in range(n)]

def many_body(h, cs):
    out = np.zeros_like(cs[0])
    for i in range(len(cs)):
        for j in range(len(cs)):
            out += h[i, j] * (cs[i].conj().T @ cs[j])
    return out

def one_particle_functions(h, beta):
    e, v = eigh(h)
    f = (v * expit(-beta * e)) @ v.conj().T
    s = (v * (0.5 / np.cosh(0.5 * beta * e))) @ v.conj().T
    return e, v, f, s

def exact_fock_check(n, beta, t, complex_hopping=False):
    h = np.diag(np.linspace(-0.2, 0.3, n)).astype(complex)
    for j in range(n - 1):
        phase = np.exp(0.3j * (j + 1)) if complex_hopping else 1
        h[j, j + 1] = (0.7 + 0.1 * j) * phase
        h[j + 1, j] = h[j, j + 1].conjugate()
    cs = fields(n)
    h_many = many_body(h, cs)
    E, V = eigh(h_many)
    weights = np.exp(-beta * (E - E.min()))
    weights /= weights.sum()
    k = (V * np.sqrt(weights)) @ V.conj().T
    evolution = (V * np.exp(1j * t * E)) @ V.conj().T
    i, j = (0, n - 1) if n < 4 else (1, n - 2)
    a = np.eye(2 ** n) - 2 * cs[i].conj().T @ cs[i]
    b = np.eye(2 ** n) - 2 * cs[j].conj().T @ cs[j]
    at = evolution @ a @ evolution.conj().T
    d = at @ b - b @ at
    literal = np.trace(k @ d.conj().T @ k @ d).real
    e, v, f, s = one_particle_functions(h, beta)
    u = (v * np.exp(1j * t * e)) @ v.conj().T[:, i]
    ej = np.eye(n, dtype=complex)[:, j]
    z = np.vdot(u, ej)
    x = z * np.outer(u, ej.conj()) - z.conjugate() * np.outer(ej, u.conj())
    quadratic = 16 * (abs(np.trace(f @ x)) ** 2 + np.trace(s @ x.conj().T @ s @ x).real)
    q, r = np.vdot(ej, f @ u), np.vdot(ej, s @ u)
    sii, sjj = np.vdot(u, s @ u).real, s[j, j].real
    expanded = 16 * (4 * (z * q).imag ** 2 + 2 * abs(z) ** 2 * sii * sjj
                     - 2 * (z * z * r * r).real)
    operator_error = np.max(np.abs(d - 4 * many_body(x, cs)))
    return {'n': n, 'beta': beta, 'time': t, 'complex_hopping': complex_hopping,
            'literal_gibbs': float(literal), 'quadratic_formula': float(quadratic),
            'rank_two_formula': float(expanded),
            'operator_error': float(operator_error),
            'formula_error': float(abs(literal - quadratic)),
            'rank_two_error': float(abs(quadratic - expanded))}

fock = [exact_fock_check(n, beta, t, complex_hopping)
        for n in range(2, 7) for beta in [0.2, 1.0, 3.0]
        for t in [0.17, 0.83] for complex_hopping in [False, True]]

g, beta, alpha = 1.0, 1.0, math.asinh(2.0)
rate = 4 * g * math.sinh(alpha)
s0 = quad(lambda k: 0.5 / math.cosh(beta * g * math.cos(k)), -math.pi, math.pi,
          epsabs=1e-13, epsrel=1e-13)[0] / (2 * math.pi)
ks = np.linspace(-np.pi, np.pi, 131072, endpoint=False)
energy = 2 * g * np.cos(ks)
fermif = expit(-beta * energy)
thermals = 0.5 / np.cosh(0.5 * beta * energy)
bulk = []
for distance in [4, 8, 16, 32, 64, 128]:
    t = distance / (2 * g * math.cosh(alpha))
    z = (-1j) ** distance * jv(distance, 2 * g * t)
    # u=e^{+i h t}e_i; its jth matrix element carries the opposite time sign.
    phase = np.exp(1j * (ks * distance + t * energy))
    q, r = np.mean(fermif * phase), np.mean(thermals * phase)
    coefficient = 16 * (4 * ((z / abs(z)) * q).imag ** 2 + 2 * s0 * s0
                        - 2 * (((z / abs(z)) ** 2) * r * r).real)
    bulk.append({'distance': distance, 'time': t, 'thermal_cross_f': float(abs(q)),
                 'thermal_cross_s': float(abs(r)),
                 'C_over_U_squared': float(coefficient),
                 'limiting_coefficient': float(32 * s0 * s0),
                 'relative_coefficient_error': float(abs(coefficient / (32 * s0 * s0) - 1))})

mp.mp.dps = 70
aa = mp.asinh(2)
debye = []
for distance in [20, 80, 320, 1280]:
    d = mp.mpf(distance)
    center = d / (2 * mp.cosh(aa))
    width = d ** mp.mpf('0.25') / 4
    # Thermal prefactor cancels in this ratio, leaving the Bessel window.
    log_prefactor = -mp.log(2 * mp.pi * d * mp.tanh(aa)) - 2 * aa * d
    errors = []
    for index in range(81):
        shift = width * (mp.mpf(index) / 40 - 1)
        t = center + shift
        log_actual = 2 * mp.log(abs(mp.besselj(distance, 2 * t)))
        log_reference = log_prefactor + 8 * t
        errors.append(abs(mp.exp(log_actual - log_reference) - 1))
    debye.append({'distance': distance, 'center': float(center), 'half_width': float(width),
                  'maximum_relative_fit_error': float(max(errors)),
                  'predicted_log_curvature_at_center': float(-20 * mp.sqrt(5) / d)})

boundary = []
mp.mp.dps = 100
for n, distance in [(16, 3), (32, 5), (64, 9)]:
    i, j = n // 3, n // 3 + distance  # physical site labels are 1,...,N
    t = mp.mpf(distance) / (2 * mp.cosh(aa))
    def kernel(order):
        return (-mp.j) ** order * mp.besselj(order, 2 * t)
    spectral = sum(2 * mp.sin(mp.pi * r * i / (n + 1)) *
                   mp.sin(mp.pi * r * j / (n + 1)) /
                   (n + 1) * mp.exp(-2 * mp.j * t * mp.cos(mp.pi * r / (n + 1)))
                   for r in range(1, n + 1))
    images = sum(kernel(i - j + 2 * m * (n + 1)) -
                 kernel(i + j + 2 * m * (n + 1)) for m in range(-3, 4))
    infinite = kernel(distance)
    boundary.append({'N': n, 'i': i, 'j': j, 'time': float(t),
                     'finite_vs_truncated_image_absolute_error': float(abs(spectral - images)),
                     'finite_vs_infinite_relative_error': float(abs(spectral / infinite - 1))})

report = {'status': 'Exploratory floating-point and high-precision diagnostics; not Lean verification',
          'finite_fock_cases': len(fock),
          'maximum_operator_identity_error': max(x['operator_error'] for x in fock),
          'maximum_literal_gibbs_formula_error': max(x['formula_error'] for x in fock),
          'maximum_rank_two_expansion_error': max(x['rank_two_error'] for x in fock),
          'parameters': {'g': g, 'beta': beta, 'alpha': alpha, 'rate': rate, 's0': s0,
                         'signal_exponent': 1 - math.tanh(alpha) / alpha},
          'finite_fock_results': fock, 'bulk_thermal_factor': bulk, 'debye_window': debye,
          'finite_boundary_checks': boundary}
OUT.write_text(json.dumps(report, indent=2) + '\n')
print(json.dumps({k: v for k, v in report.items() if k != 'finite_fock_results'}, indent=2))
