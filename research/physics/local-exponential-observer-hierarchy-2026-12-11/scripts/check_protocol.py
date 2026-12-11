import json
from itertools import product
import numpy as np
from scipy.linalg import eigh
from pathlib import Path
from check_local import spectrum,physical

def run(L):
    rng=np.random.default_rng(20261211+L)
    b,t=spectrum(L);gs,H,Hlocal=physical(L,b);A=gs[L,0];D=len(A);M=2**(L-1);m=M//2
    sector_data=[];werr=0
    for a in [0,1]:
        data=[]
        for bits in product([0,1],repeat=L-1):
            angles=[2*np.pi*2**j*v/M for j,v in enumerate(bits)];angles[0]+=a*np.pi/M
            h=Hlocal(angles);en,V=eigh(h);op=V.conj().T@A@V;gap=en[:,None]-en[None,:]
            u0=np.eye(D,dtype=complex);u1=u0.copy()
            for j in range(m+1):
                Aj=np.exp(1j*j*t*gap)*op
                if j<m:u0=Aj@u0
                if j>0:u1=Aj@u1
            werr=max(werr,float(np.max(abs(u1.conj().T@u0-(-1)**(a+m//2)*np.eye(D)))))
            data.append((en,V))
        sector_data.append(data)
    errs=[]
    for _ in range(5):
        k=m;ts=rng.uniform(0,3,size=k)
        gates=[]
        for j in range(k):
            u,r=np.linalg.qr(rng.normal(size=(4,4))+1j*rng.normal(size=(4,4)))
            gates.append(np.kron(u,np.eye(D//2)))
        anc=np.array([[.5,.5],[.5,.5]],complex)
        models=[]
        for a in [0,1]:
            out=np.zeros((2,2),complex)
            for en,V in sector_data[a]:
                p=np.exp(-.4*en-np.max(-.4*en));p/=p.sum()
                r=np.kron(anc,(V*p)@V.conj().T)
                for dt,K in zip(ts,gates):
                    U=(V*np.exp(-1j*dt*en))@V.conj().T;G=K@np.kron(np.eye(2),U);r=G@r@G.conj().T
                out+=np.trace(r.reshape(2,D,2,D),axis1=1,axis2=3)/M
            models.append(out)
        errs.append(float(np.max(abs(models[0]-models[1]))))
    assert werr<1e-8 and max(errs)<1e-9
    return {'L':L,'qubits':2*L,'M':M,'lower_bound_rounds':m,'first_distinguishing_round':m+1,'forward_protocol_operator_error':werr,'random_ancilla_protocols':len(errs),'max_reduced_ancilla_difference':max(errs)}
if __name__=='__main__':
    rows=[run(L) for L in [3,4,5]]
    report={'cases':rows,'scope':'Numeric sector-matrix diagnostics only; exact bound and protocol are analytic.'}
    out=Path('evidence');out.mkdir(exist_ok=True);(out/'local-protocol.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
