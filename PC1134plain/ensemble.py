"""Sample transmission in ordinary L by L by L conductors. Run from this directory."""
import numpy as np
import verify as v

v.rng=np.random.default_rng(3811704)
print('   L    n    first mean    complete mean    complete SD    fresh mean    eta mean')
for L,M in [(8,48),(16,36),(24,24),(32,16),(48,12),(64,8),(80,4),(96,3)]:
    rows=[]
    for i in range(M):
        A,G,Q,T0,_=v.cut_sample(L)
        T=v.transmission(A,G,Q,T0,v.seam(len(A)))
        Y=v.fresh(A,G,Q,T0)
        eta=np.sqrt((A**4).sum()/len(A))
        rows.append([2*T0/L,2*T/L,2*Y/L,eta])
    u=np.array(rows)
    print(f'{L:4} {M:4}   {u[:,0].mean():11.6f}    {u[:,1].mean():13.6f}    {u[:,1].std(ddof=1):11.6f}    {u[:,2].mean():10.6f}   {u[:,3].mean():.7f}',flush=True)
