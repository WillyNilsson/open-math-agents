#!/usr/bin/env python3
"""Exact symbolic checks of representative Hamiltonian-lift obstructions."""
import json
from itertools import product
from pathlib import Path
import sympy as sp


if not __debug__:
    raise RuntimeError("Run without -O: assertions are part of this verification")

def main():
    x, y, v, w, theta = z = sp.symbols('x y v w theta', real=True)
    aux = sp.symbols('a0:5', real=True)
    m, T = sp.symbols('m T', positive=True)
    F = sp.Matrix([v, w, -x + sp.sin(theta)*w, -y - sp.sin(theta)*v, 1])
    E = (x*x + y*y + v*v + w*w)/2
    assert sp.simplify(sum(sp.diff(E, zi)*fi for zi, fi in zip(z, F))) == 0
    K = sum(ai*fi for ai, fi in zip(aux, F)) + sum(ai*ai for ai in aux)/(2*m)
    zero = {ai: 0 for ai in aux}
    assert all(sp.simplify(sp.diff(K, ai).subs(zero)-fi) == 0 for ai, fi in zip(aux, F))
    assert all(sp.simplify(sp.diff(K, zi).subs(zero)) == 0 for zi in z)
    assert K.subs(zero) == 0
    after_adding_E = [-sp.diff(K+E, zi).subs(zero) for zi in z]
    assert after_adding_E == [-x, -y, -v, -w, 0]

    # All polynomials of total degree <=3 on two canonical factors.
    q, p, c, I = variables = sp.symbols('q p c I', real=True)
    powers = [e for e in product(range(4), repeat=4) if sum(e) <= 3]
    coeffs = sp.symbols('b0:'+str(len(powers)))
    H = sum(b*sp.prod(t**e for t, e in zip(variables, powers_i))
            for b, powers_i in zip(coeffs, powers))
    equations = []
    for slow in (q, p):
        for fast in (c, I):
            equations.extend(sp.Poly(sp.diff(H, slow, fast), variables).coeffs())
    mat, rhs = sp.linear_eq_to_matrix(equations, coeffs)
    mixed = [i for i, e in enumerate(powers) if sum(e[:2]) and sum(e[2:])]
    assert mat.rank() == len(mixed) == 16
    assert set(mat.rref()[1]) == set(mixed)
    assert len(coeffs) - mat.rank() == 19

    # Proposed magnetic brackets plus an independent canonical clock.
    q1, q2, p1, p2, c, I = coords = sp.symbols('q1 q2 p1 p2 c I', real=True)
    B = sp.zeros(6)
    for i, j in [(0, 2), (1, 3), (4, 5)]:
        B[i,j], B[j,i] = 1, -1
    B[2,3], B[3,2] = sp.sin(c), -sp.sin(c)
    def bracket(f, g):
        return sp.expand(sum(sp.diff(f, coords[i])*B[i,j]*sp.diff(g, coords[j])
                             for i in range(6) for j in range(6)))
    defect = sp.simplify(bracket(I,bracket(p1,p2)) + bracket(p1,bracket(p2,I))
                         + bracket(p2,bracket(I,p1)))
    assert defect == -sp.cos(c)

    # Conditional Gaussian identities and density envelope optimizer.
    a, f = sp.symbols('a f', real=True)
    assert sp.expand(a*f+a*a/(2*m) - ((a+m*f)**2/(2*m)-m*f*f/2)) == 0
    assert sp.simplify(f+(-m*f)/m) == 0
    assert sp.simplify(m*T/m**2 - T/m) == 0
    variance, r, d = sp.symbols('variance r d', positive=True)
    log_density = -d*sp.log(2*sp.pi*variance)/2-r*r/(2*variance)
    derivative = sp.diff(log_density, variance)
    assert sp.simplify(derivative-(r*r-d*variance)/(2*variance**2)) == 0
    assert sp.simplify(derivative.subs(variance,r*r/d)) == 0
    assert sp.simplify(sp.diff(log_density,variance,2).subs(variance,r*r/d)+d**3/(2*r**4)) == 0

    result = {"status": "pass", "sympy_version": sp.__version__,
              "scope": "finite exact symbolic checks; general theorems are written proofs",
              "magnetic_like_energy_derivative": "0",
              "zero_section_flow_matches": True,
              "zero_section_hamiltonian": "0",
              "added_original_energy_normal_velocity": list(map(str,after_adding_E)),
              "cubic_product_ansatz_coefficients": len(coeffs),
              "forbidden_mixed_coefficients": len(mixed),
              "constraint_rank": mat.rank(), "pure_factor_kernel_dimension": 19,
              "naive_magnetic_clock_jacobi_defect": str(defect),
              "conditional_velocity_mean": "0", "conditional_velocity_variance": "T/m",
              "density_envelope_optimal_variance": "r**2/d",
              "one_dimensional_relative_tube_0_1_bound": str(sp.N(2/(9*sp.sqrt(2*sp.pi*sp.E)), 20))}
    path = Path(__file__).with_name('lift_checks.json')
    path.write_text(json.dumps(result, indent=2)+'\n')
    print(json.dumps({"status": "pass", "output": path.name,
                      "checks": "lift, energy, canonical product, Jacobi, Gaussian"}))


if __name__ == '__main__':
    main()
