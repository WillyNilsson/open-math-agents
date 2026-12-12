"""Run with python3 -I verify.py. Uses Python 3 and NumPy."""
from collections import defaultdict
from fractions import Fraction as Q
from itertools import combinations, product
from math import pi, prod
import numpy as np


def exact_constants():
    # Intersection of two radius R balls distance d apart, divided by pi.
    # (4*R+d)*(2*R-d)^2 / 12
    poly = defaultdict(int)
    for (a,b),c in { (1,0):4, (0,1):1 }.items():
        for (u,v),w in { (2,0):4, (1,1):-4, (0,2):1 }.items():
            poly[a+u,b+v] += Q(c*w,12)
    # Integrate in R from d/2 to infinity with weight R^-5.
    coulomb = sum(c*Q(2**(4-a),4-a) for (a,b),c in poly.items())
    # Integrate in d from 0 to 2R with weight 1.
    radial = sum(c*Q(2**(b+1),b+1) for (a,b),c in poly.items())
    assert all(a+b==3 and a<4 for a,b in poly)
    assert coulomb == radial == 1
    assert Q(4*4,2*2**6)*radial == Q(1,8)
    for q,rho in product([1,2,3,7],[Q(1,100),1,4,50]):
        k = (6*pi**2*rho/q)**(1/3)
        c = 0.75*(6/(pi*q))**(1/3)
        assert abs((q*k**4/(8*pi**3))/(c*rho**(4/3))-1)<3e-15
    # r=hX, mass scales h^-3, density h^-6. Kinetic and external
    # integrals are at h^-7, Dirac at h^-5. Micro-ball radius in r is h^2.
    assert -6*Q(5,3)+3 == -7 == -6-4+3 == -6*2+2*3-1
    assert -6*Q(4,3)+3 == -5 == 3+2*(1-5)
    print("Coulomb ball integral, radial overlap and h powers: exact")
    print("Dirac prefactor: verified at 16 spin-density pairs")


def round_law(occupations):
    states = {tuple(occupations): Q(1)}
    for _ in range(len(occupations)):
        nxt = defaultdict(Q)
        for state,weight in states.items():
            free = [j for j,t in enumerate(state) if 0<t<1]
            if not free:
                nxt[state] += weight
                continue
            i,j = free[:2]
            s = state[i]+state[j]
            a,b = max(Q(0),s-1), min(Q(1),s)
            for x,p in [(a,(b-state[i])/(b-a)),(b,(state[i]-a)/(b-a))]:
                out = list(state)
                out[i],out[j] = x,s-x
                nxt[tuple(out)] += weight*p
        states=nxt
    return states


def rounding():
    nvalid = 0
    for v in product(range(5),repeat=6):
        if sum(v)%4: continue
        occ = [Q(t,4) for t in v]
        law = round_law(occ)
        assert all(set(u)<={0,1} and sum(u)==sum(occ) for u in law)
        assert sum(law.values())==1 and min(law.values())>=0
        for i in range(6):
            assert sum(p*u[i] for u,p in law.items())==occ[i]
        for i,j in combinations(range(6),2):
            assert sum(p*u[i]*u[j] for u,p in law.items())<=occ[i]*occ[j]
        nvalid+=1
    print(f"Rounding: all {nvalid} integral-mass occupation vectors on the 6-mode quarter grid passed")


def finite_system():
    # Evaluate an interacting canonical ground state directly on a finite grid.
    # Use its own one-body matrix for the upper trial, not an optimal KS search.
    rng=np.random.default_rng(7044)
    d,n=8,4
    states=list(combinations(range(d),n))
    lower=list(combinations(range(d),n-1))
    annih=np.zeros((d,len(lower),len(states)))
    for k,s in enumerate(states):
        for j,i in enumerate(s):
            annih[i,lower.index(s[:j]+s[j+1:]),k]=(-1)**j
    t=rng.normal(size=(d,d))+1j*rng.normal(size=(d,d))
    t=t.conj().T@t/d
    x=rng.normal(size=(d,3))
    r=np.linalg.norm(x[:,None]-x[None,:],axis=2)
    w=1/np.sqrt(0.25+r*r)
    rep=np.array([sum(w[i,j] for i,j in combinations(s,2)) for s in states])
    h=np.einsum("ij,iak,jal->kl",t,annih,annih)+np.diag(rep)
    energies,vecs=np.linalg.eigh(h)
    psi=vecs[:,0]
    prob=abs(psi)**2
    y=annih@psi
    g=y@y.conj().T
    rho=np.diag(g).real
    assert abs(np.trace(g)-n)<1e-12
    lam,orb=np.linalg.eigh(g)
    assert lam.min()>-1e-12 and lam.max()<1+1e-12
    kin=np.trace(t@g).real
    direct=0.5*rho@w@rho
    exc=0.5*np.sum(w*abs(g)**2)
    assert abs(kin+prob@rep-energies[0])<1e-12
    assert energies[0] <= kin+direct-exc+1e-12
    # Test the finite-mode identity using explicit complex determinants.
    choices=list(combinations(range(d),n))
    maxerr=0.
    for s in choices:
        u=orb[:,s]
        probs=np.array([abs(np.linalg.det(u[list(rows),:]))**2 for rows in states])
        assert abs(probs.sum()-1)<2e-12
        P=u@u.conj().T
        for k in range(1,d+1):
            tcount=np.array([sum(i<k for i in rows) for rows in states])
            block=P[:k,:k]
            check=probs@(tcount*(tcount-1))-np.trace(block).real**2
            maxerr=max(maxerr,abs(check+np.sum(abs(block)**2)))
    assert maxerr<1e-11
    print(f"Finite interacting model: ground energy {energies[0]:.10f}, direct-minus-exchange upper bound {kin+direct-exc:.10f}")
    print(f"Explicit determinant factorial moments: {len(choices)*d} tests, max error {maxerr:.3g}")


if __name__=="__main__":
    if not __debug__: raise RuntimeError("Enable assertions")
    exact_constants()
    rounding()
    finite_system()
    print("Checks passed. Finite tests cannot establish the continuum limits.")
