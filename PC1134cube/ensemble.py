"""Finite samples of the return effect. No fitted or selected realizations."""
import numpy as np
import verify as v

v.rng=np.random.default_rng(132645)
print('   L    n    first mean    complete mean    complete SD    twirled mean')
for L,M in [(8,64),(16,32),(24,24),(32,16),(48,12),(64,8)]:
    rows=[]
    for i in range(M):
        A,G,Q,T0,_=v.cut_sample(L)
        T=v.transmission(A,G,Q,T0,v.seam(len(A)))
        Y=v.fresh(A,G,Q,T0)
        rows.append(np.array([T0,T,Y])*(2/L))
    u=np.array(rows)
    print(f'{L:4} {M:4}   {u[:,0].mean():11.6f}    {u[:,1].mean():13.6f}    {u[:,1].std(ddof=1):11.6f}    {u[:,2].mean():12.6f}',flush=True)
