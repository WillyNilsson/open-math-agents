"""Independent numerical audit, using direct Fourier kernels, not earlier quadrature scripts.
All tests are floating-point diagnostics, not formal proofs. Units hbar=k_B=1.
"""
import numpy as np
from itertools import combinations
from scipy.linalg import eigh
from scipy.special import logsumexp
from scipy.integrate import quad
from math import pi
rng=np.random.default_rng(308421)
P=np.array([[[1,0],[0,1]],[[0,1],[1,0]],[[0,-1j],[1j,0]],[[1,0],[0,-1]]],complex)
checks={}; err={}; minima={'covariance_offdiag':0.}; worst={}
def test(name,x,y,atol=2e-9):
    z=float(np.max(np.abs(np.asarray(x)-np.asarray(y))))
    checks[name]=checks.get(name,0)+1; err[name]=max(err.get(name,0.),z)
    assert z<=atol,(name,z,x,y)
def le(name,x,y,atol=2e-9):
    z=float(np.max(np.asarray(x)-np.asarray(y))); checks[name]=checks.get(name,0)+1; err[name]=max(err.get(name,0.),z)
    assert z<=atol,(name,z,x,y)
def embed(n, ops):
    out=np.ones((1,1),complex)
    for i in range(n): out=np.kron(out,ops.get(i,P[0]))
    return out

def random_H(n,k):
    h=np.zeros((2**n,2**n),complex)
    for ell in range(1,k+1):
      for supp in combinations(range(n),ell):
        for _ in range(3):
          h+=rng.normal(scale=.5)*embed(n,{i:P[rng.integers(1,4)] for i in supp})
    return h

def random_probe(n,i):
    w=rng.normal(size=3); w/=np.linalg.norm(w)
    return embed(n,{i:np.einsum('i,ijk->jk',w,P[1:])})

def comm(A,B):return A@B-B@A

def sech(z):
    x=np.abs(z);e=np.exp(-x);return 2*e/(1+e*e)

def kernels(E,a,b,beta):
    """Use D_ab=sum_l coeff_l exp(i freq_l t), not F strip formula.
    For singular weight subtract constant term; since probes commute at zero,
    sum_l coeff_l=0. Imaginary part integrates to zero by symmetry.
    Integral_R sech(Lambda*t) exp(i*w*t) = pi/Lambda sech(beta*w/4).
    Integral_R cosh/sinh^2 *(cos(w*t)-1) = -pi*w/Lambda^2 tanh(beta*w/4).
    """
    dim=len(E);p=np.exp(-beta*E-logsumexp(-beta*E)); lam=2*pi/beta
    m=0.; sing_scaled=0.; check0=0.
    for r in range(dim):
      for s in range(dim):
        coeff=np.r_[a[r,:]*b[:,s],-b[r,:]*a[:,s]]
        freq=np.r_[E[r]-E,E-E[s]]
        check0=max(check0,abs(coeff.sum()))
        delta=freq[:,None]-freq[None,:]
        mat=np.real(coeff[:,None]*coeff.conj()[None,:]); w=np.sqrt(p[r]*p[s])
        m+=w*np.sum(mat*sech(beta*delta/4))*(pi/lam)
        sing_scaled-=.5*w*np.sum(mat*delta*np.tanh(beta*delta/4))
    return m,sing_scaled,check0

for n in [2,3,4]:
  for k in range(1,min(n,3)+1):
    for trial in range(3):
      H=random_H(n,k); E,V=eigh(H); probes=[random_probe(n,i) for i in range(n)]; a=[V.conj().T@x@V for x in probes]; h=np.diag(E); J=np.array([np.linalg.norm(comm(H,x),2) for x in probes]); width=(E[-1]-E[0])/2
      for beta in [.15,.8,2.4]:
        p=np.exp(-beta*E-logsumexp(-beta*E));R=np.diag(np.sqrt(p)); r=[x@R@x for x in a]; omega=E[:,None]-E[None,:]; f=omega*np.tanh(beta*omega/4)
        S=np.zeros((n,n)); K=np.zeros((n,n)); M=np.zeros((n,n)); W=np.zeros((n,n))
        for i in range(n):
          for j in range(n):
            S[i,j]=np.trace(R@comm(a[j],comm(h,a[i]))@R@a[i]@a[j]).real
            K[i,j]=np.vdot(r[i],f*r[j]).real
            M[i,j],W[i,j],z=kernels(E,a[i],a[j],beta)
            test('zero_at_t0',z,0)
        test('Fourier_boundary_sum_rule',W,S-K)
        test('M_symmetry',M,M.T)
        le('covariance_PSD',0,np.linalg.eigvalsh(K).min())
        le('entry_nonnegative',0,M.min())
        le('singular_kernel_dominance',M,(beta**2/(2*pi))*W)
        le('uniform_average_budget',M.mean(),beta**2/(2*pi)*min(4*k*k*width/n**2,2*k*J.mean()/n))
        le('matrix_norm',np.linalg.norm(M,2),k*beta**2*max(J)/pi)
        good=J>1e-10
        if np.any(good):
          Q=M[np.ix_(good,good)]/np.sqrt(J[good,None]*J[None,good]);le('weighted_matrix_norm',np.linalg.norm(Q,2),k*beta**2/pi)
        for _ in range(4):
          x=rng.normal(size=n);z=rng.normal(size=n)
          le('weighted_bilinear',abs(x@M@z),k*beta**2/pi*np.sqrt((J*x*x).sum()*(J*z*z).sum()))
        neg=np.min(K-np.diag(np.diag(K)))
        if neg<minima['covariance_offdiag']:
            minima['covariance_offdiag']=float(neg);worst={'n':n,'k':k,'beta':beta,'K':K.tolist()}

# Verify exact transfer-chain identity independently in full spin matrices; use J>0 and actual Gibbs.
for n in [1,3,5,7]:
    N=n+1
    H0=np.zeros((2**N,2**N),complex)
    g=1.2;J=.7
    for l in range(1,N):
        w=g*np.sqrt(l*(N-l))/n
        H0-=.5*w*(embed(N,{l-1:P[1],l:P[1]})+embed(N,{l-1:P[2],l:P[2]}))
    Q=sum((embed(N,{i:P[3]}) for i in range(N)))/2
    A=embed(N,{0:P[1]});B=embed(N,{N-1:P[1]})
    for jval in [0.,J]:
        H=H0+(jval/N)*(Q@Q);E,V=eigh(H);a=V.conj().T@A@V;b=V.conj().T@B@V
        for beta in [.3,2.]:
          p=np.exp(-beta*E-logsumexp(-beta*E));weight=np.sqrt(p[:,None]*p[None,:]);q=(V.conj().T@Q@V);q2=np.trace(np.diag(p)@q@q).real
          le('charge_variance',q2,N*N/4)
          for t in [.37,n*pi/(4*g),n*pi/(2*g)]:
            D=comm(np.exp(1j*t*(E[:,None]-E[None,:]))*a,b);C=np.sum(weight*np.abs(D)**2).real
            u=abs(np.sin(g*t/n))**n
            if jval==0: test('exact_transfer',C,4*u*u)
            else:
              # leading term norm and remainder from exact charge shift; independent diagonal Q expectation
              qvals,qvec=eigh(Q);cos= (qvec*np.cos(2*jval*t*qvals/N))@qvec.conj().T; cs=V.conj().T@cos@cos@V
              target=2*u*np.sqrt(np.trace(np.diag(p)@cs).real)
              le('full_Gibbs_transfer_remainder',abs(np.sqrt(C)-target),8*jval*abs(t)/N)

# Check exact integral formula underlying finite-window saturation bound.
for beta in [.2,1.,3.]:
    lam=2*pi/beta
    for w in [.01,.5,2.,5.]:
      a=quad(lambda t:2*sech(lam*t)*np.cos(w*t),0,np.inf,epsabs=1e-10)[0]
      test('sech_transform',a,pi/lam*sech(beta*w/4))
      # stable cos-1, and cutoff well into exponential tail
      a=quad(lambda t:-4*np.sin(w*t/2)**2*np.cosh(lam*t)/np.sinh(lam*t)**2,0,40/lam,epsabs=1e-10)[0]
      test('singular_transform',a,-pi*w/lam**2*np.tanh(beta*w/4))

print('Independent direct-Fourier and physical-matrix audit')
for name,count in checks.items():print(f'{name:34s} {count:5d} max error or positive excess: {err[name]:.6g}')
print('TOTAL:',sum(checks.values()))
print('Most negative off-diagonal covariance:',minima['covariance_offdiag'])
print('Example:',worst)
print('PASS; floating-point diagnostics, not interval certificates or official checker.')
