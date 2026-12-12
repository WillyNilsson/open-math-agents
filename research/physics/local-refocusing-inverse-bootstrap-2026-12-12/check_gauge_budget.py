"""Finite diagnostics for the residue-diagonal Ky Fan budget."""
from itertools import product
import math,json
from pathlib import Path
import numpy as np
rng=np.random.default_rng(20261212)

def counts(L):
    n=2**(L-1);d=np.zeros(n,dtype=np.int64);d[0]=1
    for j in range(L-1):d=d+np.roll(d,2**j)+np.roll(d,2**(j+1))
    return np.repeat(d,2)

def budget(t,a,k,angles):
    ix=np.argsort(angles)[::-1];res=0.;left=k
    for j in ix:
        m=min(left,a*int(t[j]));res+=m*2*math.sin(angles[j]/2);left-=m
        if left<=0:break
    return res

def run():
    rows=[];checks=0
    for L in range(1,13):
        M=2**L;t=counts(L);assert len(t)==M and min(t)==1 and t[-1]==1 and t.sum()==2*3**(L-1)
        if L<=8:
            empirical=np.zeros(M,dtype=np.int64)
            for x in product(range(3),repeat=L):
                if x[0]<2:empirical[sum(2**j*v for j,v in enumerate(x))%M]+=1
            assert np.array_equal(empirical,t)
        local=0.;uniform=np.full(M,2*math.pi/(3*M));rare=np.zeros(M);rare[-1]=2*math.pi/3
        for a in (2,3,7):
            for k in sorted(set([1,a,M,2*3**L,a*M,a*int(t.sum())])):
                target=min(a*math.sqrt(3),k*2*math.sin(math.pi/(3*M)))
                best=min(budget(t,a,k,uniform),budget(t,a,k,rare));assert abs(best-target)<1e-10*max(1,target)
                local=max(local,abs(best-target));checks+=1
                for _ in range(4):
                    angles=rng.dirichlet(np.ones(M))*2*math.pi/3
                    assert budget(t,a,k,angles)>=target-1e-10*max(1,target)
                    checks+=1
        rows.append({'L':L,'M':M,'total_matching_edges':int(t.sum()),'min_multiplicity':int(min(t)),'max_multiplicity':int(max(t)),'endpoint_error':local})
    report={'sizes':rows,'checks':checks,'scope':'Exact integer multiplicities, numerical spectral budget endpoints and random allocations; not a proof of all gauges.'}
    Path(__file__).with_name('gauge_budget_checks.json').write_text(json.dumps(report,indent=2)+'\n');print(checks,'checks; largest endpoint error',max(r['endpoint_error'] for r in rows))
if __name__=='__main__':run()
