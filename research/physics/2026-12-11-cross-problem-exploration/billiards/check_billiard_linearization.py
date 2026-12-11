"""Reproducible checks for the circle-based obstruction in BIRKHOFF_REDUCTION.md.

This is a diagnostic of explicit formulas, not a proof of Birkhoff rigidity.
The universal argument is the elementary differentiation in the note.
"""
import json
from pathlib import Path
import platform
import mpmath as mp
import sympy as sp

if not __debug__:
    raise RuntimeError("Run without -O: assertions are part of this verification")

mp.mp.dps = 80
q, j = sp.symbols("q j", integer=True, positive=True)
profile = j * (q-j)
second_difference = sp.expand(profile.subs(j,j-1)-2*profile+profile.subs(j,j+1))
assert second_difference == -2
derivative = 6*q*profile/(q*q-1)
assert sp.simplify(derivative.subs(j,0)) == 0
assert sp.simplify(derivative.subs(j,q)) == 0
linearized_residual = sp.simplify(
    (derivative.subs(j,j-1)-2*derivative+derivative.subs(j,j+1))
    + 12*q/(q*q-1)
)
assert linearized_residual == 0

# With a=pi/q, sin((q-1)a)=sin(a) and sin((q+1)a)=-sin(a).
# This is the exact universal product-to-sum evaluation, independently of
# the numerical quadratures below.  The stated range q>=3 avoids q^2=1.
angle=sp.symbols("angle",real=True)
integral_from_endpoints=-6*(sp.sin(sp.pi-angle)/(2*(q-1))
                          +sp.sin(sp.pi+angle)/(2*(q+1)))
kernel_integral_residual=sp.simplify(integral_from_endpoints
                                    +6*sp.sin(angle)/(q*q-1))
assert kernel_integral_residual == 0

rows=[]
for n in [3,4,8,16,32,64]:
    a=mp.pi/n
    step=2*a
    kernel=lambda z: 2+mp.cos(a)-3*mp.cos(min(z,step-z))
    integral=mp.quad(lambda z:kernel(z)*mp.cos(n*z),[0,a,step])
    expected=-6*mp.sin(a)/(n*n-1)
    multiplier=n**3*mp.sin(a)/(mp.pi*(n*n-1))
    maximum=max(6*mp.mpf(n)*k*(n-k)/(n*n-1) for k in range(n+1))
    error=abs(integral-expected)
    assert error < mp.mpf("1e-70")
    rows.append({
        "q":n,
        "kernel_integral":mp.nstr(integral,45),
        "integral_formula_absolute_error":mp.nstr(error,8),
        "selected_action_multiplier":mp.nstr(multiplier,30),
        "max_unscaled_mesh_derivative":mp.nstr(maximum,30),
        "q_squared_scaled_mesh_derivative":mp.nstr(n*n*maximum,30),
        "max_derivative_divided_by_q":mp.nstr(maximum/n,30)
    })

# An infinitesimal heat deformation of a noncircular ellipse is not tangent
# to the finite-dimensional family of ellipses.  The identity needed for a
# tangent deformation is (a+b*cos(2t))*R(t) = constant, with R of degree two.
# Its degree-four coefficients force both nonconstant coefficients of R to
# vanish; the remaining degree-two coefficient then forces its constant to
# vanish when b != 0.  This cannot equal 2 det(A)>0.
t,a,b,c,d,e=sp.symbols("t a b c d e", real=True)
expr=sp.expand_trig((a+b*sp.cos(2*t))*(c+d*sp.cos(2*t)+e*sp.sin(2*t)))
coefficients={
    "cos4":sp.simplify(sp.integrate(expr*sp.cos(4*t),(t,0,2*sp.pi))/sp.pi),
    "sin4":sp.simplify(sp.integrate(expr*sp.sin(4*t),(t,0,2*sp.pi))/sp.pi),
    "cos2_after_d_e_zero":sp.simplify(sp.integrate(expr.subs({d:0,e:0})*sp.cos(2*t),(t,0,2*sp.pi))/sp.pi),
}
assert coefficients == {"cos4":b*d/2,"sin4":b*e/2,"cos2_after_d_e_zero":b*c}

report={
    "passed":True,
    "proof_certificate":False,
    "purpose":"Explicit formula checks; neither a full billiard solution nor a counterexample to it",
    "versions":{"python":platform.python_version(),"sympy":sp.__version__,"mpmath":mp.__version__},
    "conventions":{"integer_q_minimum":3,"internal_j":"1,...,q-1", "endpoints":"w_0=w_q=0", "angular_period":"2*pi", "support_C2_norm":"max of derivative suprema for orders 0,1,2"},
    "precision_decimal_digits":mp.mp.dps,
    "symbolic_second_difference":str(second_difference),
    "symbolic_linearized_residual":str(linearized_residual),
    "symbolic_kernel_integral_residual":str(kernel_integral_residual),
    "ellipse_heat_tangency_coefficients":{k:str(v) for k,v in coefficients.items()},
    "rows":rows,
}
out=Path(__file__).with_name("billiard_linearization_diagnostics.json")
out.write_text(json.dumps(report,indent=2)+"\n")
print(json.dumps({"passed":True,"cases":len(rows),"output":str(out)},indent=2))
