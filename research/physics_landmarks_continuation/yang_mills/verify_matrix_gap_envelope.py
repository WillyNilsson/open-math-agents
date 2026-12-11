"""Exact matrix-correlator certificate for the finite-data gap envelope.

This is a spectral/transfer-operator construction, not a Yang--Mills model.
All certificate assertions use rational arithmetic. Decimal values are display only.
"""
from pathlib import Path
import hashlib
import json
import sympy as sp

HERE = Path(__file__).resolve().parent
Q = sp.Rational
I2 = sp.eye(2)
T = sp.diag(Q(1,5), Q(2,5), Q(3,5), Q(4,5))
V = sp.Matrix([[Q(1,2),Q(7,10)], [Q(1,2),Q(1,10)],
               [Q(1,2),-Q(1,10)], [Q(1,2),-Q(7,10)]])
assert V.T*V == I2
M = [V.T*(T**k)*V for k in range(4)]
assert M[1]*M[2] != M[2]*M[1]  # genuinely noncommuting matrix moments
H0 = sp.BlockMatrix([[M[0],M[1]],[M[1],M[2]]]).as_explicit()
H1 = sp.BlockMatrix([[M[1],M[2]],[M[2],M[3]]]).as_explicit()
K = V.row_join(T*V)
assert K.det() != 0
assert H0 == K.T*K and H1 == K.T*T*K

def principal_minors(A):
    assert A == A.T
    ds = [sp.factor(A[:k,:k].det()) for k in range(1,A.rows+1)]
    assert all(v > 0 for v in ds)
    return [str(v) for v in ds]

base_checks = {"H0": principal_minors(H0), "H1": principal_minors(H1),
               "H0_minus_H1": principal_minors(H0-H1)}
z=sp.symbols('z')
char = sp.factor((H1-z*H0).det()/H0.det())
assert sp.expand(char-sp.prod(z-v for v in T.diagonal())) == 0

# Add a full-rank normalized uniform matrix spectral tail on [9/10,1].
# Subtract its exact first four moments before finite polynomial reconstruction.
epsilon=Q(1,10**6)
c=Q(9,10)
nu=[sp.factor((1-c**(k+1))/((1-c)*(k+1))) for k in range(4)]
R=[sp.simplify(M[k]-epsilon*nu[k]*I2) for k in range(4)]
R0=sp.BlockMatrix([[R[0],R[1]],[R[1],R[2]]]).as_explicit()
R1=sp.BlockMatrix([[R[1],R[2]],[R[2],R[3]]]).as_explicit()
residual_checks={"R1":principal_minors(R1),
                 "c_R0_minus_R1":principal_minors(c*R0-R1)}
# On the monomial coefficient space with inner product R0, J is positive
# self-adjoint and has spectrum strictly between 0 and c. No numerical
# eigenvalue computation is needed for either spectral enclosure.
J=R0.inv()*R1
E=sp.eye(4)[:,:2]
assert R0*J == J.T*R0
assert E.row_join(J*E).det() != 0
recovered=[]
for k in range(4):
    atom=sp.simplify(E.T*R0*(J**k)*E)
    assert atom==R[k]
    total=sp.simplify(atom+epsilon*nu[k]*I2)
    assert total==M[k]
    recovered.append([[str(x) for x in row] for row in total.tolist()])

# The exact spectral tail is nonzero arbitrarily close to 1 and has no atom
# there: norm(T_new)=1, ker(1-T_new)=0. Its continuous part has infinite rank,
# so deleting any finite-dimensional subspace leaves compression norm one.
# These analytic implications are proved in MATRIX_GAP_ENVELOPE.md.

# Later-time display from exact rational matrix powers and exact integration.
later=[]
for k in (4,20,100):
    old=M[0] if k==0 else V.T*(T**k)*V
    nuk=(1-c**(k+1))/((1-c)*(k+1))
    new=E.T*R0*(J**k)*E+epsilon*nuk*I2
    later.append({"time_over_tau":k,
                  "old_C11_decimal":str(sp.N(old[0,0],16)),
                  "new_C11_decimal":str(sp.N(new[0,0],16)),
                  "tail_C11_decimal":str(sp.N(epsilon*nuk,16))})

# Boundary-data exception: an exact zero variance forces a single atom.
# Finite data can then determine a gap. This is outside the strict-Hankel
# theorem, and confirms that the statement is not overgeneralized.
q=Q(3,4)
Hb=sp.Matrix([[1,q],[q,q*q]])
assert Hb.det()==0
assert (sp.Matrix([-q,1]).T*Hb*sp.Matrix([-q,1]))[0]==0

result={
    "status":"all exact matrix identities and positivity certificates passed",
    "scope":"spectral-semigroup inference; not Yang--Mills or a continuum field theory",
    "observable_count":2,
    "matched_times_over_tau":[0,1,2,3],
    "moments_noncommute":True,
    "base_transfer_eigenvalues":[str(x) for x in T.diagonal()],
    "base_joint_Krylov_determinant":str(K.det()),
    "generalized_characteristic_polynomial":str(char),
    "sharp_minimum_compatible_transfer_norm":"4/5",
    "compatible_gap_interval_times_tau":"[0, log(5/4)]",
    "base_positive_principal_minors":base_checks,
    "tail_interval":[str(c),"1"],
    "tail_mass_per_normalized_observable":str(epsilon),
    "tail_has_atom_at_1":False,
    "tail_scalar_moments":[str(x) for x in nu],
    "residual_positive_principal_minors":residual_checks,
    "residual_transfer_spectrum_certificate":"0 < J < 9/10 in the R0 inner product",
    "residual_joint_Krylov_determinant":str(E.row_join(J*E).det()),
    "matched_matrix_moments":recovered,
    "later_time_display":later,
    "boundary_exception_Hankel_determinant":"0",
    "analytic_steps_not_formally_checked":["matrix polynomial spectral realization", "density/joint cyclicity", "continuous tail support and compression norm", "full sharp-envelope theorem"],
}
(HERE/'matrix_gap_results.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps(result,indent=2))
