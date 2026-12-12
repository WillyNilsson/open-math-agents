"""Finite diagnostics only. Python 3 and NumPy. No continuum checker."""
from itertools import combinations
import numpy as np

def annihilate(x, i):
    y = np.zeros_like(x)
    for n in range(len(x)):
        if n & (1 << i):
            y[n ^ (1 << i)] = (-1)**((n % (1 << i)).bit_count()) * x[n]
    return y

def moments(x, modes, w):
    one = np.array([sum(c*annihilate(x,j) for j,c in enumerate(row)) for row in modes])
    gamma = one @ one.conj().T
    rho = gamma.diagonal().real
    pair = 0.
    for i,j in combinations(range(len(modes)),2):
        z = sum(c*annihilate(one[i],k) for k,c in enumerate(modes[j]))
        pair += w[i,j]*np.vdot(z,z).real
    return gamma, pair - rho @ w @ rho / 2

rng=np.random.default_rng(7050)
xgrid=np.arange(4)
dist=xgrid[:,None]-xgrid[None,:]
w=np.exp(-0.2*dist**2)
errors=[]
sign=[]
for trial in range(12):
    sources=[]
    for _ in range(2):
        x=np.zeros(16,complex)
        for i,j in combinations(range(4),2):
            x[2**i+2**j]=rng.normal()+1j*rng.normal()
        sources.append(x/np.linalg.norm(x))
    # Non-Slater pure states in distinct source copies, ordered by modes.
    x,y=sources
    t=rng.uniform(0,np.pi/2,4)
    h,k=np.diag(np.cos(t)),np.diag(np.sin(t))
    modes=np.column_stack([h,k])
    assert np.allclose(modes@modes.T,np.eye(4))
    a,ea=moments(x,h,w)
    b,eb=moments(y,k,w)
    c,ec=moments(np.kron(y,x),modes,w)
    cross=(w*a*b.T).sum().real
    errors.extend([np.abs(a+b-c).max(),abs(ea+eb-cross-ec)])
    sign.append(cross)
    # Test the diagonal subtraction in the weighted fluctuation formula.
    occ=np.array([[(n>>i)&1 for i in range(4)] for n in range(16)])
    prob=abs(x)**2
    cen=occ-prob@occ
    cov=(cen.T*prob)@cen
    g=h.diagonal()**2
    pred=((w*cov*np.outer(g,g)).sum()-np.dot(prob@occ,g*g))/2
    errors.append(abs(ea-pred))
assert max(errors)<1.e-12 and min(sign)>0
print('12 four-site two-copy tests, maximum absolute error %.3g'%max(errors))
print('Minimum subtracted exchange cross term %.8g'%min(sign))
print('Only finite Fock identities tested. The Fourier and limit proofs are analytic.')
