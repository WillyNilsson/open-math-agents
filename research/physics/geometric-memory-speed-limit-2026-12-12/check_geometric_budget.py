"""Finite diagnostics of the geometric lower bound and exact relaxed-oracle protocol.
These are numerical checks, not the proof. NumPy/SciPy only.
"""
import json, math
from pathlib import Path
import numpy as np
from scipy.linalg import expm, eigvalsh, svdvals

rng=np.random.default_rng(20261212)
def trdist(a,b): return float(np.sum(np.abs(eigvalsh(a-b)))/2)
def random_u(n):
    z=rng.normal(size=(n,n))+1j*rng.normal(size=(n,n));q,r=np.linalg.qr(z)
    return q

def geom_checks():
    rows=[]
    for D,a in [(2,2),(4,2),(6,2),(6,3),(8,4),(12,4)]:
        n=D*a; p=np.diag(np.tile([1]+[0]*(a-1),D)).astype(complex)
        R0=2*p-np.eye(n);delta=np.kron(np.diag([1.,-1.]+[0.]*(D-2)),np.eye(a))
        for trial in range(10):
            U=np.eye(n,dtype=complex);T=0
            for j in range(4):
                C=random_u(n);t=float(rng.uniform(0,.35));K=C@delta@C.conj().T
                U=expm(-1j*t*K)@U;T+=t
            q=U@p@U.conj().T
            angles=np.arccos(np.clip(svdvals(U[np.ix_(np.arange(0,n,a),np.arange(0,n,a))]),0,1))
            assert abs(trdist(p/D,q/D)-np.sin(angles).sum()/D)<1e-10
            phases=np.angle(np.linalg.eigvals((2*q-np.eye(n))@R0))
            assert abs(sum(abs(phases))-4*sum(angles))<1e-6
            assert angles.sum()<=a*T+1e-6
            assert max(angles)<=T+1e-6
            bound=math.sin(min(math.pi/2,a*T/D,T))
            assert trdist(p/D,q/D)<=bound+1e-9
            rows.append({'D':D,'memory_dimension':a,'time':T,'distance':trdist(p/D,q/D),'bound':bound})
    return rows

def oracle_protocol(D,a,angle,bias=1.):
    # memory = slots of size a/2 times a flag qubit; basis (system,slot,flag)
    assert a%2==0 and D%2==0
    b=a//2;n=D*a
    flag=np.array([[.5,bias/2],[bias/2,.5]],complex)
    mem=np.kron(np.diag([1.]+[0.]*(b-1)),flag)
    rho=np.kron(np.eye(D)/D,mem);rhos=[rho.copy(),rho.copy()]
    h=np.diag([1.,-1.]+[0.]*(D-2));delta=np.kron(h,np.eye(a))
    swap=np.arange(n)
    for s in range(b):
        i=2*s+1;j=a+2*s+1;swap[i],swap[j]=swap[j],swap[i]
    C=np.eye(n)[:,swap]
    U=C@np.diag(np.exp(-1j*angle*np.diag(delta)))@C.T
    batches=0
    for start in range(0,D,a):
        active=list(range(start,min(start+a,D)));assert len(active)%2==0
        unused=[x for x in range(D) if x not in active]
        dest={x:(j%2,j//2) for j,x in enumerate(active)}
        off=[(i,s) for i in range(2,D) for s in range(b)]
        assert len(unused)<=len(off)
        dest.update(dict(zip(unused,off)))
        perm=[None]*(D*b)
        for x,(i,s) in dest.items():perm[x*b]=i*b+s
        remaining=iter(sorted(set(range(D*b))-{x for x in perm if x is not None}))
        perm=[next(remaining) if x is None else x for x in perm]
        T=np.kron(np.eye(D*b)[:,perm],np.eye(2))
        flagperm=np.arange(n)
        for x in active[1::2]:
            for s in range(b):
                i=x*a+2*s;flagperm[i],flagperm[i+1]=flagperm[i+1],flagperm[i]
        Align=np.eye(n)[:,flagperm]
        for hidx,V in enumerate((np.eye(n),U)):
            G=Align@T.T@V@T;rhos[hidx]=G@rhos[hidx]@G.conj().T
        batches+=1
    red=[np.trace(x.reshape(D,b,2,D,b,2),axis1=0,axis2=3) for x in rhos]
    red=[np.trace(x,axis1=0,axis2=2) for x in red]
    target=bias*math.sin(angle)
    observed=trdist(*red)
    assert abs(observed-target)<1e-10,(D,a,angle,bias,observed,target)
    assert batches==math.ceil(D/a)
    return {'D':D,'memory_dimension':a,'angle':angle,'bias':bias,'batches':batches,'total_time_at_lambda_one':batches*angle,'observed_distance':observed,'target_distance':target}

def optimal_oracle(D,a,r,p,q,angle):
    """Direct pair routing for arbitrary memory dimension and two-eigenvalue spectra."""
    assert 0<r<a and abs(r*p+(a-r)*q-1)<1e-12 and p>=q
    m=min(r,a-r); n=D*a; npairs=D*m; b=min(a,npairs)
    mem=np.diag([p]*r+[q]*(a-r)).astype(complex)
    rho=np.kron(np.eye(D)/D,mem); out=rho.copy()
    pairs=[(x*a+j,x*a+a-1-j) for x in range(D) for j in range(m)]
    pair_vecs=[];eye=np.eye(n,dtype=complex)
    for i,j in pairs:pair_vecs.append(((eye[:,i]+eye[:,j])/np.sqrt(2),(eye[:,i]-eye[:,j])/np.sqrt(2)))
    unpaired=sorted(set(range(n))-{v for ij in pairs for v in ij})
    phases=np.array([1.]*a+[-1.]*a+[0.]*(n-2*a))
    gcd=math.gcd(npairs,b);steps=npairs//gcd;reps=b//gcd;t=angle/reps
    for step in range(steps):
        active={(step*b+j)%npairs for j in range(b)}
        act=sorted(active);rest=sorted(set(range(npairs))-active)
        cols=[None]*n
        for k,j in enumerate(act):cols[k],cols[a+k]=pair_vecs[j]
        freezero=iter(range(2*a,n))
        for j in rest:
            cols[next(freezero)],cols[next(freezero)]=pair_vecs[j]
        unused=iter(unpaired)
        cols=[eye[:,next(unused)] if v is None else v for v in cols]
        U=np.column_stack(cols)
        assert np.max(abs(U.conj().T@U-eye))<1e-12
        G=(U*np.exp(-1j*t*phases))@U.conj().T
        out=G@out@G.conj().T
    red=np.trace(out.reshape(D,a,D,a),axis1=0,axis2=2)
    target=m*(p-q)*math.sin(angle);dist=trdist(mem,red)
    assert abs(dist-target)<1e-10
    assert abs(steps*t-angle*max(1.,npairs/a))<1e-10
    return {'D':D,'a':a,'r':r,'p':p,'q':q,'angle':angle,'time':steps*t,'batches':steps,'observed':dist,'target':target}

if __name__=='__main__':
    geom=geom_checks();oracle=[]
    for D,a in [(2,2),(6,2),(6,4),(6,6),(8,4),(10,6),(12,4),(12,12)]:
        for angle in (.25,math.pi/4,math.pi/2):oracle.append(oracle_protocol(D,a,angle))
    for D in (2,6,12):
        for bias in (0.,.3,.7,1.):oracle.append(oracle_protocol(D,2,math.pi/2,bias))
    direct=[]
    for D,a in [(2,2),(3,2),(5,3),(6,4),(7,5),(3,7),(9,6),(12,4)]:
        for r in sorted(set([1,a//2,a-1])):
            for bias in (0.,.4,1.):
                for angle in (.25,math.pi/2):direct.append(optimal_oracle(D,a,r,(1-bias)/a+bias/r,(1-bias)/a,angle))
    out=Path(__file__).parent/'evidence';out.mkdir(exist_ok=True)
    (out/'geometric-budget.json').write_text(json.dumps({'geometric_checks':geom,'oracle_protocol_checks':oracle,'scope':'Finite numerical diagnostics, not the all-size proof.'},indent=2)+'\n')
    (out/'optimal-oracle.json').write_text(json.dumps({'checks':direct,'scope':'Numeric tests of exact model with global routing and rank-two oracle.'},indent=2)+'\n')
    print(json.dumps({'geometric_checks':len(geom),'oracle_protocol_checks':len(oracle),'max_protocol_error':max(abs(r['observed_distance']-r['target_distance']) for r in oracle),'min_lower_bound_slack':min(r['bound']-r['distance'] for r in geom),'optimal_oracle_checks':len(direct),'max_direct_error':max(abs(r['observed']-r['target']) for r in direct)},indent=2))
