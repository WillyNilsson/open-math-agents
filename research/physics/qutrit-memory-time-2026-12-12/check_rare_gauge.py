"""Independent exact charge/gauge checks and finite coherent-control diagnostics."""
from itertools import product
import json
from pathlib import Path
import numpy as np
from scipy.linalg import eigh


def system(L):
    xs=list(product(range(2),*[range(3)]*L)); D=len(xs); M=2**L
    ix={x:i for i,x in enumerate(xs)}
    H=np.zeros((D,D),dtype=np.int64); F=np.zeros_like(H)
    u=np.array([x[0] for x in xs],dtype=np.int64)
    r=np.array([sum(2**j*v for j,v in enumerate(x[1:]))%M for x in xs],dtype=np.int64)
    c=(r+u)%M
    for i,x in enumerate(xs):
        H[i,i]=int(x[-1]==2)
        if x[0]==0:F[ix[(1,)+x[1:]],i]=1
        moves=[]
        if x[0]==1 and x[1]<2:moves.append((0,x[1]+1)+x[2:])
        for j in range(1,L):
            if x[j]==2 and x[j+1]<2:
                y=list(x);y[j]=0;y[j+1]+=1;moves.append(tuple(y))
        if x[-1]==2:moves.append(x[:-1]+(0,))
        for y in moves:
            j=ix[y];H[j,i]-=1;H[i,j]-=1
    return xs,H,F,u,r,c


def exact_gauge(L):
    xs,H,F,u,r,c=system(L);D=len(xs);M=2**L;p=1009
    z=next(x for x in range(2,p) if (x*x-x+1)%p==0)
    def conjugate(A, exponents):
        b=np.array([pow(z,int(k),p) for k in exponents],dtype=np.int64)
        bi=np.array([pow(int(k),-1,p) for k in b],dtype=np.int64)
        return (b[:,None]*A*bi[None,:])%p
    H1=conjugate(H,u)
    assert np.array_equal(conjugate(H1,c-u),H%p)
    A=F+F.T;A1=conjugate(A,c-u)
    rare=np.flatnonzero(r==M-1)
    assert len(rare)==2 and all(xs[i][1:]==(1,)*L for i in rare)
    support=np.argwhere((A1-A)%p)
    assert len(support)==2 and set(support.ravel())==set(rare)
    Hg=conjugate(H1,r)
    supportH=np.argwhere((Hg-H)%p)
    assert len(supportH)==2 and len(set(supportH.ravel()))==2
    return {'L':L,'dimension':D,'rare_probe_entries':len(support),'rare_hamiltonian_entries':len(supportH)}


def counts(L):
    M=2**L; x=np.zeros(M,dtype=np.int64); x[0]=1
    for j in range(L):x=x+np.roll(x,2**j)+np.roll(x,2**(j+1))
    assert x.sum()==3**L and x[-1]==1 and x.min()==1
    return {'L':L,'digits':int(x.sum()),'rare_count':int(x[-1]),'max_count':int(x.max())}


def thermal(L):
    xs,H,F,u,r,c=system(L);D=len(xs);M=2**L;z=np.exp(1j*np.pi/3)
    H=H.astype(complex);H1=z**(u[:,None]-u[None,:])*H
    Hg=z**(r[:,None]-r[None,:])*H1
    A=(F+F.T).astype(complex);Ap=z**((c-u)[:,None]-(c-u)[None,:])*A
    delta=Hg-H
    assert abs(np.linalg.norm(delta,2)-np.sqrt(3))<1e-10
    assert abs(sum(abs(eigh(delta,eigvals_only=True)))-2*np.sqrt(3))<1e-10
    assert abs(sum(abs(eigh(Ap-A,eigvals_only=True)))-2*np.sqrt(3))<1e-10
    E,V=eigh(H);Eg,Vg=eigh(Hg)
    assert max(abs(E-Eg))<1e-10
    rows=[]
    for beta in (-1.5,-.4,0.,.4,1.5):
        p=np.exp(-beta*E-np.max(-beta*E));p/=p.sum()
        pg=np.exp(-beta*Eg-np.max(-beta*Eg));pg/=pg.sum()
        rho=(V*p)@V.conj().T;rhog=(Vg*pg)@Vg.conj().T
        d=float(sum(abs(eigh(rhog-rho,eigvals_only=True)))/2)
        upper=abs(beta)*p.max()*np.sqrt(3)
        assert d<=upper+1e-10
        rows.append({'beta':beta,'distance':d,'bound':float(upper)})
    return {'L':L,'thermal':rows}


def protocols(L,a,seed):
    xs,H,F,u,r,c=system(L);D=len(xs);M=2**L;z=np.exp(1j*np.pi/3)
    H=H.astype(complex);H1=z**(u[:,None]-u[None,:])*H
    E,V=eigh(H);E1,V1=eigh(H1)
    rng=np.random.default_rng(seed)
    anc=np.zeros((a,a),complex);anc[0,0]=1
    init=np.kron(anc,np.eye(D)/D)
    out=[]
    for case in range(5):
        k=int(rng.integers(1,2*M+1));dt=rng.uniform(0,0.5,k);sigma=[init.copy(),init.copy()]
        for t in dt:
            Q,_=np.linalg.qr(rng.normal(size=(2*a,2*a))+1j*rng.normal(size=(2*a,2*a)))
            G=np.kron(Q,np.eye(3**L))
            for i,(ev,vec) in enumerate(((E,V),(E1,V1))):
                U=(vec*np.exp(-1j*t*ev))@vec.conj().T
                P=G@np.kron(np.eye(a),U);sigma[i]=P@sigma[i]@P.conj().T
        red=[np.trace(x.reshape(a,D,a,D),axis1=1,axis2=3) for x in sigma]
        d=float(sum(abs(eigh(red[1]-red[0],eigvals_only=True)))/2)
        time=float(dt.sum());bound=min(1.,np.sqrt(3)*a*k/3**L,np.sqrt(3)*a*time/3**L)
        assert d<=bound+1e-10
        out.append({'L':L,'ancilla_dim':a,'rounds':k,'time':time,'distance':d,'bound':bound})
    return out


def main():
    report={'exact_residue_counts':[counts(L) for L in range(1,17)],'exact_modular_gauges':[exact_gauge(L) for L in range(1,6)],'thermal_norm_checks':[thermal(L) for L in range(1,5)],'coherent_protocols':[r for L in (1,2,3) for a in (2,4) for r in protocols(L,a,20261212+100*L+a)],'scope':'Exact modular support and residue counts; thermal and protocol tests are numerical diagnostics, not the all-size proofs.'}
    out=Path(__file__).parent/'evidence';out.mkdir(exist_ok=True)
    (out/'rare-gauge.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps({'residue_sizes':len(report['exact_residue_counts']),'exact_gauge_sizes':len(report['exact_modular_gauges']),'thermal_checks':sum(len(x['thermal']) for x in report['thermal_norm_checks']),'protocols':len(report['coherent_protocols']),'largest_observed_distance':max(x['distance'] for x in report['coherent_protocols'])},indent=2))
if __name__=='__main__':main()
