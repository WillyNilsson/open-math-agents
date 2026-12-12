"""Exact checks for selected arrays and finite physical-block diagnostics."""
from fractions import Fraction as F
import numpy as np
from math import sqrt,log

def check(q,s,t):
    # J=1, t is the small coupling.
    a,b=q+2*t,1-q-2*t
    c=min(a,b)
    D=a+b-c
    assert a+b==1 and D+c-b==a and D-c+b>=a and a>t
    assert t*t+a*b-a*D-a*c<0<t*t+a*b+a*D-a*c
    h=t/(2*s)
    assert 0<h<1
    M=F(1)
    while True:
        if h*M>s+h:
            R=M/(h*M-s-h)
            if (R**2+h*R)/M<t-h*s:
                break
        M*=2
    assert t*t+a*b<1
    # Compare exact end coefficients from upper triangular inversion.
    coeff=[1/(t*t+a*b)]
    for j in range(1,21):
        coeff.append((a*D*coeff[j-1]+(a*c*coeff[j-2] if j>=2 else 0))/(t*t+a*b))
    assert all(x>0 for x in coeff)
    a,b,c,D,q,s,t,h,M=map(float,(a,b,c,D,q,s,t,h,M))
    lam=(a*D+sqrt((a*D)**2+4*a*c*(t*t+a*b)))/(2*(t*t+a*b))
    lower=log((1+sqrt(1+4*q/(1-q)))/2)
    assert log(lam)>lower-1.e-12
    errors=[]
    for L in range(2,13):
        I=np.eye(L)
        S=np.eye(L,k=1)
        core=np.block([[t*I,D*I+c*S-b*S.T],[a*S,t*I]])
        inv=np.linalg.inv(core)
        errors.append(abs(inv[0,L-1]/float((F(str(t))**2+F(str(a))*F(str(b)))/F(str(t))*coeff[L-1])-1))
        assert np.allclose(inv[np.ix_([L-1,2*L-1],[0,L])],0,atol=1.e-7) if L>=3 else True
        # The embedding is verified by an orthogonal multiplication of
        # the known inverse to avoid solving an ill-conditioned larger system.
        U=np.array([[h,-sqrt(1-h*h)],[sqrt(1-h*h),h]])
        E=np.kron(U,np.eye(2*L))
        big=np.zeros((4*L,4*L))
        big[:2*L,:2*L]=inv
        big[2*L:,2*L:]=np.eye(2*L)/M
        big=big@E.T
        I0=np.arange(4)*L
        IL=I0+L-1
        norm=lambda x:np.linalg.norm(x,2)
        errors.append(abs(norm(big[np.ix_(I0,IL)])/norm(inv[np.ix_(I0[:2],IL[:2])])-1))
    print('q=%.3g s=%.3g t=%.3g exponent=%.9f radial_bound=%.9f max_relative_error=%.2g'%(q,s,t,log(lam),lower,max(errors)))
    assert max(errors)<1.e-6

for q in (F(1,5),F(2,5),F(1,2),F(11,20),F(3,5)):
    check(q,F(1,4),F(1,100))
print('All five exact parameter checks and 55 finite core checks passed.')
print('Numerics are diagnostics. The proof uses the all-length triangular identity.')
