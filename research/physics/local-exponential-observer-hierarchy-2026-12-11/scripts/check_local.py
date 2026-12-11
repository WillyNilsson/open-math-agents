import json, math
from itertools import product
import numpy as np
from scipy.linalg import eigh, expm
from functools import reduce
from pathlib import Path
I=np.eye(2,dtype=complex); X=np.array([[0,1],[1,0]],complex); Y=np.array([[0,-1j],[1j,0]],complex); Z=np.diag([1,-1]).astype(complex)
def kron(ms): return reduce(np.kron,ms)
def pauli(L,ops):return kron([ops.get(j,I) for j in range(L,-1,-1)])
def gamma(L,i,a):return pauli(L,{**{j:Z for j in range(i+1,L+1)},i:X if a==0 else Y})
def rot(phi):return np.array([[np.cos(phi),-np.sin(phi)],[np.sin(phi),np.cos(phi)]])
def spectrum(L,g=1.):
    d=2*L;b=g/d*np.sqrt(np.arange(1,d+1)*(d+1-np.arange(1,d+1)))
    K=np.diag(b,-1)-np.diag(b,1)
    t=np.pi*d/(2*g);R=expm(t*K)
    assert np.max(abs(R[:,0]-np.eye(d+1)[:,-1]))<1e-10
    assert np.max(abs(R[:,-1]-np.eye(d+1)[:,0]))<1e-10
    assert np.linalg.norm(K,2)<=g+1e-10
    return b,t

def physical(L,b):
    gs={(i,a):gamma(L,i,a) for i in range(L+1) for a in range(2)}
    path=[(i,0) for i in range(L,0,-1)]+[(0,0)]+[(i,1) for i in range(1,L+1)]
    H=sum(.5j*w*gs[p]@gs[q] for w,p,q in zip(b,path,path[1:]))
    central=.5j*b[L-1]*(gs[1,0]@gs[0,0]+gs[0,0]@gs[1,1])
    def Hlocal(angles):
        H=central.copy()
        for i,angle in enumerate(angles,1):
            c=(-1)**(L-i-1)*angle
            D=rot(-c)@np.diag([1.,-1.])
            w=b[L-i-1]
            for a in range(2):
                for z in range(2):H+=.5j*w*D[a,z]*gs[i+1,a]@gs[i,z]
        return H
    assert np.max(abs(H-Hlocal([0]*(L-1))))<1e-12
    return gs,H,Hlocal

def one_case(L):
    b,t=spectrum(L);gs,H,Hlocal=physical(L,b);A=gs[L,0];B=gs[L,1];D=len(A);M=2**(L-1);m=M//2
    en,V=eigh(H);U=(V*np.exp(1j*t*en))@V.conj().T
    assert np.max(abs(U@A@U.conj().T-B))<1e-10
    assert np.max(abs(U@B@U.conj().T-A))<1e-10
    rng=np.random.default_rng(20261211+L)
    def gauge_angles(bits,a):
        angles=[2*np.pi*2**j*b/M for j,b in enumerate(bits)]
        angles[0]+=a*np.pi/M
        phi=[0.,0.]
        for i,ang in enumerate(angles,1):phi.append(-phi[-1]+(-1)**(L-i-1)*ang)
        assert abs(phi[-1]-sum(angles))<1e-10
        return angles,phi
    models=[];gauge_err=0.;spectral_err=0.;werr=0.
    for a in [0,1]:
        ats=[]
        for bits in product([0,1],repeat=L-1):
            angles,phi=gauge_angles(bits,a);h=Hlocal(angles)
            G=kron([np.diag([np.exp(1j*phi[j]/2),np.exp(-1j*phi[j]/2)]) for j in range(L,-1,-1)])
            gauge_err=max(gauge_err,float(np.max(abs(h-G@H@G.conj().T))))
            e,u=eigh(h);spectral_err=max(spectral_err,float(np.max(abs(en-e))))
            ut=(u*np.exp(1j*t*e))@u.conj().T
            W=np.linalg.matrix_power(ut@A@ut.conj().T@A,m)
            werr=max(werr,float(np.max(abs(W-(-1)**(a+m//2)*np.eye(D)))))
            ats.append((e,u.conj().T@A@u))
        models.append(ats)
    assert max(gauge_err,spectral_err,werr)<2e-8
    err=0.;checks=0
    for _ in range(24):
        ell=int(rng.integers(0,M));times=rng.uniform(-2,2,ell)
        vals=[]
        for a in [0,1]:
            v=np.zeros(3,complex)
            for e,op in models[a]:
                P=np.eye(D,dtype=complex);gap=e[:,None]-e[None,:]
                for ti in times:P=P@(np.exp(1j*ti*gap)*op)
                for ib,beta in enumerate([0.,.7,-1.2]):
                    p=np.exp(-beta*e-np.max(-beta*e));p/=p.sum();v[ib]+=p@np.diag(P)/M
            vals.append(v)
        err=max(err,float(max(abs(vals[0]-vals[1]))));checks+=3
    assert err<2e-8
    return dict(cells=L+1,qubits=2*L,first_order=M,sector_count=M,transfer_time=t,gauge_error=gauge_err,spectral_error=spectral_err,witness_error=werr,arbitrary_word_checks=checks,largest_low_order_difference=err)

if __name__=='__main__':
    rows=[one_case(L) for L in [3,4,5]]
    for L in range(2,31):spectrum(L)
    result={'full_spin_checks':rows,'one_particle_transfer_sizes':29,'scope':'Floating-point physical matrix diagnostics; all-size proof is analytic.'}
    out=Path('evidence');out.mkdir(exist_ok=True);(out/'local-hierarchy.json').write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(result,indent=2))
