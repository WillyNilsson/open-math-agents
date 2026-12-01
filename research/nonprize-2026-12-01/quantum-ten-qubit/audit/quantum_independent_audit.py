#!/usr/bin/env python3
"""Independent exact audit of the [[10,2,d>=4]] weight-five obstruction.

Uses Python's standard library. The geometric argument is in quantum_audit_note.md.
"""
from fractions import Fraction as Q
from itertools import combinations
from math import comb
import json

N, GROUP = 10, 256

def krawtchouk(i, j):
    return sum((-1)**r * 3**(i-r) * comb(j,r) * comb(N-j,i-r)
               for r in range(max(0,i-(N-j)), min(i,j)+1))


def transform(a, shadow=False):
    return [sum(Q(a[j] * krawtchouk(i,j) * ((-1)**j if shadow else 1),GROUP)
                for j in range(N+1)) for i in range(N+1)]


def rref(matrix):
    rows = [list(map(Q,r)) for r in matrix]
    pivot = 0
    pivots = []
    for col in range(len(rows[0])-1):
        found = next((i for i in range(pivot,len(rows)) if rows[i][col]),None)
        if found is None:
            continue
        rows[pivot],rows[found] = rows[found],rows[pivot]
        v = rows[pivot][col]
        rows[pivot] = [x/v for x in rows[pivot]]
        for i in range(len(rows)):
            if i != pivot and rows[i][col]:
                v = rows[i][col]
                rows[i] = [x-v*y for x,y in zip(rows[i],rows[pivot])]
        pivots.append(col)
        pivot += 1
    assert not any(all(v==0 for v in row[:-1]) and row[-1] for row in rows)
    return rows,pivots


def audit():
    # Identity coefficient check, without assuming the candidate spectrum.
    e = lambda i,j: Q(int(i==j))
    b = [[Q(krawtchouk(i,j),GROUP) for j in range(11)] for i in range(4)]
    t = [[Q((-1)**j*krawtchouk(i,j),GROUP) for j in range(11)] for i in range(2)]
    coefficients = [0,2,4,4,2,1,0,0,0,0,0]
    left = [8*e(0,j)-coefficients[j]-8*t[0][j]-4*t[1][j] for j in range(11)]
    multipliers = [-28,-12,-4,-1]
    right = [sum(multipliers[i]*(b[i][j]-e(i,j)) for i in range(4)) for j in range(11)]
    assert left == right

    # Independently solve the forced spectrum from B0..3 and T0..1.
    prefix = [1,0,0,0,0,8]
    system = []
    for shadow, indices in [(False,range(4)),(True,range(2))]:
        for i in indices:
            row = [Q(krawtchouk(i,j)*((-1)**j if shadow else 1),GROUP) for j in range(11)]
            target = int(not shadow and i==0)
            system.append(row[6:] + [Q(target)-sum(row[j]*prefix[j] for j in range(6))])
    reduced,pivots = rref(system)
    assert pivots == [0,1,2,3,4]
    spectrum = list(map(Q,prefix)) + [reduced[i][-1] for i in range(5)]
    assert spectrum == [1,0,0,0,0,8,50,80,55,40,22]
    dual,shadow = transform(spectrum),transform(spectrum,True)
    assert dual[:4] == [1,0,0,0]
    assert shadow[:3] == [0,0,5]
    assert sum(spectrum)==256 and sum(dual)==sum(shadow)==4096
    assert all(v.denominator==1 and v>=0 for v in spectrum+dual+shadow)

    # The final small binary-vector obstruction.
    weight_four = [v for v in range(1,32) if v.bit_count()==4]
    assert len(weight_four)==5
    assert all((u^v).bit_count()==2 for u,v in combinations(weight_four,2))
    return {'identity_coefficients_checked':11,'linear_system_rank':len(pivots),
            'A':list(map(int,spectrum)),'B':list(map(int,dual)),'T':list(map(int,shadow)),
            'shadow_size':int(sum(shadow)), 'shadow_weight_two':int(shadow[2]),
            'distinct_weight_four_pair_xors_checked':10,
            'arithmetic':'exact fractions, Python standard library',
            'geometric_argument':'independently reviewed; see quantum_audit_note.md'}

if __name__=='__main__':
    print(json.dumps(audit(),indent=2))
