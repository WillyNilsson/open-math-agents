"""Independent thermal comparison checks on random local spin models.
No reliance on previous research test scripts. Floating point only.
"""
import numpy as np
from scipy.linalg import eigh
from scipy.special import logsumexp
from itertools import combinations
rng=np.random.default_rng(180019)
I=np.eye(2);X=np.array([[0,1],[1,0]]);Y=np.array([[0,-1j],[1j,0]]);Z=np.diag([1.,-1.]);P=[X,Y,Z]
def emb(n,ops):
    out=np.ones((1,1),complex)
    for i in range(n):out=np.kron(out,ops.get(i,I))
    return out

def gibbs(H,beta):
    e,v=eigh(H);p=np.exp(-beta*e-logsumexp(-beta*e));return e,v,p

def tr(r,M):return np.trace(r@M).real
cnt={};maxex={}
def le(name,a,b,tol=2e-9):
    delta=float(np.max(np.asarray(a)-np.asarray(b)));cnt[name]=cnt.get(name,0)+1;maxex[name]=max(maxex.get(name,0),delta);assert delta<=tol,(name,a,b)
for n in [2,3,4]:
  for trial in range(8):
    H=np.zeros((2**n,2**n),complex); G=np.zeros(n); terms=[]; k=min(3,n)
    for ell in range(1,k+1):
      for supp in combinations(range(n),ell):
        c=rng.normal(scale=.25);T=c*emb(n,{i:P[rng.integers(3)] for i in supp});H+=T;G[list(supp)]+=abs(c);terms.append(T)
    B=emb(n,{0:P[rng.integers(3)]});A=emb(n,{n-1:P[rng.integers(3)]});K=2*k*max(G)
    for beta in [.1,1.,4.]:
      en,V,p=gibbs(H,beta);r=(V*p)@V.conj().T
      s=min(beta/2,1/(2*K));theta=2*s/beta
      bb=V.conj().T@B@V;w=en[:,None]-en[None,:]
      mod=np.exp(s*w)*bb;le('short_modular_norm',np.linalg.norm(mod,2),2)
      for t in [.3,1.2,3.5]:
        av=V.conj().T@A@V;at=np.exp(1j*t*w)*av;D=at@bb-bb@at
        W=(p[:,None]+p[None,:])/2*abs(D)**2;u=W.sum();C=(np.sqrt(p[:,None]*p[None,:])*abs(D)**2).sum()
        le('ordinary_vs_regularized',C,u);s0=1/(2*K);L=8/(1-K*s0)**4
        le('energy_moment',np.sum(W*np.exp(2*s0*abs(w))),L)
        le('power_comparison',u*(u/128)**(beta*K/2),C)
        for cutoff in [.1,1.,3.]:le('energy_tail',W[abs(w)>cutoff].sum(),128*np.exp(-cutoff/K))
      # Generic effects deliberately chosen in a non-energy eigenbasis.
      for rank in [1,2,min(5,2**n)]:
        q,_=np.linalg.qr(rng.normal(size=(2**n,rank))+1j*rng.normal(size=(2**n,rank))); E=(q*rng.random(rank))@q.conj().T
        expectation=tr(r,E);lhs=tr(r,B.conj().T@E@B);le('fractional_Gibbs_comparison',lhs,4*expectation**theta)
        # also evaluate exact, smaller operator-dependent constant in abstract inequality
        M=np.linalg.norm(mod,2);le('abstract_interpolation',lhs,M*M*expectation**theta)
        # perturb by one local term (norm known)
        Delta=terms[0];ep,Vp,pp=gibbs(H+Delta,beta);rp=(Vp*pp)@Vp.conj().T
        le('Gibbs_perturbation',tr(rp,E),np.exp(6*s*np.linalg.norm(Delta,2))*expectation**theta)
print('Independent thermal comparison audit')
for name,count in cnt.items():print(f'{name:34s} {count:5d} max positive excess: {maxex[name]:.6g}')
print('TOTAL:',sum(cnt.values()));print('PASS; floating-point diagnostics only.')
