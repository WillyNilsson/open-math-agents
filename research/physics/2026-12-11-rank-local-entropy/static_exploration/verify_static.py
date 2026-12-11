#!/usr/bin/env python3
"""Finite diagnostics for the written static alternating-Pauli transfer theorem.
Exact Pauli commutators are checked with integer phases. Matrix exponentials,
Gibbs states, and thermal inequalities are independent floating-point diagnostics.
"""
from __future__ import annotations
import itertools,json,math,os
from pathlib import Path
os.environ.setdefault('OPENBLAS_NUM_THREADS','1')
import numpy as np
from scipy.linalg import eigh,expm

# Product table is exact. Each result is i**phase times a Pauli string.
P={'I':np.eye(2,dtype=complex),'X':np.array([[0,1],[1,0]],complex),
   'Y':np.array([[0,-1j],[1j,0]],complex),'Z':np.diag([1,-1]).astype(complex)}
T={('X','Y'):(1,'Z'),('Y','Z'):(1,'X'),('Z','X'):(1,'Y'),
   ('Y','X'):(3,'Z'),('Z','Y'):(3,'X'),('X','Z'):(3,'Y')}
def product(a,b):
 phase=(a[0]+b[0])%4;s=[]
 for x,y in zip(a[1],b[1]):
  if x=='I':s.append(y)
  elif y=='I':s.append(x)
  elif x==y:s.append('I')
  else:
   q,z=T[x,y];phase=(phase+q)%4;s.append(z)
 return phase,''.join(s)
def matrix(a):
 out=np.array([[1]],complex)
 for x in a[1]:out=np.kron(out,P[x])
 return 1j**a[0]*out

def diagnostic(n):
 edges=[]
 for j in range(n-1):
  s=['I']*n;s[j]=s[j+1]='X' if j%2==0 else 'Z';edges.append((0,''.join(s)))
 basis=[(0,'I'*(n-1)+'Z')]
 for r in range(n-1):
  p=product(edges[n-2-r],basis[-1]);basis.append(((p[0]+1)%4,p[1]))
 expected=(2*((n//2-1)%2),'X'+'Y'*(n-1))
 assert basis[-1]==expected
 exact_checks=0
 for r,p in enumerate(basis):
  for ell,g in enumerate(edges):
   left,right=product(g,p),product(p,g)
   active=ell in [n-2-r,n-1-r]
   assert left[1]==right[1]
   assert ((left[0]-right[0])%4==2)==active
   if ell==n-2-r:
    assert ((left[0]+1)%4,left[1])==basis[r+1]
   if ell==n-1-r:
    assert ((left[0]+1)%4,left[1])==((basis[r-1][0]+2)%4,basis[r-1][1])
   exact_checks+=1
 dim=2**n
 weights=np.array([2/n*math.sqrt((j+1)*(n-1-j)) for j in range(n-1)])
 assert max(weights)<=1+1e-14
 H=sum(w*matrix(g) for w,g in zip(weights,edges))
 z=matrix(basis[0]);target=matrix(basis[-1]);t=math.pi*n/8
 eigenvalues,W=eigh(H)
 def evolve(time):
  e=(W*np.exp(1j*time*eigenvalues))@W.conj().T
  return e@z@e.conj().T
 A=evolve(t)
 transfer_error=float(np.linalg.norm(A-target,ord='fro'))
 assert transfer_error<1e-9
 closure_errors=[]
 for time in [0.13,t*0.37,t*0.81,t]:
  theta=4*time/n
  coefficients=[math.sqrt(math.comb(n-1,r))*math.sin(theta)**r*math.cos(theta)**(n-1-r) for r in range(n)]
  formula=sum(c*matrix(p) for c,p in zip(coefficients,basis))
  error=float(np.linalg.norm(evolve(time)-formula,ord='fro'))
  closure_errors.append(error);assert error<2e-9
 qnorm=[];energy_channels=[]
 for j in range(n):
  sj=['I']*n;sj[j]='Z';B=matrix((0,''.join(sj)))
  D=(A@B-B@A)/2
  # D is anti-Hermitian unitary: phase does not change affinity.
  assert np.linalg.norm(D.conj().T@D-np.eye(dim),ord='fro')<2e-9
  kappa=float(np.linalg.norm(H@D-D@H,ord=2))
  expected_norm=0 if j<2 else 2*(weights[0]+weights[2*(j//2)])
  assert abs(kappa-expected_norm)<1e-9
  qnorm.append(kappa);energy_channels.append(np.abs(W.conj().T@D@W)**2)
 thermal=[]
 for beta in [0,0.1,0.5,1,2,4]:
  w=np.exp(-beta*(eigenvalues-eigenvalues.min()));w/=sum(w)
  roots=np.sqrt(w);s=4*sum(float(roots@channel@roots) for channel in energy_channels)
  lower=8+4*(n-2)/math.cosh(2*beta)
  refined=8+8*sum(1/math.cosh(beta*(weights[0]+weights[2*j])) for j in range(1,n//2))
  assert s+1e-8>=refined>=lower-1e-12
  if beta==0:assert abs(s-4*n)<1e-8
  budget=16*(1-1/n)
  thermal.append({'beta':beta,'response':s,'uniform_lower_bound':lower,
      'pair_resolved_lower_bound':refined,'quadratic_budget':budget,
      'certified_by_written_bound_to_exceed_budget':lower>budget})
 return {'n':n,'dimension':dim,'exact_pauli_closure_checks':exact_checks,
     'target':{'phase_i_power':basis[-1][0],'pauli_string':basis[-1][1]},
     'maximum_bond_norm':float(max(weights)),'transfer_time':t,
     'transfer_frobenius_error':transfer_error,'evolution_formula_errors':closure_errors,
     'normalized_commutator_energy_norms':qnorm,'thermal_diagnostics':thermal}

if __name__=='__main__':
 out={'scope':'Finite diagnostics, not a proof of the universally quantified theorem',
      'instances':[diagnostic(n) for n in [2,4,6,8]],'passed':True}
 Path(__file__).with_name('static_diagnostics.json').write_text(json.dumps(out,indent=2)+'\n')
 print(json.dumps(out,indent=2))
