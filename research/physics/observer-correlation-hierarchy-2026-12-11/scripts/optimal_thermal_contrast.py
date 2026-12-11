"""Direct spin enumeration of the optimum-attaining thermal word."""
import numpy as np
from math import tanh
from pathlib import Path
import json
checks=0;err=0.
for n in (4,6,8,10,12,14):
    z=1-2*((np.arange(2**n)[:,None]>>np.arange(n)[None,:])&1)
    y=z*np.roll(z,-1,axis=1)
    for beta in (0.,.1,.4,1.,2.,4.,-1.):
        probs=[];ys=[]
        for sign in (1,-1):
            yy=y.copy();yy[:,-1]*=sign
            E=yy.sum(1);p=np.exp(-beta*E-np.max(-beta*E));p/=p.sum()
            ys.append(yy);probs.append(p)
        for m in range(0,n+1,2):
            selected=list(range(0,m,2))
            touched=sorted({e for v in selected for e in (v,(v-1)%n)})
            assert len(touched)==m
            means=[np.dot(p,np.prod(yy[:,touched],axis=1)) for yy,p in zip(ys,probs)]
            u=abs(tanh(beta))
            expected=2*u**(n-m)*(1-u**(2*m))/(1-u**(2*n))
            delta=abs(means[0]-means[1]);err=max(err,abs(delta-expected))
            assert abs(delta-expected)<1e-10
            checks+=1
out=Path("evidence");out.mkdir(exist_ok=True)
report={"checks":checks,"maximum_absolute_error":float(err),"notice":"Floating-point diagnostics of the matching written optimum."}
(out/"optimal-thermal-contrast.json").write_text(json.dumps(report,indent=2)+"\n")
print(json.dumps(report,indent=2))
