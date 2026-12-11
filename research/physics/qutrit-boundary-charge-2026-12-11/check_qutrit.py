"""Independent exact combinatorial and finite physical qutrit-chain tests."""
from itertools import product
import json
from pathlib import Path
import numpy as np
from scipy.linalg import eigh

def states(L):
    return list(product(range(2), *[range(3)]*L))
def charge(x):
    return (x[0]+sum(2**i*v for i,v in enumerate(x[1:]))) % (2**(len(x)-1))
def directed(x):
    L=len(x)-1
    if x[0]==1 and x[1]<2:
        y=list(x);y[0]=0;y[1]+=1;yield tuple(y),0
    for i in range(1,L):
        if x[i]==2 and x[i+1]<2:
            y=list(x);y[i]=0;y[i+1]+=1;yield tuple(y),i
    if x[L]==2:
        y=list(x);y[L]=0;yield tuple(y),L
def potential(x):
    M=2**(len(x)-1)
    return (2*M-1)*x[0]+sum((M-2**i)*v for i,v in enumerate(x[1:]))
def normalize(x):
    n=0
    while True:
        mv=next(directed(x),None)
        if mv is None:break
        y,_=mv
        assert charge(y)==charge(x)
        assert potential(x)-potential(y)==2**(len(x)-1)
        x=y;n+=1
    assert x[0]==0 and max(x[1:])<=1
    return x,n
def d0(x):
    return 10*sum(v==2 for v in x[1:])+10*(x[0]==1 and x[1]==1)+x[0]+2*(x[1]==1 and x[2]!=1)
def exact_diag_certificate(L):
    configs=states(L);M=2**L
    weights=[[5**a for a in range(2)]]+[[5**(2+3*i+a) for a in range(3)] for i in range(L)]
    scale=10*5**(2+3*L)
    es=[scale*d0(x)+sum(w[v] for w,v in zip(weights,x)) for x in configs]
    assert len(set(es))==len(es)
    target=[min((e,x) for e,x in zip(es,configs) if charge(x)==c) for c in range(M)]
    assert all(len(set(x[i] for e,x in target))>=2 for i in range(L+1))
    vals=set(es)
    offsets=[a-target[0][0] for a in es if all(e+a-target[0][0] in vals for e,x in target)]
    assert offsets==[0]
    return {'L':L,'basis_states':len(configs),'target_tuple_length':M,'exact_shift_aliases':len(offsets)}
def physical(L):
    configs=states(L);D=len(configs);M=2**L
    ix={x:i for i,x in enumerate(configs)}
    rng=np.random.default_rng(20261211+L)
    bs=rng.uniform(1,2,L+1)
    energies=[rng.uniform(-1,1,d) for d in [2]+[3]*L]
    H=np.diag([sum(w[v] for w,v in zip(energies,x)) for x in configs])
    F=np.zeros((D,D))
    chargevec=np.array([charge(x) for x in configs])
    for i,x in enumerate(configs):
        if x[0]==0:F[ix[(1,)+x[1:]],i]=1
        for y,j in directed(x):
            assert charge(x)==charge(y)
            k=ix[y];H[k,i]-=bs[j];H[i,k]-=bs[j]
    spec=[];ground=[];basis=[]
    for c in range(M):
        ind=np.flatnonzero(chargevec==c)
        e,V=eigh(H[np.ix_(ind,ind)]);v=V[:,0];v*=np.sign(v.sum())
        assert min(v)>0
        z=np.zeros(D);z[ind]=v;ground.append(z);spec.append(e)
        B=np.zeros((D,len(ind)));B[ind,:]=V;basis.append(B)
    target=np.array([e[0] for e in spec]);allE=np.concatenate(spec)
    overlaps=np.array([ground[(c+1)%M]@F@ground[c] for c in range(M)])
    assert min(overlaps)>0
    min_gap=np.inf
    for e in allE:
        shift=e-target[0]
        if abs(shift)<1e-11:continue
        residual=max(min(abs(allE-(t+shift))) for t in target)
        min_gap=min(min_gap,residual)
    assert min_gap>1e-10
    phase=np.exp(1j*np.pi/3*np.array([x[0] for x in configs]))
    H1=phase[:,None]*H*phase.conj()[None,:]
    gap=np.linalg.norm(H1-H,2)
    assert abs(gap-bs[0])<1e-10
    lowerr=0.;comparisons=0;higherr=0.
    if L<=3:
        V=np.concatenate(basis,axis=1);O=V.T@F@V
        e=allE;gaps=e[:,None]-e[None,:]
        def word(times,beta,theta):
            A=np.exp(-1j*theta)*O+np.exp(1j*theta)*O.T
            W=np.eye(D,dtype=complex)
            for t in times:W=W@(np.exp(1j*t*gaps)*A)
            p=np.exp(-beta*e-np.max(-beta*e));p/=p.sum()
            return p@np.diag(W)
        for i in range(8):
            r=int(rng.integers(0,M));ts=rng.uniform(-2,2,r)
            for beta in [-1,0,1]:
                lowerr=max(lowerr,abs(word(ts,beta,0)-word(ts,beta,np.pi/3)));comparisons+=1
        assert lowerr<1e-10
        for i in range(8):
            ts=rng.uniform(-5,5,M)
            higherr=max(higherr,abs(word(ts,0,0)-word(ts,0,np.pi/3)))
        assert higherr>1e-12
    return {'L':L,'dimension':D,'M':M,'positive_ground_overlaps':M,'min_ground_overlap':float(min(overlaps)),
            'log_abs_target_path_product':float(sum(np.log(overlaps))), 'minimum_nonzero_shift_mismatch':float(min_gap),
            'norm_H_difference':float(gap),'low_word_checks':comparisons,'max_low_word_difference':float(lowerr),
            'largest_sampled_first_order_difference':float(higherr)}
def main():
    routing=[]
    for L in range(2,10):
        count=0;maxmoves=0
        for x in states(L):
            y,n=normalize(x);assert charge(x)==charge(y);count+=1;maxmoves=max(maxmoves,n)
        routing.append({'L':L,'configurations':count,'max_forward_moves':maxmoves})
    diag=[exact_diag_certificate(L) for L in range(2,8)]
    matrices=[physical(L) for L in range(2,6)]
    report={'exact_routing':routing,'exact_diagonal_tuple_certificates':diag,'physical_numerical_checks':matrices,
            'scope':'Exact integer routing and zero-coupling tuple certificates; finite matrix diagnostics are floating point. The all-size generic argument is analytic.'}
    out=Path(__file__).parent/'evidence';out.mkdir(exist_ok=True)
    (out/'qutrit-checks.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
if __name__=='__main__':main()
