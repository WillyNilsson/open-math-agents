"""Exact endpoint phase tests and independent arbitrary-time trace diagnostics."""
import numpy as np
from itertools import product,combinations
from math import pi,tanh
from pathlib import Path
import json
rng=np.random.default_rng(20261211)
def configs(n):
    return 1-2*((np.arange(2**n)[:,None]>>np.arange(n)[None,:])&1)
def model(n,edges,weights,signs):
    z=configs(n)
    energies=sum(w*s*z[:,a]*z[:,b] for (a,b),w,s in zip(edges,weights,signs))
    return energies
def trace_word(E,word,beta=0):
    idx=np.arange(len(E));x=idx.copy();phase=np.ones(len(E),complex)
    for v,t in reversed(word):
        y=x^(1<<v)
        phase*=np.exp(1j*t*(E[y]-E[x]));x=y
    p=np.exp(-beta*(E-E.min() if beta>=0 else E-E.max()));p/=p.sum()
    return np.sum(p*phase*(x==idx))
def full_matrix(E,word,beta=0):
    d=len(E);M=np.eye(d,dtype=complex)
    for v,t in word:
        X=np.zeros((d,d),complex);j=np.arange(d);i=j^(1<<v)
        X[i,j]=np.exp(1j*t*(E[i]-E[j]));M=M@X
    p=np.exp(-beta*(E-E.min()));p/=p.sum()
    return p@np.diag(M)
rows=[];exhaust=0;randomchecks=0;fullchecks=0
for n in [4,6,8,10,12]:
    edges=[(j,(j+1)%n) for j in range(n)]
    E=model(n,edges,np.ones(n),np.ones(n))
    F=model(n,edges,np.ones(n),np.r_[np.ones(n-1),-1])
    if n==4:
        alphabet=list(product(range(n),[0.,pi/4]))
        for m in range(n):
            for w in product(alphabet,repeat=m):
                assert abs(trace_word(E,w)-trace_word(F,w))<1e-10
                exhaust+=1
                if m<3:
                    assert abs(trace_word(E,w)-full_matrix(E,w))<1e-10
                    fullchecks+=1
    for _ in range(120):
        m=int(rng.integers(0,n))
        # Sample nontrivial even-flip words as well as unconstrained words.
        if _%2==0:
            sites=list(rng.integers(0,n,size=m//2))*2;rng.shuffle(sites);m=len(sites)
        else:sites=list(rng.integers(0,n,size=m))
        w=list(zip(sites,rng.uniform(-7,7,m)))
        assert abs(trace_word(E,w)-trace_word(F,w))<1e-9
        for beta in [.1,.4,1.,2.,-1.]:
            val=abs(trace_word(E,w,beta)-trace_word(F,w,beta))
            bound=2*abs(tanh(beta))**(n-m)
            assert val<=bound+1e-9
            randomchecks+=1
    witness=[a for v in range(0,n,2) for a in [(v,pi/4),(v,0.)]]
    for beta in [0,.5,1.,2.,4.,-1.]:
        a=trace_word(E,witness,beta);b=trace_word(F,witness,beta)
        assert abs(a-(-1)**(n//2))<1e-9
        assert abs(b+(-1)**(n//2))<1e-9
    rows.append({"n":n,"minimum_order":n,"witness_contrast":float(abs(a-b))})
# Test graphs with different shortest frustrated cycles, including a chord.
graphs=[(3,[(0,1),(1,2),(2,0)],0,[0,2],3),
        (5,[(0,1),(1,2),(2,3),(3,4),(4,0)],0,[0,2,4],5),
        (6,[(0,1),(1,2),(2,3),(3,0),(2,4),(4,5),(5,2)],0,[0,2],4),
        (5,[(0,1),(1,2),(2,3),(3,4),(4,0),(0,2)],3,[0,2,4],4)]
grows=[]
for n,edges,neg,S,ell in graphs:
    # Last graph uses negative edge (3,4); shortest frustrated cycle 0-2-3-4.
    if n==5 and len(edges)==6:S=[0,3]
    J=np.linspace(.7,1.3,len(edges));s=np.ones(len(edges));s[neg]=-1
    E=model(n,edges,J,np.ones(len(edges)));F=model(n,edges,J,s)
    order=2*((ell+1)//2)
    assert 2*len(S)==order
    for _ in range(100):
        m=int(rng.integers(0,order))
        sites=list(rng.integers(0,n,size=m//2))*2;rng.shuffle(sites)
        w=list(zip(sites,rng.uniform(-2,2,len(sites))))
        assert abs(trace_word(E,w)-trace_word(F,w))<1e-9
    w=[a for v in S for a in [(v,.07),(v,0.)]]
    diff=abs(trace_word(E,w)-trace_word(F,w))
    assert diff>1e-8
    grows.append({"vertices":n,"frustration_girth":ell,"first_order":order,"small_time_contrast":float(diff)})
out=Path("evidence");out.mkdir(exist_ok=True)
report={"rings":rows,"exhaustive_short_words":exhaust,"thermal_word_comparisons":randomchecks,"full_matrix_checks":fullchecks,"graph_cases":grows,"notice":"Numerical diagnostics; proofs are analytic."}
(out/"correlation-hierarchy.json").write_text(json.dumps(report,indent=2)+"\n")
print(json.dumps(report,indent=2))
