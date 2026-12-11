#!/usr/bin/env python3
"""Exact arithmetic audit of the finite components of the candidate PC-6135 proof.
Not an official challenge checker, formal proof of the analytic steps, or novelty check.
"""
from fractions import Fraction as F
from itertools import product, permutations, combinations
from collections import defaultdict, Counter


def det(A):
    return sum((1 if sum(p[i]>p[j] for i in range(3) for j in range(i+1,3))%2==0 else -1)
               * A[0][p[0]]*A[1][p[1]]*A[2][p[2]] for p in permutations(range(3)))


def adj(A):
    # Transpose of the cofactor matrix.
    return [[(-1)**(i+j)*(A[[k for k in range(3) if k!=j][0]][[k for k in range(3) if k!=i][0]]
                          *A[[k for k in range(3) if k!=j][1]][[k for k in range(3) if k!=i][1]]
                          -A[[k for k in range(3) if k!=j][0]][[k for k in range(3) if k!=i][1]]
                          *A[[k for k in range(3) if k!=j][1]][[k for k in range(3) if k!=i][0]])
             for j in range(3)] for i in range(3)]


def dot(x,y):
    return sum(a*b for a,b in zip(x,y))


def sub(x,y):
    return tuple(a-b for a,b in zip(x,y))


def norm2(x):
    return dot(x,x)


def gram(B):
    return [[dot(x,y) for y in B] for x in B]


def main():
    a,b=F(999,1000),F(1001,1000)
    chord=(a*a-(b-a)**2)/(b*b)
    assert chord==F(997997,1002001) and chord>F(996,1000)
    assert 1-chord/2<F(502,1000)
    print('PASS: neighbor-direction squared chord lower bound',chord)
    stats=defaultdict(Counter)
    for p,q,r in product((-1,0,1),repeat=3):
        G=[[2,p,q],[p,2,r],[q,r,2]]
        d=det(G)
        assert d==8-2*(p*p+q*q+r*r)+2*p*q*r
        if d<=0: continue
        J=adj(G)
        assert all(sum(G[i][k]*J[k][j] for k in range(3))==(d if i==j else 0)
                   for i in range(3) for j in range(3))
        n=sum(sum(k[i]*J[i][j]*k[j] for i in range(3) for j in range(3))==2*d
              for k in product(range(-2,3),repeat=3))
        stats[d][n]+=1
    assert {d:set(c) for d,c in stats.items()}=={8:{6},6:{8},4:{12}}
    print('PASS: all positive definite Gram cases:',dict(sorted(stats.items())))
    A=[(1,-1,0),(0,1,-1),(-1,-1,0)]
    B=[(1,1,0),(1,0,1),(0,1,1)]
    assert det(A) in (-2,2) and det(B) in (-2,2)
    assert gram(A)==[[2,-1,0],[-1,2,-1],[0,-1,2]]
    assert gram(B)==[[2,1,1],[1,2,1],[1,1,2]]
    roots=sorted(z for z in product(range(-1,2),repeat=3) if norm2(z)==2)
    assert len(roots)==12
    assert set(F(norm2(sub(x,y)),2) for x,y in combinations(roots,2))=={1,2,3,4}
    for v in roots:
        common=[w for w in roots if norm2(sub(v,w))==2]
        assert len(common)==4
        # All directions admit a pair of shared neighbors generating the lattice with -v.
        triples=[(tuple(-i for i in v),sub(w,v),sub(u,v)) for w,u in combinations(common,2)]
        assert any(abs(det(T))==2 for T in triples)
    assert abs(det([(-1,-1,0),(0,-1,1),(-1,0,1)]))==2
    print('PASS: FCC root star, basis and adjacent-star propagation for all 12 directions')
    shells=Counter(F(norm2(z),2) for z in product(range(-4,5),repeat=3)
                   if z!=(0,0,0) and sum(z)%2==0 and norm2(z)<=14)
    assert [shells[n] for n in range(1,8)]==[12,6,24,12,24,8,48]
    print('PASS: FCC shell counts (squared radii 1..7):', [shells[n] for n in range(1,8)])
    assert F(1,2)<a*a
    assert F(9,4)**2>5 and F(12,5)**2<6
    assert F(21,10)**2>4 and F(21,10)**2<5
    assert F(9,4)**2<6
    assert 3*F(1,2)**2+1-2*F(1,2)<=1
    assert F(3,4)<a*a
    K=F(343)+64*(F(24,3*3**3)+F(2,5*3**5))
    assert K<363 and 800-2*K>1 and 800-K>1
    print('PASS: exact cell-packing interaction bound K <', K, '< 363')
    # For 0<=t<=1/2: 3 t^2 <= (3/2)t <=2t, so 3t^2+1-2t<=1.
    # For path coefficient estimate: (3 sqrt(6)/2)^2=13.5 <16.
    assert F(27,2)<16
    print('PASS: covering and propagation radius constants')
    print('All exact finite arithmetic checks passed.')
    print('Not checked: external Tammes theorem, analytic proof, quantifier elimination for delta_j, or novelty.')

if __name__=='__main__': main()
