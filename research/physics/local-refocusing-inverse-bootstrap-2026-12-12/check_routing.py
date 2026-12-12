"""Finite diagnostics: end gauge, local isolation, signed splitting,
mixed-radix Weyls, inverse correction and terminal discriminator.
These are diagnostics, not the all-size proof or a full physical pulse synthesis.
"""
from itertools import product
import json, math
from pathlib import Path
import numpy as np
from scipy.linalg import expm, eigh
rng=np.random.default_rng(20261212)

def physical(L):
    xs=list(product(range(2),*[range(3)]*L));D=len(xs);idx={x:i for i,x in enumerate(xs)}
    terms=[np.zeros((D,D),complex) for _ in range(L+2)]
    for i,x in enumerate(xs):
        terms[-1][i,i]=int(x[-1]==2)
        moves=[]
        if x[0]==1 and x[1]<2:moves.append(((0,x[1]+1)+x[2:],0))
        for j in range(1,L):
            if x[j]==2 and x[j+1]<2:
                y=list(x);y[j]=0;y[j+1]+=1;moves.append((tuple(y),j))
        if x[-1]==2:moves.append((x[:-1]+(0,),L))
        for y,j in moves:
            k=idx[y];terms[j][k,i]-=1;terms[j][i,k]-=1
    X=np.array(xs);H=sum(terms);th=np.pi/3
    def conj(A,u):return u[:,None]*A*u.conj()[None,:]
    H1=conj(H,np.exp(1j*th*X[:,0]));env=np.exp(1j*th*(X[:,1:]@2**np.arange(L)))
    hg=conj(H1,env);expected=sum(terms[:L])+conj(terms[L],env)+terms[L+1]
    assert np.max(abs(hg-expected))<1e-10
    phase=np.exp(1j*np.pi/2*X);phase[:,0]=np.exp(1j*np.pi*X[:,0]);parity=(-1.)**X[:,1:].sum(1)
    def iso(h,j):
        c=lambda a,k:conj(a,phase[:,k])
        if j==0:return (h-c(h,j))/2
        v=(h+c(h,j-1))/2
        return (v-c(v,j))/2
    errs=[];top=[]
    for h in (H,hg):
        for j in range(L):errs.append(np.max(abs(iso(h,j)-terms[j])))
        top.append((h+conj(h,parity))/2)
    assert max(errs)<1e-10
    assert np.max(abs(top[0]-terms[-1]-terms[-2]))<1e-10
    assert np.max(abs(top[1]-terms[-1]-conj(terms[-2],env)))<1e-10
    assert abs(np.linalg.norm(top[1]-top[0],2)-np.sqrt(3))<1e-10
    return {'L':L,'D':D,'max_edge_isolation_error':float(max(errs)),'terminal_difference_norm':float(np.linalg.norm(top[1]-top[0],2))},H,phase,terms

def lie_rank(p):
    S=np.diag(np.ones(2,dtype=np.int64),-1);T=np.zeros((p,p),np.int64);T[0,1]=1
    if p==4:T[2,3]=1  # actual embedded boundary lowering, with ancilla spectator
    H=np.kron(T,S)+np.kron(T.T,S.T);n=3*p;q=1009
    gs=[H]
    for i in range(p):
        for j in range(p):
            if i!=j:
                A=np.zeros((p,p),np.int64);A[i,j]=1;gs.append(np.kron(A,np.eye(3,dtype=np.int64)))
    for i in range(p-1):
        A=np.zeros((p,p),np.int64);A[i,i]=1;A[-1,-1]=-1;gs.append(np.kron(A,np.eye(3,dtype=np.int64)))
    rows=[];piv=[]
    def insert(A):
        v=A.ravel()%q
        for w,i in zip(rows,piv):v=(v-v[i]*w)%q
        nz=np.flatnonzero(v)
        if len(nz):i=int(nz[0]);v=v*pow(int(v[i]),-1,q)%q;rows.append(v);piv.append(i)
    for g in gs:insert(g)
    j=0
    while j<len(rows):
        v=rows[j].reshape(n,n);j+=1
        for g in gs:insert(g@v-v@g)
    if p>=3:assert len(rows)==n*n-1
    return {'left_dim':p,'complex_lie_rank_mod_1009':len(rows),'full_rank':n*n-1}

def suzuki(As,t,p):
    if p==1:
        out=np.eye(len(As[0]),dtype=complex)
        for A in list(As)+list(reversed(As)):out=out@expm(t*A/2)
        return out
    s=1/(4-4**(1/(2*p-1)))
    U=suzuki(As,t*s,p-1);V=suzuki(As,t*(1-4*s),p-1)
    return U@U@V@U@U

def splitting(L):
    _,H,P,terms=physical(L);j=L-1
    def c(A,k):return P[:,k,None]*A*P[:,k].conj()[None,:]
    if j==0:As=[-1j*H/2,1j*c(H,j)/2]
    else:As=[-1j*H/4,-1j*c(H,j-1)/4,1j*c(H,j)/4,1j*c(c(H,j-1),j)/4]
    assert np.linalg.norm(sum(As)+1j*terms[j],2)<1e-10
    t=.1;target=expm(-1j*t*terms[j]);errors=[]
    for p in (1,2,3):errors.append(float(np.linalg.norm(suzuki(As,t,p)-target,2)))
    assert errors[1]<errors[0] and errors[2]<errors[1]
    return {'L':L,'time':t,'orders':[2,4,6],'errors':errors}

def qft(rad):
    n=math.prod(rad);xs=np.array(list(product(*[range(d) for d in rad])));k=len(rad);Ds=np.array([math.prod(rad[:j]) for j in range(k)]); rev=n//(Ds*np.array(rad))
    xv=xs@Ds;yv=xs@rev
    U=np.eye(n,dtype=complex)
    for j in reversed(range(k)):
        F=np.exp(2j*np.pi*np.arange(rad[j])[:,None]*np.arange(rad[j])[None,:]/rad[j])/np.sqrt(rad[j]); gate=np.array([[1]],complex)
        for i,d in enumerate(rad):gate=np.kron(gate,F if i==j else np.eye(d))
        U=gate@U
        for i in range(j):U=np.exp(2j*np.pi*xs[:,i]*Ds[i]*xs[:,j]/(Ds[j]*rad[j]))[:,None]*U
    target=np.exp(2j*np.pi*yv[:,None]*xv[None,:]/n)/np.sqrt(n)
    shift=U.conj().T@np.diag(np.exp(2j*np.pi*yv/n))@U
    P=np.zeros((n,n));index={v:i for i,v in enumerate(xv)}
    for j,v in enumerate(xv):P[index[(v+1)%n],j]=1
    e1=np.max(abs(U-target));e2=np.max(abs(shift-P));assert max(e1,e2)<1e-10
    return {'radices':rad,'dimension':n,'fourier_error':float(e1),'shift_error':float(e2)}

def euler_word(n):
    seen={};stack=[((0,0),None)];out=[]
    while stack:
        v,label=stack[-1];i=seen.get(v,0)
        if i<2:
            seen[v]=i+1;w=list(v);w[i]=(w[i]+1)%n;stack.append((tuple(w),i))
        else:
            stack.pop()
            if label is not None:out.append(label)
    out=out[::-1];assert len(out)==2*n*n
    p=out.index(1);out=out[p+1:]+out[:p+1];assert out[-1]==1
    v=[0,0];seen_edges=set()
    for a in out:seen_edges.add((tuple(v),a));v[a]=(v[a]+1)%n
    assert len(seen_edges)==2*n*n and v==[0,0]
    return out*n

def rand_generator(n):
    H=rng.normal(size=(n,n))+1j*rng.normal(size=(n,n));H=(H+H.conj().T)/2;H-=np.trace(H)/n*np.eye(n);return 1j*H/np.linalg.norm(H,2)

def inversion(n):
    X=np.roll(np.eye(n,dtype=complex),1,axis=0);Z=np.diag(np.exp(2j*np.pi*np.arange(n)/n));phase=np.exp(1j*np.pi*(n-1)/n);X*=phase;Z*=phase
    w=euler_word(n);N=len(w);V=expm(rand_generator(n)*.8);E=[rand_generator(n) for _ in range(3)]
    rows=[]
    for eps in (0.,.04/N,.01/N,.0025/N):
        A=X@expm(eps*E[0]);B=Z@expm(eps*E[1]);Vi=expm(eps*E[2])@V.conj().T
        BB=B@Vi@V;U=np.eye(n,dtype=complex)
        for a in w[:-1]:U=U@(A if a==0 else BB)
        U=U@B@Vi;err=np.linalg.norm(U-V.conj().T,2);bound=32*N*N*eps**2
        assert err<=bound+1e-9
        rows.append({'epsilon':eps,'inverse_error':float(err),'bound':bound})
    return {'dimension':n,'word_length':N,'checks':rows}

def terminal():
    g=1.;th=np.pi/3;z=np.exp(-1j*8*th);T=np.zeros((3,3),complex);T[0,2]=1;P=np.diag([0,0,1]);h0=P-T-T.conj().T;h1=P-z*T-z.conj()*T.conj().T;delta=h1-h0;lam=np.sqrt(3);I=np.eye(6,dtype=complex)
    d,V=eigh(np.kron(delta,np.eye(2)));pos=np.flatnonzero(d>1e-10);neg=np.flatnonzero(d< -1e-10);zero=np.flatnonzero(abs(d)<1e-10)
    angle=np.pi/2;dt=angle/(2*lam);results=[]
    for r in (10,100,1000):
        E=[np.linalg.matrix_power(expm(1j*dt/r*np.kron(h0,np.eye(2)))@expm(-1j*dt/r*np.kron(h,np.eye(2))),r) for h in (h0,h1)]
        outs=[I.copy(),I.copy()]
        for start in range(3):
            act=[start,(start+1)%3];inactive=[i for i in range(3) if i not in act][0]
            basis=np.empty((6,6),complex)
            for k,j in enumerate(act):
                basis[:,pos[k]]=(I[:,2*j]+I[:,2*j+1])/np.sqrt(2);basis[:,neg[k]]=(I[:,2*j]-I[:,2*j+1])/np.sqrt(2)
            basis[:,zero[0]]=I[:,2*inactive];basis[:,zero[1]]=I[:,2*inactive+1]
            C=basis@V.conj().T
            for a in (0,1):outs[a]=C@E[a]@C.conj().T@outs[a]
        target=-1j*np.kron(np.eye(3),np.array([[0,1],[1,0]]))
        errors=[np.linalg.norm(outs[0]-I,2),np.linalg.norm(outs[1]-target,2)]
        results.append({'trotter_slices':r,'model_zero_error':float(errors[0]),'model_one_error':float(errors[1])})
    assert results[-1]['model_one_error']<.01
    return {'duration':3*dt,'checks':results}

if __name__=='__main__':
    out={'physical':[physical(L)[0] for L in range(1,5)],'pair_ranks':[lie_rank(p) for p in (2,3,4)],'splitting':[splitting(L) for L in (1,2,3)],'qft':[qft(rad) for rad in ([4,3],[4,3,3],[4,3,3,3])],'inverse_factory':[inversion(n) for n in (2,3,4,6,9,12)],'terminal':terminal(),'scope':'Finite diagnostics; not execution of recursive physical boundary synthesis or its asymptotic upper bound.'}
    path=Path(__file__).with_name('routing_checks.json');path.write_text(json.dumps(out,indent=2)+'\n');print(json.dumps(out,indent=2))
