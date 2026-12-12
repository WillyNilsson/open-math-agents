import json, math
import numpy as np
from scipy.linalg import eigh, expm, svdvals
from pathlib import Path
from check_next import physical
rng=np.random.default_rng(20261212)

def check(L):
    H,F,u=physical(L);D=len(H);B=L+2;P=[F+F.T,1j*(F-F.T),np.diag(1-2*u)]
    phase=np.exp(1j*np.pi*u/3);Hs=[H,phase[:,None]*H*phase.conj()[None,:]]
    data=json.loads(Path(__file__).with_name('next_checks.json').read_text())['directional_derivative_checks'][L-1]
    v=np.array(data['direction']);T=data['horizon'];times=T*v[::-1]/v[0]
    models=[];zs=[]
    for h in Hs:
        e,V=eigh(h);U=(V*np.exp(-1j*e/B))@V.conj().T
        gs=[np.eye(D,dtype=complex),*P,U]
        ch=sum(np.kron(g.conj(),g) for g in gs)/5
        sig=svdvals(ch)
        assert abs(sig[0]-1)<1e-10 and sig[1]<1-1e-10
        K=(49+96*B)**L;gamma=1/(100*B*B*K*K)
        assert sig[1]**2<=1-gamma+1e-10
        U0=np.eye(D,dtype=complex);U1=U0.copy();last=0.
        for t in times:
            W=(V*np.exp(-1j*(t-last)*e))@V.conj().T
            U0=W@U0;U1=P[0]@W@U1;last=t
        VV=np.block([[U0,np.zeros_like(U0)],[np.zeros_like(U1),U1]])
        xanc=np.kron(np.array([[0,1],[1,0]]),np.eye(D));Kmat=VV.conj().T@xanc@VV
        W=Kmat[:D,D:];z=np.trace(W)/D;zs.append(z)
        assert np.max(abs(Kmat@Kmat-np.eye(2*D)))<1e-10
        err=[];Z=W.copy();nsteps=0
        for q in [1,10,100,1000,10000]:
            vflat=np.linalg.matrix_power(ch,q-nsteps)@Z.reshape(-1,order='F');Z=vflat.reshape(D,D,order='F');nsteps=q
            err.append(float(np.linalg.norm(Z-z*np.eye(D),2)))
        models.append((gs,W,Z,Kmat,sig[1],err))
    dz=zs[1]-zs[0];assert abs(dz)>1e-6
    phi=np.exp(-1j*np.angle(dz));mus=[float((phi*z).real) for z in zs];t=math.pi/(2*abs(mus[1]-mus[0]));states=[];syntherr=[]
    for gs,W,Z,Kmat,sigma,err in models:
        A=(phi*Z+(phi*Z).conj().T)/2
        Kbar=np.kron(np.array([[0,1],[1,0]]),A)
        Un=expm(-1j*t*Kbar);ideal=expm(-1j*t*np.kron(np.array([[0,1],[1,0]]),np.eye(D)*np.trace(A).real/D))
        syntherr.append(float(np.linalg.norm(Un-ideal,2)))
        r=rng.normal(size=D)+1j*rng.normal(size=D);r/=np.linalg.norm(r);vec=Un@np.r_[r,np.zeros(D)];vec=vec.reshape(2,D);states.append(vec@vec.conj().T)
        Ks=[]
        for _ in range(5):
            R=np.eye(D,dtype=complex)
            for k in rng.integers(0,5,20):R=gs[k]@R
            V=np.kron(np.eye(2),R);Ka=V@Kmat@V.conj().T
            Ks += [Ka,xanc@Ka@xanc]
        total=.4;N=5;step=np.eye(2*D,dtype=complex)
        for K0 in Ks:step=expm(-1j*total/(N*len(Ks))*K0)@step
        approx=np.linalg.matrix_power(step,N);exact=expm(-1j*total*sum(Ks)/len(Ks))
        assert np.linalg.norm(approx-exact,2)<=total**2/(2*N)+1e-10
    dist=sum(abs(eigh(states[1]-states[0],eigvals_only=True)))/2
    return {'L':L,'D':D,'max_second_singular_value':max(float(x[4]) for x in models),'twirl_error_trajectory':[x[5] for x in models],'normalized_trace_contrast':float(abs(dz)),'ideal_ancilla_rotation_time':t,'averaged_hamiltonian_unitary_errors':syntherr,'reduced_ancilla_distance':float(dist),'scope':'Averaged Hamiltonian and short signed Trotter diagnostics, not the enormous forward-only schedule.'}
if __name__=='__main__':
    rows=[check(L) for L in (1,2)]
    Path(__file__).with_name('twirl_checks.json').write_text(json.dumps(rows,indent=2)+'\n');print(json.dumps(rows,indent=2))
