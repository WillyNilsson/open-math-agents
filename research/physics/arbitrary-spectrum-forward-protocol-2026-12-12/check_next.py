import json, math
from itertools import product
import numpy as np
from scipy.linalg import eigh
from scipy.optimize import minimize
from pathlib import Path
rng=np.random.default_rng(20261212)

def optimal_angles(t,D,T,lam=1):
    a=len(t);m=a//2;w=t[:m]-t[::-1][:m]
    c=min(math.pi/2,lam*T); B=a*lam*T/D
    if B>=m*c:return np.full(m,c)
    if B<=0:return np.zeros(m)
    def theta(mu):
        x=np.zeros(m);mask=w>mu
        x[mask]=np.minimum(c,np.arccos(np.clip(mu/w[mask],0,1)))
        return x
    if sum(theta(0))<=B:return theta(0)
    lo,hi=0.,max(w)
    for _ in range(90):
        mid=(lo+hi)/2
        if sum(theta(mid))>B:lo=mid
        else:hi=mid
    return theta(hi)

def schedule(lengths,T,cap):
    assert max([0]+list(lengths))<=T+1e-10 and sum(lengths)<=cap*T+1e-10
    starts=np.r_[0,np.cumsum(lengths)[:-1]]
    intervals=[]
    for j,(s,d) in enumerate(zip(starts,lengths)):
        if d<1e-13:continue
        lo=s%T; hi=lo+d
        if lo<T-1e-13:intervals.append((lo,min(T,hi),j))
        if hi>T+1e-13:intervals.append((0,hi-T,j))
    cuts=sorted(set([0.,T]+[v for lo,hi,j in intervals for v in [lo,hi]]));result=[]
    got=np.zeros(len(lengths))
    for l,r in zip(cuts,cuts[1:]):
        if r-l<1e-12:continue
        q=(l+r)/2
        active=[j for lo,hi,j in intervals if lo<q<hi]
        assert len(active)<=cap and len(active)==len(set(active))
        got[active]+=r-l
        result.append((r-l,active))
    assert np.max(abs(got-lengths))<1e-9
    return result

def oracle(D,t,T):
    a=len(t);m=a//2;n=D*a
    theta=optimal_angles(t,D,T);w=t[:m]-t[::-1][:m];val=float(w@np.sin(theta));cap=min(math.pi/2,T);B=a*T/D
    if m>0:
        res=minimize(lambda x:-w@np.sin(x),np.minimum(np.full(m,B/m),cap),bounds=[(0,cap)]*m,constraints=[{'type':'ineq','fun':lambda x:B-sum(x)}],method='SLSQP',options={'ftol':1e-11,'maxiter':500})
        assert res.success or abs(res.fun+val)<1e-7
        assert abs(res.fun+val)<2e-7
    pairs=[(x*a+j,x*a+a-1-j) for x in range(D) for j in range(m)]
    lengths=np.tile(theta,D);sched=schedule(lengths,T,a)
    rho=np.kron(np.eye(D)/D,np.diag(t)).astype(complex);I=np.eye(n,dtype=complex);Utot=I.copy()
    phases=np.r_[np.ones(a),-np.ones(a),np.zeros(n-2*a)]
    for dt,active in sched:
        cols=[None]*n; used=set()
        for k,j in enumerate(active):
            v,u=pairs[j];cols[k]=(I[:,v]+I[:,u])/np.sqrt(2);cols[a+k]=(I[:,v]-I[:,u])/np.sqrt(2);used.update([v,u])
        unused=iter(x for x in range(n) if x not in used)
        cols=[I[:,next(unused)] if v is None else v for v in cols]
        U=np.column_stack(cols)
        assert np.max(abs(U.conj().T@U-I))<1e-12
        k=len(active);ph2=phases.copy();ph2[k:a]*=-1;ph2[a+k:2*a]*=-1
        E1=(U*np.exp(-1j*dt/2*phases))@U.conj().T;E2=(U*np.exp(-1j*dt/2*ph2))@U.conj().T
        Utot=E2@E1@Utot
    out=Utot@rho@Utot.conj().T;red=np.trace(out.reshape(D,a,D,a),axis1=0,axis2=2)
    dist=sum(abs(eigh(red-np.diag(t),eigvals_only=True)))/2
    assert abs(dist-val)<1e-9
    return {'D':D,'a':a,'T':T,'spectrum':list(t),'angles':list(theta),'bound':val,'observed':float(dist),'intervals':len(sched)}

def physical(L):
    xs=list(product(range(2),*[range(3)]*L));D=len(xs);idx={x:i for i,x in enumerate(xs)}
    H=np.zeros((D,D),dtype=np.int64);F=np.zeros_like(H);u=np.array([x[0] for x in xs])
    for i,x in enumerate(xs):
        H[i,i]=int(x[-1]==2)
        if x[0]==0:F[idx[(1,)+x[1:]],i]=1
        moves=[]
        if x[0]==1 and x[1]<2:moves.append((0,x[1]+1)+x[2:])
        for j in range(1,L):
            if x[j]==2 and x[j+1]<2:
                y=list(x);y[j]=0;y[j+1]+=1;moves.append(tuple(y))
        if x[-1]==2:moves.append(x[:-1]+(0,))
        for y in moves:j=idx[y];H[j,i]-=1;H[i,j]-=1
    return H,F,u

def directional(L):
    M=2**L;s=2*M;p=1009;z=next(x for x in range(2,p) if (x*x-x+1)%p==0)
    H,F,u=physical(L);D=len(H)
    ad=[F]
    for k in range(s):ad.append((H@ad[-1]-ad[-1]@H)%p)
    fact=[math.factorial(k)%p for k in range(s+1)]
    ad=[X*pow(fact[k],-1,p)%p for k,X in enumerate(ad)]
    def raising_coeff(v):
        P=[np.eye(D,dtype=np.int64)]+[np.zeros((D,D),dtype=np.int64) for _ in range(s)]
        for x in v:
            G=[pow(int(x),k,p)*ad[k]%p for k in range(s+1)]
            P=[sum(P[i]@G[k-i] for i in range(k+1))%p for k in range(s+1)]
        return int(np.trace(P[s]))%p
    for trial in range(40):
        v=np.array([(M-j)*(s+1)+int(rng.integers(s+1))+1 for j in range(1,M+1)])
        h1=raising_coeff(v);h2=raising_coeff(v[::-1]);c=((pow(z,-M,p)-1)*h1+(pow(z,M,p)-1)*h2)*fact[s]%p
        if c:break
    assert c!=0 and np.all(v[:-1]>v[1:])
    phase=np.exp(1j*np.pi*u/3);Hs=[H,phase[:,None]*H*phase.conj()[None,:]];X=F+F.T
    es=[eigh(h) for h in Hs];best=0;bestT=0
    for T in np.linspace(.1,10,101):
        vals=[]
        for e,V in es:
            x=V.conj().T@X@V;P=np.eye(D,dtype=complex)
            for k in v:
                t=T*k/v[0];P=P@(np.exp(1j*t*(e[:,None]-e[None,:]))*x)
            vals.append(np.trace(P)/D)
        diff=abs(vals[1]-vals[0])
        if diff>best:best=diff;bestT=T
    assert best>1e-12
    ts=bestT*v[::-1]/v[0];dcs=[]
    for e,V in es:
        U0=np.eye(D,dtype=complex);U1=U0.copy();last=0.
        for t in ts:
            W=(V*np.exp(-1j*(t-last)*e))@V.conj().T
            U0=W@U0;U1=X@W@U1;last=t
        dcs.append(np.trace(U0.conj().T@U1)/D)
    assert abs(abs(dcs[1]-dcs[0])-best)<1e-10
    return {'L':L,'D':D,'M':M,'direction':v.tolist(),'derivative_mod_prime':c,'prime':p,'sampled_forward_contrast':best,'horizon':float(bestT)}

if __name__=='__main__':
    rows=[]
    for D,a in [(2,2),(2,5),(3,3),(4,4),(5,5),(6,3),(6,6),(7,5),(9,7)]:
        for trial in range(8):
            t=np.sort(rng.dirichlet(np.ones(a)))[::-1]
            T=float(rng.uniform(.02,5));rows.append(oracle(D,t,T))
    dirs=[directional(L) for L in (1,2,3)]
    report={'mixed_memory_protocols':rows,'directional_derivative_checks':dirs,'max_oracle_error':max(abs(r['observed']-r['bound']) for r in rows),'scope':'Numerical oracle checks and exact finite-field directional derivative diagnostics; not universal proof or one-copy boundary routing.'}
    path=Path(__file__).parent/'next_checks.json';path.write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps({k:v for k,v in report.items() if k!='mixed_memory_protocols'},indent=2));print('oracle cases',len(rows))
