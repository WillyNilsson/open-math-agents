"""Exact finite-field Lie rank checks for unit-strength qutrit models.
Complexification is represented by F, F^T and Z on each controlled pair;
the phase root solves z^2-z+1=0 modulo p. A full modular rank certifies
full complex rank for the corresponding integer/cyclotomic generators.
"""
from pathlib import Path
import json
from fractions import Fraction
import numpy as np
import scipy.sparse as sp
from explicit_qutrit import physical

p=1009
z=next(x for x in range(2,p) if (x*x-x+1)%p==0)

def lie_rank(L,paired):
    H,F,*_=physical(L,[1]*(L+1),1)
    dim=H.shape[0]; n=2*dim
    H=3*H.toarray()-np.eye(dim,dtype=np.int64)
    A=np.kron(np.eye(2,dtype=np.int64),H)%p
    phases=np.tile(np.repeat([1,z],dim//2),2)
    A1=(phases[:,None]*A*(np.array([pow(int(x),-1,p) for x in phases],dtype=np.int64)[None,:]))%p
    gens=[(A,A1) if paired else (A,)]
    I=np.eye(3**L,dtype=np.int64)
    for i in range(4):
        for j in range(4):
            if i==j:continue
            M=np.zeros((4,4),dtype=np.int64);M[i,j]=1
            E=np.kron(M,I)
            gens.append((E,E) if paired else (E,))
    for i in range(3):
        M=np.zeros((4,4),dtype=np.int64);M[i,i]=1;M[3,3]=-1
        E=np.kron(M,I)%p
        gens.append((E,E) if paired else (E,))
    num=2 if paired else 1
    target=num*(n*n-1);width=num*n*n
    rows=np.zeros((target,width),dtype=np.int64);pivs=[];rank=0
    def insert(ms):
        nonlocal rank
        v=np.concatenate([m.ravel() for m in ms])%p
        for j,k in enumerate(pivs):
            if v[k]:v=(v-v[k]*rows[j])%p
        nz=np.flatnonzero(v)
        if not len(nz):return
        k=int(nz[0]);v=v*pow(int(v[k]),-1,p)%p
        rows[rank]=v;pivs.append(k);rank+=1
    for G in gens:insert(G)
    sparse_gens=[tuple(sp.csr_matrix(g) for g in G) for G in gens]
    pos=0
    while pos<rank and rank<target:
        X=tuple(rows[pos,i*n*n:(i+1)*n*n].reshape(n,n) for i in range(num));pos+=1
        for G in sparse_gens:
            Y=tuple((a@b-(a.T@b.T).T)%p for a,b in zip(G,X))
            insert(Y)
            if rank==target:break
    assert rank==target,(L,paired,rank,target)
    return {'L':L,'with_ancilla_dimension':n,'paired':paired,'modulus':p,'phase_root':z,'rank':rank,'target':target}

if __name__=='__main__':
    rows=[lie_rank(1,False),lie_rank(1,True),lie_rank(2,False)]
    cubic=[]
    for L in range(1,8):
        H,*_=physical(L,[1]*(L+1),1);d=H.shape[0]
        C=3*H-sp.eye(d,dtype='int64',format='csr');tr=sum(int(v) for v in (C@C@C).diagonal());value=Fraction(tr,27*d)
        assert value==(Fraction(13,54) if L==1 else Fraction(8,27))
        cubic.append({'L':L,'normalized_centered_cubic_trace':str(value)})
    report={'rank_checks':rows,'exact_cubic_trace_checks':cubic,'scope':'Exact modular rank and rational cubic traces; all-size control proof is analytic.'}
    Path('evidence').mkdir(exist_ok=True);Path('evidence/control-rank.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
