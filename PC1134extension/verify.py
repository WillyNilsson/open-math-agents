"""Finite diagnostics for the geometry supplement. Run with NumPy and assertions."""
import numpy as np
from itertools import product
from collections import deque

def block(dim):
    planar=[tuple(map(int,s)) for s in
            "00 10 20 30 31 21 11 12 22 32 33 23 13 03 02 01".split()]
    nxt={}
    for z in range(1 if dim==2 else 4):
        cycle=[v if dim==2 else v+(z,) for v in planar]
        if z%2:
            cycle.reverse()
        nxt.update(zip(cycle,cycle[1:]+cycle[:1]))
    if dim==2:
        return nxt,[(0,1),(3,0),(1,0),(2,3)]
    for p,q in [((1,2,0),(2,2,1)),((2,1,1),(3,1,2)),((1,2,2),(2,2,3))]:
        nxt[p],nxt[q]=nxt[q],nxt[p]
    return nxt,[(0,1,0),(3,0,0),(1,0,0),(2,3,0),(2,1,0),(1,1,3)]

def geometry(dim,n):
    adj,face=block(dim)
    plus=lambda u,v:tuple(4*a+b for a,b in zip(u,v))
    nxt={}
    previous=set()
    for r in range(1,n+1):
        inside=set(product(range(-r,r),repeat=dim))
        shell=inside-previous
        previous=inside
        for u in shell:
            nxt.update({plus(u,p):plus(u,q) for p,q in adj.items()})
        def join(u,v,j):
            a=plus(u,face[2*j+1])
            b=plus(v,face[2*j])
            nxt[a],nxt[b]=nxt[b],nxt[a]
        root=min(shell)
        todo=deque([root])
        shell.remove(root)
        while todo:
            u=todo.popleft()
            for j in range(dim):
                for sign in (-1,1):
                    v=list(u)
                    v[j]+=sign
                    v=tuple(v)
                    if v in shell:
                        shell.remove(v)
                        todo.append(v)
                        join(min(u,v),max(u,v),j)
        assert not shell
        if r>1:
            join((r-2,)+(0,)*(dim-1),(r-1,)+(0,)*(dim-1),0)
        cur=start=min(nxt)
        visited=set()
        while cur not in visited:
            visited.add(cur)
            t=nxt[cur]
            assert sum(abs(a-b) for a,b in zip(cur,t))==1
            cur=t
        assert cur==start and len(visited)==len(nxt)==(8*r)**dim
    print(f'{dim} transverse dimensions, {n} nested cycles, {len(nxt)} vertices verified')

rng=np.random.default_rng(20261212)
def potentials(L,W):
    # Compute coherent pulse columns together for one group.
    f=np.arange(L+1,dtype=float)
    funcs=np.array([f/L,f*(L-f)]+[2*np.minimum(f,j)*(L-np.maximum(f,j))/L
                                  for j in range(1,L)])
    lap=funcs[:,1:-1]-(funcs[:,:-2]+funcs[:,2:])/2
    m=W//8
    V=np.zeros((L+1,2,m))
    M=np.zeros(len(funcs))
    visits=np.zeros(L-1)
    left=right=0.
    for y in range(1,W//2):
        if y%2==1 and y<W//4:
            V[1,0,y//2]=1.
        assert np.linalg.eigvalsh(V.reshape(-1,m).T@V.reshape(-1,m))[-1]<1+1.e-10
        a=V[1:L]*rng.choice([-1.,1.],size=(L-1,2,1))
        mass=(a*a).sum(axis=(1,2))
        visits+=mass
        V.fill(0.)
        V[2:,0]=(a[:,0]+a[:,1])/np.sqrt(2.)
        V[:-2,1]=(a[:,0]-a[:,1])/np.sqrt(2.)
        xi=(V[2:,0]**2).sum(axis=1)-mass/2
        assert np.max(abs(xi))<=1+1.e-12
        M+=(funcs[:,2:]-funcs[:,:-2])@xi
        left+=np.sum(V[0]**2)
        right+=np.sum(V[L]**2)
        V[0]=V[L]=0
    rem=(V**2).sum(axis=(1,2))
    assert abs(left+right+rem.sum()-m)<1.e-10
    lhs=funcs[:,0]*left+funcs[:,-1]*right+funcs@rem+lap@visits
    assert np.max(abs(lhs-m*funcs[:,1]-M))<1.e-9
    print(f'L={L}, W={W}, {m} coherent inputs, all potential identities verified')

def occupation(L,W):
    # Cycle followed in forward order. Sum all arrivals, including later wraps.
    H=np.array([[1.,1.],[1.,-1.]])/np.sqrt(2.)
    C=H*rng.choice([-1.,1.],size=(W,L-1,2,1))*rng.choice([-1.,1.],size=(W,L-1,1,2))
    # One injection from each missing channel in each row, on both ends.
    V=np.zeros((W,L+1,2,W))
    for j in range(W//2):
        V[2*j+1,1,0,j]=1
        V[(2*j+L-1)%W,L-1,1,W//2+j]=1
    counts=np.zeros((L-1,2))
    for n in range(5000):
        a=V[:,1:L]
        counts[:,0]+=(a[:,:,:,:W//2]**2).sum(axis=(0,2,3))
        counts[:,1]+=(a[:,:,:,W//2:]**2).sum(axis=(0,2,3))
        b=np.roll(C@a,1,axis=0)
        V.fill(0.)
        V[:,2:L,0]=b[:,:-1,0]
        V[:,1:L-1,1]=b[:,1:,1]
        if (V**2).sum()<1.e-15:
            break
    assert np.max(abs(counts.sum(axis=1)-W))<1.e-9
    print(f'L={L}, W={W}, all hot plus cold forward occupation sums verified')

if __name__=="__main__":
    geometry(2,5)
    geometry(3,3)
    for L in (5,8,11):
        potentials(L,256)
        occupation(L,12)
    print("Finite diagnostics only. No official verdict.")
