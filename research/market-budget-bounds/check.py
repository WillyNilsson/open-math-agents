"""Construct and check indivisible-good equilibria with exact rational prices.

Run with Python 3.10+. No third-party dependencies.
Bundles use bit masks; bit i is good i. The function count_equilibrium
accepts a full preference table for A, where larger numbers are preferred.
"""
from fractions import Fraction as Q
from itertools import product
from math import lcm, prod
from pathlib import Path
import json


def count_equilibrium(values_a, relevant, count_utility, budget_a, budget_b):
    """Return (A's bundle mask, price list) under the counting theorem.

    relevant is B's bit mask D; count_utility[k] is f(k). At an odd,
    equal-budget middle jump this universal construction returns None.
    """
    a, b = Q(budget_a), Q(budget_b)
    m = len(values_a).bit_length() - 1
    full = (1 << m) - 1
    d = relevant.bit_count()
    if len(values_a) != full + 1 or not 0 <= relevant <= full:
        raise ValueError('invalid bundle table or relevant mask')
    if min(a, b) <= 0 or len(count_utility) != d+1:
        raise ValueError('expected positive budgets and one value for every count')
    if not d:
        return full, [Q(0)]*m
    scale = Q(d+1)/(a+b)
    a_scaled, b_scaled = a*scale, b*scale
    if a_scaled.denominator > 1:
        quota = int(a_scaled)
        a_price = b_price = 1/scale
    elif a != b:
        rich = max(a_scaled,b_scaled)
        quota = int(a_scaled) - (a > b)
        premium = rich/(rich-1)/scale
        a_price, b_price = (premium,1/scale) if a>b else (1/scale,premium)
    else:
        k = d//2
        if count_utility[k] != count_utility[k+1]:
            return None
        quota = k+1
        a_price = b_price = a/quota
    candidates = (s for s in range(full+1) if (s|relevant)==full
                  and (s&relevant).bit_count()==quota)
    chosen = max(candidates,key=values_a.__getitem__)
    prices = [Q(0) if not (relevant>>i)&1 else a_price if (chosen>>i)&1 else b_price
              for i in range(m)]
    return chosen, prices


def check_ce(values_a, values_b, a, b, allocation):
    chosen, prices = allocation
    full = (1<<len(prices))-1
    scale = lcm(*(Q(v).denominator for v in [*prices,a,b]))
    p = [int(scale*Q(v)) for v in prices]
    assert min(p,default=0)>=0
    costs = [0]*(full+1)
    for s in range(1,full+1):
        bit=s&-s
        costs[s]=costs[s^bit]+p[bit.bit_length()-1]
    for u,own,budget in [(values_a,chosen,a),(values_b,full^chosen,b)]:
        limit=scale*Q(budget)
        assert costs[own]<=limit
        assert all(u[s]<=u[own] or costs[s]>limit for s in range(full+1))


def bivalued(n,leveled=False):
    low=(1<<n)-1
    a_vals=[]; b_vals=[]
    for s in range(1<<(n+2)):
        l=(s&low).bit_count(); h=(s>>n).bit_count()
        if leveled:
            a_val=10*(h+l)+({0:1,1:0,2:2}[h] if l+h==3 else 0)
        elif h==2 and l>0: a_val=3
        elif l==n: a_val=2
        elif h==2: a_val=1
        else: a_val=0
        a_vals.append(a_val); b_vals.append(l+(n-1)*h)
    return a_vals,b_vals


def bivalued_prices(n,a,b):
    a,b=Q(a),Q(b)
    if a<b:
        heavy=(a+b)/2
        return 1,[a]+[(b-heavy)/(n-1)]*(n-1)+[heavy/2]*2
    if a*(n-1)<b*n:
        return (1<<n)-1,[a/n]*n+[b/2]*2
    if a*(n-1)>(2*n-3)*b:
        standard=b/(n-1)
        return (3<<n)|1,[standard]*n+[(a-standard)/2]*2
    return None


def coverage(r,d):
    groups=[((1<<d)-1)<<(i*d) for i in range(r)]
    a_vals=[]; b_vals=[]
    for s in range(1<<(r*d)):
        counts=[(s&g).bit_count() for g in groups]
        a_vals.append(d**r-prod(d-k for k in counts))
        b_vals.append(sum(k>0 for k in counts))
    return a_vals,b_vals


def coverage_prices(r,d,a,b):
    a,b=Q(a),Q(b)
    if b>(r-1)*a:
        chosen=[i%d!=0 for i in range(r*d)]
        prices=[a/(r*(d-1)) if take else b/r for take in chosen]
    elif a>(d-1)*b:
        chosen=[i<d for i in range(r*d)]
        prices=[a/d if take else b/((r-1)*d) for take in chosen]
    else:
        return None
    return sum(1<<i for i,take in enumerate(chosen) if take),prices


def check_impossibility():
    encoded=json.loads(Path(__file__).with_name('impossibility.json').read_text())
    total=0
    for doc in encoded:
        a,b=doc['budgets']; name=doc['profile']; n=doc['n']
        if name=='coverage': u,v=coverage(2,3)
        elif name in ('bivalued','leveled'): u,v=bivalued(n,name=='leveled')
        else: raise ValueError('unknown instance')
        full=len(u)-1; m=full.bit_length()
        assert len(doc['rows'])==full+1
        for own,cert in enumerate(doc['rows']):
            coeff=[0]*m; rhs=0; strict=False
            for tag,multiplicity in cert:
                assert isinstance(multiplicity,int) and multiplicity>0
                if tag=='ownA': s,sign,budget=own,1,a
                elif tag=='ownB': s,sign,budget=own^full,1,b
                else:
                    s=int(tag[1:]); assert 0<=s<=full
                    if tag[0]=='A': assert u[s]>u[own];budget=a
                    else: assert tag[0]=='B' and v[s]>v[own^full];budget=b
                    sign=-1;strict=True
                rhs+=multiplicity*sign*budget
                for i in range(m):coeff[i]+=multiplicity*sign*((s>>i)&1)
            # Any supporting nonnegative p would satisfy 0 <= coeff*p < rhs <= 0.
            assert strict and min(coeff)>=0 and rhs<=0
            total+=1
    return len(encoded),total


def main():
    construction_checks=0; outside_guarantee=0
    for m in range(1,8):
        full=(1<<m)-1
        table=[(s&3==3)*13+(s&12==12)*11+(s&43).bit_count()*2
               +(s&85!=0)*7+(s&102!=0)*3 for s in range(full+1)]
        for d in range(m+1):
            relevant=(1<<d)-1
            for cap in sorted({0,d//2,d}):
                f=[min(i,cap) for i in range(d+1)]
                other=[f[(s&relevant).bit_count()] for s in range(full+1)]
                for a,b in product(range(1,9),repeat=2):
                    result=count_equilibrium(table,relevant,f,a,b)
                    if result is None:
                        assert a==b and d%2 and f[d//2]<f[d//2+1]
                        outside_guarantee+=1
                    else:
                        check_ce(table,other,a,b,result);construction_checks+=1
    for n in range(3,8):
        vals=bivalued(n)
        for a,b in product(range(1,10),repeat=2):
            result=bivalued_prices(n,a,b)
            if result is not None:
                check_ce(*vals,a,b,result);construction_checks+=1
            else:assert n*b<=a*(n-1)<=(2*n-3)*b
    for r,d in [(2,2),(2,3),(3,2),(3,3),(2,4)]:
        vals=coverage(r,d)
        for a,b in product(range(1,8),repeat=2):
            result=coverage_prices(r,d,a,b)
            if result is not None:
                check_ce(*vals,a,b,result);construction_checks+=1
            else:assert b<=(r-1)*a and a<=(d-1)*b
    instances,partitions=check_impossibility()
    print(f'{construction_checks} supported divisions checked against all bundles.')
    print(f'{outside_guarantee} equal-budget cases identified outside the universal guarantee.')
    print(f'{instances} sample impossibility certificates cover all {partitions} partitions.')

if __name__=='__main__':main()
