#!/usr/bin/env python3
"""Bounded reproducible diagnostics for two written thermal extensions.

These are floating-point diagnostics, not proofs or interval certificates.
Run: python3 verify_written_extensions.py --output written_extensions_diagnostics.json
Only NumPy and SciPy are required. Seed and every case's construction parameters
are recorded. Mathematics/code: ChatGPT. Project direction: Willy Nilsson.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import math
import os
from pathlib import Path
import platform
import sys
import time

# Keep the bounded run deterministic in its scheduling and inexpensive.
os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np
import scipy
from scipy.linalg import expm
from scipy.special import logsumexp


SEED = 202612113084
ABS_TOL = 5e-12
REL_TOL = 5e-11


def hermitian(a):
    return (a + a.conj().T) / 2


def haar_unitary(rng, n):
    z = rng.normal(size=(n, n)) + 1j * rng.normal(size=(n, n))
    q, r = np.linalg.qr(z)
    diagonal = np.diag(r)
    phases = diagonal / np.abs(diagonal)
    return q * phases


def hs_squared(a):
    return float(np.vdot(a, a).real)


def op_norm(a):
    return float(np.linalg.norm(a, ord=2))


def state_function(basis, values):
    return hermitian((basis * values) @ basis.conj().T)


def spectrum(rng, n, span, shape):
    if n == 1:
        logweights = np.zeros(1)
    elif shape == "linear":
        logweights = -np.linspace(0, span, n)
    elif shape == "random":
        logweights = -np.sort(np.r_[0., rng.uniform(0, span, n - 2), span])
    elif shape == "one_outlier":
        logweights = np.r_[0., np.full(n - 1, -span)]
    else:
        raise ValueError(shape)
    logp = logweights - logsumexp(logweights)
    p = np.exp(logp)
    return p, logp


def sech(x):
    a = abs(float(x))
    z = math.exp(-a)
    return 2 * z / (1 + z * z)


def one_minus_sech(x):
    """Stable even at x=0 and tiny nonzero x."""
    a = abs(float(x))
    if a < 40:
        return 2 * math.sinh(a / 2) ** 2 / math.cosh(a)
    return 1 - sech(a)


def array_hash(a):
    return hashlib.sha256(np.ascontiguousarray(a).tobytes()).hexdigest()


def exceeds_tolerance(residual, scale=1.):
    return residual > ABS_TOL + REL_TOL * abs(scale)


def pair_record(case_id, case_seed, n, spans, shapes, mode):
    rng = np.random.default_rng(case_seed)
    p, lp = spectrum(rng, n, spans[0], shapes[0])
    q, lq = spectrum(rng, n, spans[1], shapes[1])
    a = haar_unitary(rng, n)
    b = haar_unitary(rng, n) if mode == "independent_bases" else a.copy()
    if mode == "identical":
        q, lq, b = p.copy(), lp.copy(), a.copy()
    rho, sigma = state_function(a, p), state_function(b, q)
    sr, ss = state_function(a, np.sqrt(p)), state_function(b, np.sqrt(q))
    lr, ls = state_function(a, lp), state_function(b, lq)
    difference = hermitian(lr - ls)
    affinity_complex = np.trace(sr @ ss)
    affinity = float(affinity_complex.real)
    moment = 0.5 * (hs_squared(difference @ sr) + hs_squared(difference @ ss))
    moment_trace = np.trace((rho + sigma) @ difference @ difference) / 2
    norm_difference = float(np.max(np.abs(np.linalg.eigvalsh(difference))))
    overlap = np.abs(a.conj().T @ b) ** 2
    weights = (p[:, None] + q[None, :]) * overlap / 2
    spectral_affinity = float(np.sum(np.sqrt(p[:, None] * q[None, :]) * overlap))
    spectral_moment = float(np.sum(weights * (lp[:, None] - lq[None, :]) ** 2))
    lower_moment = sech(math.sqrt(max(moment, 0.)) / 2)
    lower_norm = sech(norm_difference / 2)
    # Independently diagonalize the constructed states. This does not feed the
    # inequality, but diagnoses loss of positive eigenvalues / logarithm accuracy.
    pe, pu = np.linalg.eigh(rho)
    qe, qu = np.linalg.eigh(sigma)
    positive = bool(pe.min() > 0 and qe.min() > 0)
    log_recovery = None
    if positive:
        log_recovery = max(op_norm(state_function(pu, np.log(pe)) - lr),
                           op_norm(state_function(qu, np.log(qe)) - ls))
    residuals = {
        "moment_affinity_lower_minus_actual": lower_moment - affinity,
        "norm_affinity_lower_minus_actual": lower_norm - affinity,
        "moment_minus_norm_squared": moment - norm_difference ** 2,
        "affinity_minus_one": affinity - 1,
        "minus_affinity": -affinity,
    }
    failed = [key for key, value in residuals.items()
              if exceeds_tolerance(value, max(1., moment, norm_difference ** 2)
                                   if key == "moment_minus_norm_squared" else 1.)]
    return {
        "id": case_id, "seed": case_seed, "dimension": n, "mode": mode,
        "log_spans": list(spans), "spectral_shapes": list(shapes),
        "rho_probabilities": p.tolist(), "sigma_probabilities": q.tolist(),
        "rho_sha256": array_hash(rho), "sigma_sha256": array_hash(sigma),
        "rho_condition_number": float(p.max() / p.min()),
        "sigma_condition_number": float(q.max() / q.min()),
        "smallest_recovered_eigenvalue": float(min(pe.min(), qe.min())),
        "recovered_positive_definite": positive,
        "maximum_log_recovery_op_error": log_recovery,
        "state_commutator_hs_norm": math.sqrt(hs_squared(rho @ sigma - sigma @ rho)),
        "affinity": affinity, "symmetric_log_moment": moment,
        "log_difference_operator_norm": norm_difference,
        "affinity_moment_lower_bound": lower_moment,
        "affinity_norm_lower_bound": lower_norm,
        "spectral_affinity_error": abs(spectral_affinity - affinity),
        "spectral_moment_error": abs(spectral_moment - moment),
        "trace_moment_error": abs(complex(moment_trace) - moment),
        "affinity_imaginary_residual": abs(float(affinity_complex.imag)),
        "rho_trace_error": abs(complex(np.trace(rho)) - 1),
        "sigma_trace_error": abs(complex(np.trace(sigma)) - 1),
        "signed_inequality_residuals": residuals,
        "failed_inequalities": failed,
    }


def symmetric_response(k, x):
    return (hs_squared(x @ k) + hs_squared(k @ x)) / 2


def thermal_values(h, d, beta, energy_values, basis):
    logp = -beta * energy_values
    logp -= logsumexp(logp)
    p = np.exp(logp)
    k = state_function(basis, np.sqrt(p))
    rho = state_function(basis, p)
    c1 = h @ d - d @ h
    c2 = h @ c1 - c1 @ h
    r = symmetric_response(k, d)
    v = symmetric_response(k, c1)
    w = symmetric_response(k, c2)
    q_complex = np.trace(k @ d.conj().T @ k @ d)
    q = float(q_complex.real)
    # This avoids subtracting two nearly equal traces at high temperature.
    skew = hs_squared(k @ d - d @ k) / 2
    dc = basis.conj().T @ d @ basis
    weights = (p[:, None] + p[None, :]) * np.abs(dc) ** 2 / 2
    gaps = energy_values[:, None] - energy_values[None, :]
    spectral = np.array([weights.sum(), np.sum(weights * gaps ** 2),
                         np.sum(weights * gaps ** 4)])
    direct = np.array([r, v, w])
    direct_trace = np.array([
        np.trace(rho @ (x.conj().T @ x + x @ x.conj().T)).real / 2
        for x in (d, c1, c2)
    ])
    bandwidth = float(energy_values.max() - energy_values.min())
    c = abs(beta) / 2
    m = v / r
    wm = w / r
    skew_normalized = skew / r
    # The zero-transfer checks are separate from the positive-moment theorem.
    near_zero = m <= 1e-26 * max(1., bandwidth ** 2)
    fourth_lower = None if near_zero else (m * m / wm) * one_minus_sech(c * math.sqrt(wm / m))
    bandwidth_lower = 0. if bandwidth == 0 else m / bandwidth ** 2 * one_minus_sech(c * bandwidth)
    jensen_upper = one_minus_sech(c * math.sqrt(max(m, 0.)))
    residuals = {
        "skew_minus_jensen_upper_normalized": skew_normalized - jensen_upper,
        "bandwidth_lower_minus_skew_normalized": bandwidth_lower - skew_normalized,
        "moment_feasibility_normalized": m * m - wm,
    }
    if fourth_lower is not None:
        residuals["fourth_lower_minus_skew_normalized"] = fourth_lower - skew_normalized
        residuals["bandwidth_lower_minus_fourth_lower_normalized"] = bandwidth_lower - fourth_lower
    failed = [key for key, value in residuals.items()
              if exceeds_tolerance(value, max(1., m * m, wm)
                                   if key == "moment_feasibility_normalized" else 1.)]
    exp_rho = expm(-beta * (h - float(energy_values.mean()) * np.eye(len(h))))
    exp_rho /= np.trace(exp_rho)
    return {
        "R": r, "V": v, "W": w, "Q": q, "I_commutator": skew,
        "normalized_skew": skew_normalized,
        "fourth_moment_skew_lower_normalized": fourth_lower,
        "bandwidth_skew_lower_normalized": bandwidth_lower,
        "jensen_skew_upper_normalized": jensen_upper,
        "zero_transfer_branch": bool(near_zero),
        "response_minus_overlap_skew_identity_error_normalized": abs((r - q) - skew) / r,
        "spectral_response_errors_scaled": (np.abs(direct - spectral) / np.maximum(1., direct)).tolist(),
        "direct_trace_response_errors_scaled": (np.abs(direct - direct_trace) / np.maximum(1., direct)).tolist(),
        "gibbs_expm_operator_error": op_norm(exp_rho - rho),
        "overlap_imaginary_residual_normalized": abs(float(q_complex.imag)) / r,
        "minimum_gibbs_probability": float(p.min()),
        "signed_inequality_residuals": residuals,
        "failed_inequalities": failed,
    }


def thermal_record(case_id, case_seed, n, width, beta, kind, shift):
    rng = np.random.default_rng(case_seed)
    basis = haar_unitary(rng, n)
    if n == 1 or width == 0:
        energies = np.full(n, shift)
        h = shift * np.eye(n, dtype=complex)
    else:
        energies = np.r_[-width / 2, np.sort(rng.uniform(-width / 2, width / 2, n - 2)), width / 2] + shift
        h = state_function(basis, energies)
    if kind == "complex_nonhermitian":
        d = rng.normal(size=(n, n)) + 1j * rng.normal(size=(n, n))
    elif kind == "hermitian":
        d = hermitian(rng.normal(size=(n, n)) + 1j * rng.normal(size=(n, n)))
    elif kind == "unitary":
        d = haar_unitary(rng, n)
    elif kind == "commuting_complex":
        coefficients = rng.normal(size=n) + 1j * rng.normal(size=n)
        d = (basis * coefficients) @ basis.conj().T
    else:
        raise ValueError(kind)
    d /= op_norm(d)
    result = thermal_values(h, d, beta, energies, basis)
    return {
        "id": case_id, "seed": case_seed, "dimension": n, "nominal_bandwidth": width,
        "inverse_temperature": beta, "probe_kind": kind, "energy_shift": shift,
        "energy_eigenvalues": energies.tolist(), "H_sha256": array_hash(h), "D_sha256": array_hash(d),
        "probe_operator_norm": op_norm(d), "probe_nonhermiticity_hs_norm": math.sqrt(hs_squared(d - d.conj().T)),
        **result,
    }


def saturation_record(case_id, beta, omega, mix, response, requested=None):
    energies = np.array([-omega / 2, omega / 2])
    h = np.diag(energies).astype(complex)
    u = np.array([[math.sqrt(1 - mix), 1j * math.sqrt(mix)],
                  [1j * math.sqrt(mix), math.sqrt(1 - mix)]])
    d = math.sqrt(response) * u
    result = thermal_values(h, d, beta, energies, np.eye(2))
    expected = {
        "R": response,
        "V": response * mix * omega ** 2,
        "W": response * mix * omega ** 4,
        "Q": response * (1 - mix * one_minus_sech(beta * omega / 2)),
        "I_commutator": response * mix * one_minus_sech(beta * omega / 2),
    }
    result["exact_formula_errors_scaled"] = {
        key: abs(result[key] - value) / max(response, abs(value), 1e-300)
        for key, value in expected.items()
    }
    result["unitarity_operator_error"] = op_norm(u.conj().T @ u - np.eye(2))
    if result["fourth_moment_skew_lower_normalized"] is not None:
        result["fourth_moment_saturation_error_normalized"] = abs(
            result["normalized_skew"] - result["fourth_moment_skew_lower_normalized"])
    else:
        result["fourth_moment_saturation_error_normalized"] = 0.
    result["bandwidth_saturation_error_normalized"] = abs(
        result["normalized_skew"] - result["bandwidth_skew_lower_normalized"])
    if requested:
        result["requested_triple_relative_errors"] = {
            key: abs(result[key] - value) / abs(value) for key, value in requested.items()
        }
    return {
        "id": case_id, "inverse_temperature": beta, "gap": omega,
        "mixing_probability": mix, "response_scale": response,
        "requested_feasible_triple": requested,
        "expected_values": expected, **result,
    }


def summarize(records):
    keys = sorted({key for case in records for key in case["signed_inequality_residuals"]})
    extrema = {}
    for key in keys:
        chosen = max((case for case in records if key in case["signed_inequality_residuals"]),
                     key=lambda case: case["signed_inequality_residuals"][key])
        maximum = chosen["signed_inequality_residuals"][key]
        extrema[key] = {"maximum_signed_residual": maximum,
                        "maximum_positive_violation": max(0., maximum), "case_id": chosen["id"]}
    return {"case_count": len(records),
            "failed_cases": [{"id": case["id"], "failed_inequalities": case["failed_inequalities"]}
                             for case in records if case["failed_inequalities"]],
            "residual_extrema": extrema}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=Path(__file__).with_name("written_extensions_diagnostics.json"))
    args = parser.parse_args()
    started = time.monotonic()
    counter = 0

    def seed():
        nonlocal counter
        counter += 1
        return SEED + counter

    pairs = []
    for n in (1, 2, 3, 4, 8, 16, 24):
        for spans in ((0., 0.), (0.1, 0.3), (1., 3.), (6., 2.), (12., 12.), (0., 12.), (12., 0.)):
            for trial in range(3):
                shapes = ("linear", "random", "one_outlier")
                pairs.append(pair_record(f"pair-{len(pairs):04d}", seed(), n, spans,
                                         (shapes[trial], shapes[(trial + 1) % 3]), "independent_bases"))
        for mode in ("identical", "shared_basis"):
            pairs.append(pair_record(f"pair-{len(pairs):04d}", seed(), n, (12., 6.),
                                     ("random", "linear"), mode))

    binary_pairs = []
    for delta in (0., 1e-6, 0.1, 1., 4., 12., 24.):
        p = math.exp(-float(np.logaddexp(0., -delta)))
        q = math.exp(-float(np.logaddexp(0., delta)))
        # Both probabilities are computed independently to retain the small one.
        affinity = 2 * math.sqrt(p * q)
        actual_delta = math.log(p) - math.log(q)
        moment = (p + q) * actual_delta ** 2
        binary_pairs.append({"delta": delta, "probabilities": [p, q], "affinity": affinity,
                             "log_moment": moment, "expected_affinity": sech(delta / 2),
                             "affinity_equality_error": abs(affinity - sech(delta / 2)),
                             "moment_equality_error_scaled": abs(moment - delta ** 2) / max(1., delta ** 2)})

    thermals = []
    for n in (1, 2, 3, 4, 8, 16):
        for width in (0., 0.2, 8.):
            for beta in (-1.5, 0., 0.1, 2.):
                for kind in ("complex_nonhermitian", "hermitian", "unitary", "commuting_complex"):
                    shift = (-3., 0., 17.)[len(thermals) % 3]
                    thermals.append(thermal_record(f"thermal-{len(thermals):04d}", seed(), n, width, beta, kind, shift))

    saturations = []
    for response in (0.25, 1., 4.):
        for omega in (0.1, 1., 5.):
            for mix in (0., 1e-4, 0.2, 0.75, 1.):
                for beta in (0., 0.1, 1., -1.5):
                    saturations.append(saturation_record(f"saturation-{len(saturations):04d}", beta, omega, mix, response))
    rng = np.random.default_rng(SEED + 100000)
    for _ in range(32):
        r = 10 ** rng.uniform(-2, 2)
        v = r * 10 ** rng.uniform(-2, 2)
        feasibility_ratio = 10 ** rng.uniform(0, 2)
        w = feasibility_ratio * v * v / r
        omega = math.sqrt(w / v)
        mix = v * v / (r * w)
        beta = float(rng.choice([-1., 1.])) * rng.uniform(0.01, 12.) / omega
        saturations.append(saturation_record(f"saturation-{len(saturations):04d}", beta, omega, mix, r,
                                             {"R": r, "V": v, "W": w}))

    pair_summary = summarize(pairs)
    pair_summary.update({
        "noncommuting_case_count": sum(case["state_commutator_hs_norm"] > 1e-12 for case in pairs),
        "all_recovered_positive_definite": all(case["recovered_positive_definite"] for case in pairs),
        "max_spectral_affinity_error": max(case["spectral_affinity_error"] for case in pairs),
        "max_spectral_moment_error": max(case["spectral_moment_error"] for case in pairs),
        "max_log_recovery_op_error": max(case["maximum_log_recovery_op_error"] for case in pairs),
        "max_binary_affinity_equality_error": max(case["affinity_equality_error"] for case in binary_pairs),
        "max_binary_moment_equality_error_scaled": max(case["moment_equality_error_scaled"] for case in binary_pairs),
    })
    thermal_summary = summarize(thermals)
    thermal_summary.update({
        "positive_transfer_cases": sum(not case["zero_transfer_branch"] for case in thermals),
        "zero_transfer_cases": sum(case["zero_transfer_branch"] for case in thermals),
        "max_response_overlap_skew_identity_error_normalized": max(case["response_minus_overlap_skew_identity_error_normalized"] for case in thermals),
        "max_spectral_response_error_scaled": max(max(case["spectral_response_errors_scaled"]) for case in thermals),
        "max_direct_trace_response_error_scaled": max(max(case["direct_trace_response_errors_scaled"]) for case in thermals),
        "max_gibbs_expm_operator_error": max(case["gibbs_expm_operator_error"] for case in thermals),
    })
    saturation_summary = summarize(saturations)
    saturation_summary.update({
        "prescribed_feasible_triple_count": 32,
        "feasible_triple_generator_seed": SEED + 100000,
        "max_fourth_moment_saturation_error_normalized": max(case["fourth_moment_saturation_error_normalized"] for case in saturations),
        "max_bandwidth_saturation_error_normalized": max(case["bandwidth_saturation_error_normalized"] for case in saturations),
        "max_exact_formula_error_scaled": max(max(case["exact_formula_errors_scaled"].values()) for case in saturations),
        "max_requested_triple_relative_error": max(max(case["requested_triple_relative_errors"].values()) for case in saturations if case["requested_feasible_triple"]),
        "max_unitarity_operator_error": max(case["unitarity_operator_error"] for case in saturations),
    })
    passed = not any(summary["failed_cases"] for summary in (pair_summary, thermal_summary, saturation_summary))
    passed = passed and pair_summary["all_recovered_positive_definite"]
    receipt = {
        "status": "supporting_float64_diagnostics_not_formal_proofs",
        "passed_at_declared_tolerance": passed,
        "project_direction": "Willy Nilsson", "mathematics_and_code": "ChatGPT",
        "master_seed": SEED, "absolute_tolerance": ABS_TOL, "relative_tolerance": REL_TOL,
        "source_sha256": hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
        "runtime": {"python": sys.version, "numpy": np.__version__, "scipy": scipy.__version__,
                    "platform": platform.platform(), "float_epsilon": np.finfo(float).eps},
        "elapsed_seconds": round(time.monotonic() - started, 3),
        "numerical_cautions": [
            "IEEE binary64 arithmetic and tolerance-based diagnostics; no interval enclosures or theorem certification.",
            "State square roots/logarithms are constructed from their known positive spectra. Independent eigendecomposition reports positivity and log-recovery error.",
            "Random faithful-state condition numbers are at most exp(12); extreme ill-conditioned states are outside this bounded diagnostic scope.",
            "Gibbs probabilities use logsumexp. An independently computed normalized matrix exponential checks the density construction.",
            "Skew information is evaluated as one half of the squared Hilbert-Schmidt commutator norm; R-Q is checked separately because subtraction is unstable near zero.",
            "Fourth-moment residuals are divided by R. Near-zero transfer V/R <= 1e-26*max(1,bandwidth^2) uses a separate zero-transfer branch rather than an unstable W/V ratio.",
            "QR/eigenvector phases and matrix hashes can vary across BLAS/LAPACK builds; seeds, parameters, versions and residuals make the experiment reproducible up to floating-point differences.",
        ],
        "brownian_normalization": {
            "standard_exit_time": "tau = inf{t >= 0: |B_t| = 1}, B standard Brownian motion, E[tau]=1",
            "transform": "E[exp(-s*tau)] = sech(sqrt(2*s))",
            "scaling": "For c=abs(beta)/2, T=c^2*tau/2 gives E[exp(-y*T)]=sech(c*sqrt(y)).",
            "reference": "https://doi.org/10.1017/S144618110900025X, page 447",
            "verification": "Source normalization checked analytically; no Brownian simulation used.",
        },
        "feasible_triple_saturation": {
            "condition": "R>0, V>0, W>=V^2/R",
            "construction": "Omega=sqrt(W/V), r=V^2/(R*W), D=sqrt(R)*U_r, H=diag(-Omega/2,Omega/2)",
            "identities": "R_actual=R, V_actual=R*r*Omega^2=V, W_actual=R*r*Omega^4=W",
            "equality": "I=(V^2/W)*(1-sech(abs(beta)*sqrt(W/V)/2)); R=1 gives a unitary probe",
        },
        "pair_summary": pair_summary, "thermal_summary": thermal_summary,
        "saturation_summary": saturation_summary,
        "faithful_state_cases": pairs, "binary_pair_equalities": binary_pairs,
        "thermal_fourth_moment_cases": thermals, "two_level_saturations": saturations,
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(receipt, indent=2, allow_nan=False) + "\n")
    print(json.dumps({key: receipt[key] for key in (
        "status", "passed_at_declared_tolerance", "elapsed_seconds", "pair_summary", "thermal_summary", "saturation_summary")}, indent=2))
    return 0 if passed else 1


if __name__ == "__main__":
    raise SystemExit(main())
