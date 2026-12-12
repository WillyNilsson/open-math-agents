"""Exact finite checks of the type and label arguments. Standard library only."""
from fractions import Fraction as F
from collections import Counter
from itertools import combinations, permutations
from math import comb

def roundlaw(v):
    frac=[i for i,x in enumerate(v) if 0<x<1]
    if not frac:
        return {v:F(1)}
    i,j=frac[:2]
    l=max(0,v[i]+v[j]-1)
    r=min(1,v[i]+v[j])
    out=Counter()
    for x,p in [(l,(r-v[i])/(r-l)),(r,(v[i]-l)/(r-l))]:
        a=list(v)
        a[i],a[j]=x,v[i]+v[j]-x
        for w,z in roundlaw(tuple(a)).items():
            out[w]+=p*z
    return out

v=tuple(F(a,10) for a in [9,1,7,5,4,4])
law=roundlaw(v)
assert sum(law.values())==1 and all(sum(k)==3 for k in law)
for i in range(len(v)):
    assert sum(k[i]*w for k,w in law.items())==v[i]
for i,j in combinations(range(len(v)),2):
    assert sum(k[i]*k[j]*w for k,w in law.items())<=v[i]*v[j]
print('Dependent rounding passed for',len(law),'fixed-count determinants')
# Populations 0,1,2,3, with mean 2. Check type formula for each pair.
types=(0,1,2,3,3,3)
K=len(types)
p=[F(types.count(t),K) for t in range(4)]
samples=set(permutations(types))
assert all(sum(s)==2*K for s in samples)
for i,j in combinations(range(K),2):
    m=Counter((s[i],s[j]) for s in samples)
    for a in range(4):
        for b in range(4):
            assert F(m[a,b],len(samples))==p[a]*p[b]+(p[a]*p[b]-(a==b)*p[a])/(K-1)
print('All',comb(K,2)*16,'ordered type probabilities passed for',len(samples),'assignments')
# Encode label words by distinct one-electron orbital occupations.
def code(t):
    return sum(1<<(2*j+((t>>(j//3))&1)) for j in range(18))
assert min((code(a)^code(b)).bit_count()//2 for a,b in combinations(range(64),2))==3
print('All',comb(64,2),'label pairs require at least three orbital substitutions')
# Hartree identity at both branch weights, signed deviations on a finite grid.
D=lambda u:sum(a*b*F(1,1+abs(i-j)) for i,a in enumerate(u) for j,b in enumerate(u))/2
for t in range(5,101):
    l=F(1,t)
    a=[1+l,1-l,1,1]
    b=[(1-(1-l)*x)/l for x in a]
    assert (1-l)*D(a)+l*D(b)-D([1]*4)==(1-l)/l*D([x-1 for x in a])
print('96 exact Hartree mixture identities passed')
print('These tests do not check the continuum trial or the thermodynamic limit.')
