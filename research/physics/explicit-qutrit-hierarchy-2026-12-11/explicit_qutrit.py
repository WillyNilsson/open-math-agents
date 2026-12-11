"""Independent exact modular and integer diagnostics for the explicit qutrit theorem."""
from itertools import product
from pathlib import Path
import json, random
import numpy as np
import scipy.sparse as sp
from scipy.linalg import expm, eigvalsh


def physical(L, a, d, dtype=np.int64):
    configs = list(product(range(2), *[range(3)] * L))
    dim = len(configs)
    ind = {x:i for i,x in enumerate(configs)}
    rr, cc, vv, fr, fc = [], [], [], [], []
    M = 2**L
    charge = []
    potential = []
    for i, x in enumerate(configs):
        Q = x[0] + sum(2**j*v for j,v in enumerate(x[1:]))
        charge.append(Q % M)
        potential.append(M*(2*x[0] + sum(x[1:]))-Q)
        if x[0] == 0:
            y = (1,) + x[1:]
            fr.append(ind[y]); fc.append(i)
        moves = []
        if x[0] == 1 and x[1] < 2:
            moves.append(((0,x[1]+1)+x[2:],0))
        for j in range(1,L):
            if x[j] == 2 and x[j+1] < 2:
                y=list(x);y[j]=0;y[j+1]+=1
                moves.append((tuple(y),j))
        if x[L] == 2:
            moves.append((x[:-1]+(0,),L))
        for y,j in moves:
            rr.append(ind[y]);cc.append(i);vv.append(a[j])
    B = sp.csr_matrix((np.array(vv,dtype=dtype),(rr,cc)),shape=(dim,dim))
    F = sp.csr_matrix((np.ones(len(fr),dtype=dtype),(fr,fc)),shape=(dim,dim))
    D = sp.diags(np.array([d*(x[-1]==2) for x in configs],dtype=dtype),format='csr',dtype=dtype)
    pot=np.array(potential);ch=np.array(charge)
    assert np.all(pot[np.array(cc)]-pot[np.array(rr)]==M)
    assert np.all(pot[np.array(fr)]-pot[np.array(fc)]==2*M-1)
    assert np.all(ch[np.array(cc)]==ch[np.array(rr)])
    assert np.all((ch[np.array(fr)]-ch[np.array(fc)])%M==1)
    return D-B-B.T, F, B, D, configs, ch, pot


def witness(H,F,L,mod=None):
    def clean(X):
        if mod is not None:
            X.data%=mod
        X.eliminate_zeros()
        return X
    def comm(A,X): return clean((A@X-X@A).tocsr())
    P=F.copy()
    for _ in range(L-1):
        C=comm(H,P);P=clean((C@C).tocsr())
    C=comm(H,comm(H,P)); W=clean((C@C).tocsr())
    value=sum(int(v) for v in W.diagonal())
    return value if mod is None else value%mod


def exact_dense(L,a,d):
    H,F,*_=physical(L,a,d)
    H=H.toarray().astype(object);P=F.toarray().astype(object)
    for _ in range(L-1):
        C=H@P-P@H;P=C@C
    C=H@P-P@H;C=H@C-C@H
    return int(np.trace(C@C))


def expected(L,a,d):
    value=2**(L+1)*d
    for i,v in enumerate(a):value*=v**(2**(L-i))
    return value


def finite_temperature(L):
    H,F,B,D,configs,ch,pot=physical(L,[1]*(L+1),1)
    h=H.toarray().astype(float);f=F.toarray().astype(float);M=2**L
    J=np.where((pot//M)%2==0,1.,-1.)
    assert np.array_equal(J[:,None]*h*J[None,:],(D+B+B.T).toarray())
    assert np.array_equal(J[:,None]*f*J[None,:],f*np.where(ch==0,-1.,1.)[None,:])
    phase=np.exp(1j*np.pi/3*np.array([x[0] for x in configs]))
    shifted=phase[:,None]*h*phase.conj()[None,:]
    assert max(abs(eigvalsh(shifted)-eigvalsh(h)))<1e-10
    assert abs(np.linalg.norm(shifted-h,2)-1)<1e-10
    vals=[]
    for beta in (-1.5,-.4,.4,1.5):
        hg=h if beta>0 else J[:,None]*h*J[None,:]
        e=expm(-beta*hg/M)
        for c in range(M):
            ids=np.flatnonzero(ch==c)
            assert np.min(e[np.ix_(ids,ids)])>0
        R=np.linalg.matrix_power(e@f,M)
        mag=float(np.trace(R))
        assert mag>0
        E=e if beta>0 else J[:,None]*e*J[None,:]
        raw=float(np.trace(np.linalg.matrix_power(E@f,M)))
        assert abs(raw-(mag if beta>0 else -mag))<=max(1e-12*mag,1e-300)
        assert abs(np.trace(np.linalg.matrix_power(E@f.T,M))-raw)<=max(1e-12*mag,1e-300)
        vals.append({'beta':beta,'log_abs_raising_trace':float(np.log(mag)),'sign':int(np.sign(raw))})
    return {'L':L,'dimension':len(configs),'thermal_checks':vals}


def main():
    rng=random.Random(20261211)
    records=[];exact=[];thermal=[]
    for L in range(1,8):
        cases=[([1]*(L+1),1),([2]*(L+1),3)]
        cases += [([rng.randint(1,4) for _ in range(L+1)],rng.choice([-3,-1,1,2])) for _ in range(3)]
        for a,d in cases:
            H,F,*_=physical(L,a,d)
            target=expected(L,a,d)
            for p in (1009,10007,65521):
                observed=witness(H,F,L,p)
                assert observed==target%p,(L,a,d,p,observed,target%p)
                records.append({'L':L,'a':a,'d':d,'prime':p,'observed':observed,'expected':target%p})
            if L<=3:
                val=exact_dense(L,a,d)
                assert val==target
                exact.append({'L':L,'a':a,'d':d,'observed':str(val),'expected':str(target)})
        if L<=5:thermal.append(finite_temperature(L))
        print('completed L',L,flush=True)
    report={'modular_checks':len(records),'integer_checks':len(exact),'thermal_sign_checks':sum(len(x['thermal_checks']) for x in thermal),'max_L_modular':7,'modular_records':records,'exact_integer_records':exact,'thermal_records':thermal,'scope':'Exact modular and integer full-matrix witnesses; finite thermal matrix checks are numerical. Not the all-size proof.'}
    out=Path('evidence');out.mkdir(exist_ok=True)
    (out/'explicit-qutrit.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps({k:v for k,v in report.items() if not k.endswith('records')},indent=2))
if __name__=='__main__':main()
