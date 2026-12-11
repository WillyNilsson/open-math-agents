#!/usr/bin/env python3
"""Audit the conventional-5D completion of the conditional PC109 potential.

This is a numerical interval certificate with explicit analytic winding-tail
bounds, conditional on mpmath.iv working correctly.  It is not a formal
proof-assistant certificate or a solution of the cosmological-constant problem.

Run with Python 3 and mpmath installed:
    python verify_radion_completion.py

The output JSON is written beside this script.  No network access is required.
See RADION_COMPLETION_AUDIT.md for the analytic reduction, the global proof
outside the compact interval, the density convention, and physical limitations.
"""

from __future__ import annotations

import json
from pathlib import Path

import mpmath
from mpmath import iv, mp


mp.dps = 90
iv.dps = 70
A_TEXT = "1e-40"
R_TEXT = "1.00649800458406713214808965898563177187581488"
ROOT_LEFT = "109.69660929507235604539"
ROOT_RIGHT = "109.69660929507235604540"
LOW_X = "105"
HIGH_X = "120"
DENSITY_UPPER = "384"
DENSITY_LOWER = "382.94"

a, r = iv.mpf(A_TEXT), iv.mpf(R_TEXT)
aa, rr = mp.mpf(A_TEXT), mp.mpf(R_TEXT)
root_box = iv.mpf([ROOT_LEFT, ROOT_RIGHT])
tail_domain = iv.mpf(["105", "122"])
tail_size = iv.mpf("1e-80")
tail_symmetric = iv.mpf(["-1e-80", "1e-80"])
assert r * iv.mpf(HIGH_X) < 122


def polynomial(y):
    """P for F6(x) = 6 C(x) - x C'(x)."""
    return 6 + 6 * y + 7 * y**2 / 3 + y**3 / 3


# Explicit uniform bounds for n >= 2.  For C and its derivatives use
# n^2 times the sum of absolute polynomial coefficients.  For F6, use
# P(n y)/n^5 <= P(y)/n^2 <= P(y)/4 for n >= 2.
q_domain = iv.exp(-tail_domain)
geometric = q_domain**2 / (1 - q_domain)
tail_bounds = {
    "C": (1 + tail_domain + tail_domain**2 / 3) * geometric / 8,
    "C_prime": (tail_domain + tail_domain**2) * geometric / 12,
    "C_second": (tail_domain**2 + tail_domain + 1) * geometric / 6,
    "F6": polynomial(tail_domain) * geometric / 4,
}
assert all(bound < tail_size for bound in tail_bounds.values())


def c_iv(y, order=0):
    if order == 0:
        value = iv.exp(-y) * (1 + y + y**2 / 3)
    elif order == 1:
        value = -iv.exp(-y) * (y + y**2) / 3
    elif order == 2:
        value = iv.exp(-y) * (y**2 - y - 1) / 3
    else:
        raise ValueError(order)
    return value + tail_symmetric


def d_iv(y, order=0):
    return 2 * r**order * c_iv(r * y, order) - c_iv(y, order)


def v_iv(y):
    return a / y**9 + d_iv(y) / y**6


def vp_iv(y):
    return -9 * a / y**10 + d_iv(y, 1) / y**6 - 6 * d_iv(y) / y**7


def vpp_iv(y):
    return (90 * a / y**11 + d_iv(y, 2) / y**6
            - 12 * d_iv(y, 1) / y**7 + 42 * d_iv(y) / y**8)


left_prime = vp_iv(iv.mpf(ROOT_LEFT))
right_prime = vp_iv(iv.mpf(ROOT_RIGHT))
energy_box = v_iv(root_box)
curvature_box = vpp_iv(root_box)
assert left_prime < 0 and right_prime > 0
assert energy_box > 0 and curvature_box > 0
mass_hubble_box = iv.sqrt(2 * root_box**2 * curvature_box / energy_box)


def q_ratio_iv(y):
    """Enclose q(x)/v(x0), retaining useful first-winding correlations.

    q(x)=2*x^(3/2)*v'(x)/sqrt(x0), for A_matter=sqrt(x0/x).
    Rewriting P(r*x)-P(x) before interval evaluation is essential only
    for speed; it does not change the mathematical potential.
    """
    delta_p = ((r - 1) * y
               * (6 + 7 * (r + 1) * y / 3
                  + (r**2 + r + 1) * y**2 / 3))
    e_delta = iv.exp(-(r - 1) * y)
    first_winding_difference = iv.exp(-y) * (
        (1 - 2 * e_delta) * polynomial(y) - 2 * e_delta * delta_p
    )
    # Each F6 tail is positive and <= 1e-80; F6(y)-2F6(r*y)
    # consequently has tail in [-2e-80, +1e-80].
    difference = first_winding_difference + iv.mpf(["-2e-80", "1e-80"])
    derivative = -9 * a / y**10 + difference / y**7
    return 2 * y**iv.mpf("1.5") * derivative / iv.sqrt(root_box) / energy_box


# GLOBAL analytic support bounds for positive v':
# (i) F6(r*x)/F6(x) >= exp(-(r-1)*x)/r, so v'<0 for x<=105;
# (ii) F6(x) <= P(x)*exp(-x)/(1-exp(-x)), and x^3 times this bound
# decreases for x>6; at x=120 it is already <9a, so v'<0 thereafter.
low_support_margin = 2 * iv.exp(-(r - 1) * iv.mpf(LOW_X)) / r
high_x = iv.mpf(HIGH_X)
high_support_ratio = (high_x**3 * polynomial(high_x) * iv.exp(-high_x)
                      / (1 - iv.exp(-high_x)) / (9 * a))
assert low_support_margin > 1
assert high_support_ratio < 1

# Cover [105,120] with dyadic cells.  Accept a cell only when its whole
# interval image is strictly below 384.  Every uncertain cell is bisected.
# This proves a global upper bound; it does not assume a unique q maximum.
stack = [(mp.mpf(LOW_X), mp.mpf(HIGH_X), 0)]
accepted = 0
evaluated = 0
max_depth = 0
max_accepted_upper = None
while stack:
    lo, hi, depth = stack.pop()
    # The endpoints are dyadic rationals and are represented exactly at
    # these precisions/depths.  Decimal conversion preserves them exactly.
    cell = iv.mpf([mp.nstr(lo, 90), mp.nstr(hi, 90)])
    image = q_ratio_iv(cell)
    evaluated += 1
    if image < iv.mpf(DENSITY_UPPER):
        accepted += 1
        max_depth = max(max_depth, depth)
        if max_accepted_upper is None or image.b > max_accepted_upper:
            max_accepted_upper = image.b
    else:
        assert depth < 40, "Unexpected failure to enclose the global bound"
        midpoint = (lo + hi) / 2
        stack.append((lo, midpoint, depth + 1))
        stack.append((midpoint, hi, depth + 1))
    assert evaluated < 1000000, "Unexpectedly large interval cover"

# A single exact test point proves that the global positive maximum is
# above 382.94.  Combined with the cover: 382.94 < rho_crit/V0 < 384.
lower_test_x = iv.mpf("110.59006969")
lower_test_ratio = q_ratio_iv(lower_test_x)
assert lower_test_ratio > iv.mpf(DENSITY_LOWER)


# Independent high-precision point estimates: eight explicit windings,
# with analytic first and second derivatives (no finite differences).
def c_point(y, order=0):
    answer = mp.mpf(0)
    for n in range(1, 9):
        u = n * y
        if order == 0:
            p = 1 + u + u**2 / 3
        elif order == 1:
            p = -(u + u**2) / 3
        elif order == 2:
            p = (u**2 - u - 1) / 3
        else:
            raise ValueError(order)
        answer += mp.exp(-u) * p / n**(5 - order)
    return answer


def d_point(y, order=0):
    return 2 * rr**order * c_point(rr * y, order) - c_point(y, order)


def v_point(y):
    return aa / y**9 + d_point(y) / y**6


def vp_point(y):
    return -9 * aa / y**10 + d_point(y, 1) / y**6 - 6 * d_point(y) / y**7


def vpp_point(y):
    return (90 * aa / y**11 + d_point(y, 2) / y**6
            - 12 * d_point(y, 1) / y**7 + 42 * d_point(y) / y**8)


root = mp.findroot(lambda x: vp_point(x) * x**10 / aa,
                   (mp.mpf("109.69"), mp.mpf("109.70")))
vacuum_max = mp.findroot(lambda x: vp_point(x) * x**10 / aa,
                         (mp.mpf("113.5"), mp.mpf("113.7")))
q_peak = mp.findroot(lambda x: (mp.mpf("1.5") * vp_point(x)
                               + x * vpp_point(x)) * mp.mpf("1e60"),
                     (mp.mpf("110.5"), mp.mpf("110.7")))
assert mp.mpf(ROOT_LEFT) < root < mp.mpf(ROOT_RIGHT)
v0 = v_point(root)
peak_density_ratio = 2 * q_peak**mp.mpf("1.5") * vp_point(q_peak) / mp.sqrt(root) / v0
mass_hubble = mp.sqrt(2 * root**2 * vpp_point(root) / v0)
barrier_field_distance = mp.sqrt(mp.mpf("1.5")) * mp.log(vacuum_max / root)
critical_field_distance = mp.sqrt(mp.mpf("1.5")) * mp.log(q_peak / root)
minimal_b = 3 / (2 * mp.pi**2)
local_threshold_coefficient = (1 - 2 * rr**5) / 90
local_threshold_to_vacuum = local_threshold_coefficient / root / v0
normalized_vacuum_cg_one = aa**2 * minimal_b**3 * v0

result = {
    "status": "Conditional conventional-5D completion audit; not a solution of PC109",
    "certificate_kind": "Explicit analytic tail bounds plus numerical interval arithmetic, trusting mpmath.iv; not proof-assistant formalized",
    "potential": "V=F*v(x), v=a/x^9+[2C(r*x)-C(x)]/x^6; F>0; x=mL",
    "parameters_exact_decimals": {"a": A_TEXT, "r": R_TEXT},
    "mpmath_version": mpmath.__version__,
    "interval_dps": iv.dps,
    "point_dps": mp.dps,
    "vacuum_minimum_certificate": {
        "x_interval": [ROOT_LEFT, ROOT_RIGHT],
        "v_prime_left": str(left_prime),
        "v_prime_right": str(right_prime),
        "v_interval": str(energy_box),
        "v_second_interval": str(curvature_box),
        "radion_mass_over_Hvac_interval": str(mass_hubble_box),
    },
    "tails": {
        "argument_domain": ["105", "122"],
        "bounds": {key: str(value) for key, value in tail_bounds.items()},
        "budget_each": str(tail_size),
    },
    "finite_density_global_certificate": {
        "density_convention": "rho is conserved Einstein rest-mass density; A_matter=sqrt(x0/x), with A(x0)=1",
        "effective_potential": "Veff=F*v(x)+rho*sqrt(x0/x)",
        "critical_ratio_definition": "rho_crit/V0=max_{x>0}[2*x^(3/2)*v'(x)/(sqrt(x0)*v(x0))]",
        "certified_critical_ratio_open_interval": [DENSITY_LOWER, DENSITY_UPPER],
        "consequence": "For rho >= 384*V0, dVeff/dx<0 for every x>0: no homogeneous local stationary point",
        "scope_limit": "A finite object also has gradients and boundary conditions; this certificate alone does not establish dynamical decompactification inside it",
        "positive_v_prime_support_contained_in": [LOW_X, HIGH_X],
        "low_x_support_margin_gt_1": str(low_support_margin),
        "high_x_support_ratio_lt_1": str(high_support_ratio),
        "accepted_interval_cells": accepted,
        "evaluated_interval_cells": evaluated,
        "deepest_bisection": max_depth,
        "largest_accepted_upper_endpoint": str(max_accepted_upper),
        "lower_witness_x": str(lower_test_x),
        "lower_witness_ratio": str(lower_test_ratio),
    },
    "point_estimates_eight_windings": {
        "x_minimum": mp.nstr(root, 65),
        "v_minimum": mp.nstr(v0, 65),
        "x_vacuum_maximum": mp.nstr(vacuum_max, 65),
        "x_density_peak_candidate": mp.nstr(q_peak, 65),
        "rho_peak_over_V0": mp.nstr(peak_density_ratio, 65),
        "m_radion_over_Hvac": mp.nstr(mass_hubble, 65),
        "vacuum_barrier_field_distance_over_M4": mp.nstr(barrier_field_distance, 50),
        "density_peak_field_distance_over_M4": mp.nstr(critical_field_distance, 50),
    },
    "analytic_relations": {
        "canonical_radion": "phi=sqrt(3/2)*M4*log(L/Lref)",
        "matter_coupling": "A_matter=exp[-phi/(sqrt(6)*M4)]",
        "beta_squared": "1/6",
        "linear_scalar_force_over_Newton": "1/3",
        "linear_PPN_gamma": "1/2",
        "bulk_counterterm_sensitivity": "d V_min / d(delta_Lambda5) = Lref^2/L_min > 0",
    },
    "explicit_free_threshold_sector": {
        "content": "Two positive-kinetic real scalars of mass m; one periodic 5D Dirac fermion of mass r*m",
        "scope": "Derives the one-loop winding pair only. Does not derive positive A, protect scalar masses, or cancel local vacuum counterterms",
        "B": mp.nstr(minimal_b, 60),
        "local_DR_threshold": "DeltaLambda5=m^5*(1-2*r^5)/(60*pi^2), before a freely allowed finite cosmological counterterm",
        "dimensionless_delta_v": "[(1-2*r^5)/90]/x",
        "delta_v_over_vacuum_at_original_minimum": mp.nstr(local_threshold_to_vacuum, 60),
        "normalization_if_A_cg_over_M5_cubed": "V0/M4^4=a^2*B^3*v0/cg^2, taking Lref=L0 and M4^2=M5^3*L0",
        "V0_over_M4_fourth_if_cg_one": mp.nstr(normalized_vacuum_cg_one, 60),
        "m_over_M5_if_cg_one": mp.nstr((aa * minimal_b)**(mp.mpf(1) / 3), 60),
    },
}

out = Path(__file__).with_name("radion_completion_results.json")
out.write_text(json.dumps(result, indent=2) + "\n")
print(json.dumps({
    "output": str(out),
    "certified_density_threshold": [DENSITY_LOWER, DENSITY_UPPER],
    "accepted_interval_cells": accepted,
    "m_radion_over_Hvac": mp.nstr(mass_hubble, 25),
    "rho_peak_over_V0": mp.nstr(peak_density_ratio, 25),
    "vacuum_barrier_delta_phi_over_M4": mp.nstr(barrier_field_distance, 25),
}, indent=2))
