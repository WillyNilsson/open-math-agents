"""Exact critical shares for six individually priced goods (Python standard library)."""
from fractions import Fraction
from itertools import combinations, combinations_with_replacement, product
from math import gcd


def determinant(matrix):
    """Fraction-free elimination with exact divisions (Bareiss)."""
    a=[list(row) for row in matrix]
    n=len(a); sign=1; previous=1
    for k in range(n-1):
        pivot=next((r for r in range(k,n) if a[r][k]),None)
        if pivot is None:return 0
        if pivot!=k:
            a[k],a[pivot]=a[pivot],a[k];sign=-sign
        value=a[k][k]
        for row in range(k+1,n):
            for col in range(k+1,n):
                a[row][col]=(value*a[row][col]-a[row][k]*a[k][col])//previous
        previous=value
    return sign*a[-1][-1]


def rank(matrix):
    basis={}
    for row in matrix:
        r=list(row)
        for j in range(len(r)):
            if not r[j]: continue
            if j not in basis:
                basis[j]=r
                break
            v=basis[j]; pivot=r[j]
            r=[v[j]*a-pivot*b for a,b in zip(r,v)]
            g=gcd(*r)
            if g:r=[a//g for a in r]
    return len(basis)


def critical_shares(bound):
    shares=set()
    for k in range(1,6):
        # Within the owned and unowned goods independently, permutation does
        # not affect either rank or the budget share.
        left=combinations_with_replacement(range(bound+1),k)
        for u in left:
            for v in combinations_with_replacement(range(bound+1),6-k):
                price=u+v
                if gcd(*price)!=1:continue
                signed=tuple(-x for x in u)+v
                active=[]
                for bits in ALL_SIX_ROWS:
                    if sum(a*b for a,b in zip(bits,signed))==0:
                        active.append(bits)
                if len(active)>=5 and rank(active)==5:
                    shares.add(Fraction(sum(u),sum(price)))
    return sorted(shares)

ALL_SIX_ROWS=list(product(range(2),repeat=6))[1:]
if __name__=='__main__':
    rows=list(product(range(2),repeat=5))[1:]
    # Repeated or zero rows have determinant zero; permuting rows affects sign only.
    bound=max(abs(determinant(a)) for a in combinations(rows,5))
    assert bound==5
    shares=critical_shares(bound)
    half=Fraction(1,2)
    lower=max(s for s in shares if s<half)
    upper=min(s for s in shares if s>half)
    assert (lower,upper)==(Fraction(8,17),Fraction(9,17))
    print('Maximum absolute 5 by 5 binary determinant:',bound)
    print('Distinct arrangement shares:',len(shares))
    print('Nearest shares strictly below and above one half:',lower,upper)
