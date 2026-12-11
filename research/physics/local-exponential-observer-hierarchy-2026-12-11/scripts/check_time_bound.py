import json
from itertools import product
import numpy as np
from scipy.linalg import eigh
from pathlib import Path
from check_local import spectrum,physical

def calc(L):
    b,t=spectrum(L);_,_,Hlocal=physical(L,b);M=2**(L-1)
    maxdelta=0.;gibbs_ratio=0.;evolution_ratio=0.;checks=0
    for bits in product([0,1],repeat=L-1):
        a=[2*np.pi*2**j*v/M for j,v in enumerate(bits)]
        a1=a.copy();a1[0]+=np.pi/M
        H0,H1=Hlocal(a),Hlocal(a1);delta=float(np.linalg.norm(H1-H0,2));maxdelta=max(maxdelta,delta)
        assert delta<=np.pi/M+1e-12
        e0,V0=eigh(H0);e1,V1=eigh(H1)
        for beta in [-2.,-.3,0.,.4,1.,3.]:
            p0=np.exp(-beta*e0-np.max(-beta*e0));p0/=p0.sum();p1=np.exp(-beta*e1-np.max(-beta*e1));p1/=p1.sum()
            diff=(V1*p1)@V1.conj().T-(V0*p0)@V0.conj().T
            trace_norm=float(sum(abs(np.linalg.eigvalsh(diff))))
            assert trace_norm<=abs(beta)*delta+1e-11
            if beta:gibbs_ratio=max(gibbs_ratio,trace_norm/(abs(beta)*delta))
            checks+=1
        for time in [.1,1.,3.,t]:
            U0=(V0*np.exp(-1j*time*e0))@V0.conj().T;U1=(V1*np.exp(-1j*time*e1))@V1.conj().T
            err=float(np.linalg.norm(U1-U0,2));assert err<=delta*time+1e-10
            evolution_ratio=max(evolution_ratio,err/(delta*time));checks+=1
    return {'L':L,'M':M,'delta_H':maxdelta,'bound_pi_over_M':np.pi/M,'max_Gibbs_ratio':gibbs_ratio,'max_evolution_ratio':evolution_ratio,'checks':checks}
if __name__=='__main__':
    rows=[calc(L) for L in [3,4,5]]
    out=Path('evidence');out.mkdir(exist_ok=True);data={'cases':rows,'scope':'Numeric checks only; Duhamel and Schatten Holder proof is analytic.'};(out/'time-bound.json').write_text(json.dumps(data,indent=2)+'\n');print(json.dumps(data,indent=2))
