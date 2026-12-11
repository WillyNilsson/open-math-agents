#!/usr/bin/env python3
"""Exact certificates for the local FCC-star coercivity and weighted-cell identities.

Standard library only. This certifies the finite identities used in the written
argument. It does not certify topology recognition, global compactness, the full
analytic perturbation theorem, or novel scientific priority.
"""
from fractions import Fraction as F
from itertools import product, combinations
import json
from pathlib import Path


def transpose(a):
    return [list(row) for row in zip(*a)]


def mm(a,b):
    bt=transpose(b)
    return [[sum(x*y for x,y in zip(row,col)) for col in bt] for row in a]


def mv(a,v):
    return [sum(x*y for x,y in zip(row,v)) for row in a]


def add(*terms):
    return [[sum(scale*a[i][j] for scale,a in terms) for j in range(len(terms[0][1][0]))] for i in range(len(terms[0][1]))]


def rank(a):
    a=[[F(x) for x in row] for row in a]
    nr,nc=len(a),len(a[0]); pivot=0
    for col in range(nc):
        selected=next((k for k in range(pivot,nr) if a[k][col]),None)
        if selected is None: continue
        a[pivot],a[selected]=a[selected],a[pivot]
        v=a[pivot][col]
        a[pivot]=[x/v for x in a[pivot]]
        for k in range(pivot+1,nr):
            v=a[k][col]
            if v:
                a[k]=[x-v*y for x,y in zip(a[k],a[pivot])]
        pivot+=1
        if pivot==nr:break
    return pivot


def norm2(v):return sum(x*x for x in v)


roots=[p for p in product(range(-1,2),repeat=3) if norm2(p)==2]
points=[(0,0,0)]+roots
assert len(points)==13
assert [sum(p[k] for p in points) for k in range(3)]==[0,0,0]
assert [[sum(p[a]*p[b] for p in points) for b in range(3)] for a in range(3)]==[[8,0,0],[0,8,0],[0,0,8]]

R=[];shells=[]
for i,j in combinations(range(13),2):
    d=[points[i][k]-points[j][k] for k in range(3)]
    row=[0]*39
    for k in range(3):row[3*i+k]=d[k];row[3*j+k]=-d[k]
    R.append(row);shells.append(norm2(d))
assert len(R)==78 and set(shells)=={2,4,6,8}

# C parametrizes every centered displacement: u_0 = -sum_{i=1}^{12}u_i.
C=[[0]*36 for _ in range(39)]
for i in range(1,13):
    for k in range(3):
        C[3*i+k][3*(i-1)+k]=1
        C[k][3*(i-1)+k]=-1

# S encodes p_i dot u_i, and M encodes all entries of P^T U.
S=[[0]*39 for _ in range(13)]
M=[[0]*39 for _ in range(9)]
for i,p in enumerate(points):
    for k in range(3):S[i][3*i+k]=p[k]
    for a in range(3):
        for b in range(3):M[3*a+b][3*i+b]=p[a]
SC=mm(S,C);MC=mm(M,C);RC=mm(R,C)
trace=[[sum(row[j] for row in SC) for j in range(36)]]
KMC=[MC[3*b+a] for a in range(3) for b in range(3)]
lhs=mm(transpose(RC),RC)
rhs=add((13,mm(transpose(SC),SC)),(1,mm(transpose(trace),trace)),(8,mm(transpose(C),C)),(1,mm(transpose(MC),KMC)))
assert lhs==rhs

ranks={str(allowed):rank([r for r,k in zip(R,shells) if k in allowed]) for allowed in [(2,),(2,4),(2,4,6,8)]}
assert list(ranks.values())==[32,33,33]

# A non-rigid nearest-neighbor infinitesimal mode. It is also a gap eigenvector
# for the complete graph, and therefore proves the sharp nonzero gap is 8.
mode=[]
for x,y,z in points:
    if z==0: u=(x,-y,0)
    elif y==0:u=(-x,0,z)
    else:u=(0,y,-z)
    mode.extend(u)
assert any(mode)
assert mv([r for r,k in zip(R,shells) if k==2],mode)==[0]*36
assert mv(mm(transpose(R),R),mode)==[8*x for x in mode]
assert mv(M,mode)==[0]*9
assert [sum(mode[3*i+k] for i in range(13)) for k in range(3)]==[0,0,0]

# Uniform barrier coefficient bounds when |t-sqrt(k)| <= 1/200.
coeff={
2:F(77,200)**2*F(119,200)**2*F(39,40)**2*F(79,40)**2*F(119,40)**2,
3:F(137,200)**2*F(69,200)**2*F(39,40)**4*F(79,40)**2,
4:F(197,200)**2*F(19,200)**2*F(39,40)**4*F(79,40)**2,
}
assert F(801,40000)<F(1,40)
assert all(c>F(1,40) for c in coeff.values())
assert F(797,200)>F(15,4)
assert F(1,40)*F(15,4)**2==F(45,128)>F(1,3)

# Weighted13-cell: beta for rim squared distances in unscaled coordinates.
beta={2:F(1,8),4:F(1,4),6:F(1,2),8:F(1)}
weights={k:F(0) for k in beta}
weights[2]=F(12,4)
for i,j in combinations(range(12),2):
    weights[norm2(tuple(roots[i][k]-roots[j][k] for k in range(3)))]+=beta[norm2(tuple(roots[i][k]-roots[j][k] for k in range(3)))]
assert weights=={2:F(6),4:F(3),6:F(12),8:F(6)}
force_coeff={2:F(1,2),4:F(1,2),6:F(3),8:F(2)}
for i,p in enumerate(roots):
    sums={k:[F(0)]*3 for k in beta}
    sums[2]=[F(x,4) for x in p]
    for j,q in enumerate(roots):
        if i==j:continue
        d=tuple(p[k]-q[k] for k in range(3));ks=norm2(d)
        sums[ks]=[x+beta[ks]*y for x,y in zip(sums[ks],d)]
    assert all(sums[k]==[force_coeff[k]*x for x in p] for k in beta)

common={}
for d in [(1,1,0),(2,0,0),(2,1,1),(2,2,0)]:
    k=norm2(d)
    common[k]=sum(norm2(tuple(p[a]-d[a] for a in range(3)))==2 for p in roots)
    assert (F(1,2) if k==2 else F(0))+beta[k]*common[k]==1
assert common=={2:4,4:4,6:2,8:1}

report={
 'status':'all exact identities passed',
 'points':13,'complete_graph_pairs':78,
 'rigidity_ranks':ranks,
 'complete_graph_nonzero_spectral_gap_unscaled':8,
 'complete_graph_nonzero_spectral_gap_unit_neighbor':4,
 'proof_of_gap':'centered rigidity identity plus Procrustes symmetry; exact eigenvector verifies sharpness',
 'nearest_neighbor_extra_mode':'one non-rigid infinitesimal mode; eliminated by sqrt(2)-shell bonds',
 'barrier_squared_distance_coefficients':{str(k):str(v) for k,v in coeff.items()},
 'uniform_barrier_lower_bound':'1/40',
 'local_defect_coercivity':'D_cell >= (45/128) dist_Procrustes^2 >= dist_Procrustes^2/3 when dist <= w/4',
 'weighted_cell_shell_energy_coefficients':{str(k):str(v) for k,v in weights.items()},
 'weighted_cell_radial_vector_coefficients_before_division_by_radius':{str(k):str(v) for k,v in force_coeff.items()},
 'common_neighbor_counts':common,
 'scope':'finite exact identities and rational constants; full written analytic steps and global topology gap are not formally verified'
}
print(json.dumps(report,indent=2))
