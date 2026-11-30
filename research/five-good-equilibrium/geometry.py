from itertools import combinations, permutations, product
from pathlib import Path
import numpy as np

N=5
eye=np.eye(N, dtype=np.int64)
facets=[eye[0],*(eye[j]-eye[j-1] for j in range(1,N))]
perms4=[(p,(-1)**sum(p[i]>p[j] for i in range(4) for j in range(i+1,4))) for p in permutations(range(4))]

def cross4(rows):
    """Signed 4 by 4 minors computed in exact integer arithmetic."""
    out=np.zeros((len(rows),5),dtype=np.int64)
    for c in range(5):
        cols=[i for i in range(5) if i!=c]
        for p,sgn in perms4:
            out[:,c]+=((-1)**c)*sgn*rows[:,0,cols[p[0]]]*rows[:,1,cols[p[1]]]*rows[:,2,cols[p[2]]]*rows[:,3,cols[p[3]]]
    return out

def rays(planes,ordered=False):
    constraints=np.array(planes)
    quadruples=np.array(list(combinations(range(len(planes)),4)))
    raw=cross4(constraints[quadruples])
    uniform=raw[(raw.min(1)>=0)|(raw.max(1)<=0)]
    nonzero=uniform[np.any(uniform,axis=1)]
    nonzero=abs(nonzero)
    if ordered: nonzero=nonzero[(np.diff(nonzero,axis=1).min(1)>=0)]
    simplified=nonzero//np.gcd.reduce(nonzero,axis=1)[:,None]
    return np.unique(simplified,axis=0)

def fullorders():
    planes=[s for s in product([-1,0,1],repeat=N) if next((i for i in s if i),0)==1 and min(np.cumsum(s[::-1]))<0<max(np.cumsum(s[::-1]))]
    r=rays(facets+planes,ordered=True)
    chambers=[np.arange(len(r))]
    for plane in planes:
        dots=r@plane
        refined=[]
        for ch in chambers:
            for sign in [1,-1]:
                scores=sign*dots[ch]
                if max(scores)>0:refined.append(ch[scores>=0])
        chambers=refined
    return [tuple(r[ch].sum(axis=0).tolist()) for ch in chambers]

def alloc_rays(k):
    vec=np.array([int(i<k) for i in range(5)])
    constraints=list(eye)
    for bits in product(range(2),repeat=5):
        d=np.array(bits)-vec
        if min(d)<0<max(d):constraints.append(d)
    return rays(constraints)

if __name__=='__main__':
    orders=fullorders()
    print('orders',len(orders)); print('all-ray counts',[(k,len(alloc_rays(k))) for k in range(1,5)])
    with Path(__file__).with_name('geometry.txt').open('w') as f:
        print(len(orders),file=f)
        for w in orders: print(*w,file=f)
        for k in range(1,5):
            rs=alloc_rays(k); print(len(rs),file=f)
            for w in rs:print(*w,file=f)
