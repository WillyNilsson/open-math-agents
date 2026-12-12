import json, math
import numpy as np
from scipy.linalg import eigh
from check_next import schedule, optimal_angles, rng
from pathlib import Path

def joint_oracle(D,a,T):
    n=D*a;h=D*(a//2);mu=np.sort(rng.dirichlet(np.ones(n)))[::-1]
    w=mu[:h]-mu[::-1][:h]
    cap=min(math.pi/2,T);budget=a*T
    def theta(z):
        x=np.zeros(h);keep=w>z;x[keep]=np.minimum(cap,np.arccos(z/w[keep]));return x
    if sum(theta(0))<=budget:x=theta(0)
    else:
        l,r=0.,max(w)
        for _ in range(90):
            c=(l+r)/2
            if sum(theta(c))>budget:l=c
            else:r=c
        x=theta(r)
    sched=schedule(x,T,a);I=np.eye(n,dtype=complex);Utot=I.copy()
    phases=np.r_[np.ones(a),-np.ones(a),np.zeros(n-2*a)]
    for dt,active in sched:
        cols=[None]*n;used=set()
        for k,j in enumerate(active):
            l,r=j,n-1-j;cols[k]=(I[:,l]+I[:,r])/np.sqrt(2);cols[a+k]=(I[:,l]-I[:,r])/np.sqrt(2);used.update([l,r])
        unused=iter(i for i in range(n) if i not in used);cols=[I[:,next(unused)] if v is None else v for v in cols];U=np.column_stack(cols)
        k=len(active);ph2=phases.copy();ph2[k:a]*=-1;ph2[a+k:2*a]*=-1
        E1=(U*np.exp(-1j*dt/2*phases))@U.conj().T;E2=(U*np.exp(-1j*dt/2*ph2))@U.conj().T;Utot=E2@E1@Utot
    rho=np.diag(mu);dr=Utot@rho@Utot.conj().T-rho;vals,V=eigh(dr)
    positive=[s*a+j for s in range(D) for j in range(a//2)]
    other=[j for j in range(n) if j not in positive]
    B=np.eye(n)[:,other+positive]@V.conj().T
    red=np.trace((B@dr@B.conj().T).reshape(D,a,D,a),axis1=0,axis2=2)
    observed=sum(abs(eigh(red,eigvals_only=True)))/2;bound=w@np.sin(x)
    assert abs(observed-bound)<1e-10
    return {'D':D,'a':a,'T':T,'observed':float(observed),'expected':float(bound),'intervals':len(sched)}
if __name__=='__main__':
    rows=[joint_oracle(D,a,float(rng.uniform(.02,5))) for D,a in [(2,2),(2,3),(3,3),(4,5),(5,4),(7,3)] for _ in range(6)]
    out={'cases':rows,'max_error':max(abs(r['observed']-r['expected']) for r in rows)}
    Path(__file__).with_name('joint_checks.json').write_text(json.dumps(out,indent=2)+'\n')
    print(len(rows),out['max_error'])
