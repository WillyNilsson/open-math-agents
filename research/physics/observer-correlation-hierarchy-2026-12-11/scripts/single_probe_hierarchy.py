"""Direct physical block and word diagnostics for the isospectral hierarchy."""
import numpy as np
from pathlib import Path
from math import pi
import json
rng=np.random.default_rng(20261211)
X=np.array([[0,1],[1,0]],complex);Z=np.diag([1,-1]).astype(complex);I=np.eye(2)
def blocks(m,model):
    theta=pi*(2*np.arange(m)+model)/m;x=(1+np.cos(theta))/2
    H=np.array([s*np.sqrt(t)*Z+np.sqrt(1-t)*X for t in x for s in [-1,1]])
    assert np.max(abs(H@H-I))<1e-12
    return H,x
def A_t(H,t):
    U=np.cos(t)*I+1j*np.sin(t)*H
    return U@Z@U.conj().transpose(0,2,1)
def rho(H,b):
    return (np.cosh(b)*I-np.sinh(b)*H)/(2*np.cosh(b))
def value(H,times,beta):
    P=np.broadcast_to(I,H.shape).copy()
    for t in times:P=P@A_t(H,t)
    return np.trace(rho(H,beta)@P,axis1=1,axis2=2).mean()
rows=[];checks=0
for m in [1,2,3,4,5,8,11,16]:
    H,x=blocks(m,0);G,y=blocks(m,1)
    assert np.max(abs(np.linalg.eigvalsh(H)-np.linalg.eigvalsh(G)))<1e-12
    for r in range(m):
        assert abs(np.mean(x**r)-np.mean(y**r))<1e-12
    err=0.
    for _ in range(80):
        l=int(rng.integers(0,2*m))
        times=rng.uniform(-5,5,l)
        for beta in [0,.5,1.3,-.6,4.]:
            a,b=value(H,times,beta),value(G,times,beta)
            err=max(err,abs(a-b));assert abs(a-b)<1e-10
            checks+=1
    W0=np.linalg.matrix_power(A_t(H,pi/2)@Z,m)
    W1=np.linalg.matrix_power(A_t(G,pi/2)@Z,m)
    assert np.max(abs(W0-I))<1e-10 and np.max(abs(W1+I))<1e-10
    rows.append({"m":m,"dimension":4*m,"first_order":2*m,"largest_lower_word_difference":float(err),"witness_contrast":2})
out=Path("evidence");out.mkdir(exist_ok=True)
report={"cases":rows,"thermal_word_comparisons":checks,"notice":"Numerical physical checks; the exact theorem is analytic."}
(out/"single-probe-hierarchy.json").write_text(json.dumps(report,indent=2)+"\n")
print(json.dumps(report,indent=2))
