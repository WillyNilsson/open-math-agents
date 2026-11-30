"""Verify all facet and reconstruction coefficients by exact integer arithmetic.

Requires SymPy for a small nullspace and vertex-rank calculation. The facet
enumeration itself uses standard Python integers and fraction-free elimination.
"""
from collections import Counter
from fractions import Fraction as F
from functools import reduce
from itertools import combinations, permutations
import json
from math import gcd
from pathlib import Path

from sympy import Matrix

from pentagon_check import CELLS, RANKINGS, profile, require

def label(s, i, j):
    return ''.join(map(str,s)) + ':' + str(i) + str(j)

def det(rows):
    """Bareiss elimination with pivoting; rows contain arbitrary-size integers."""
    a = [list(row) for row in rows]
    n = len(a)
    sign, previous = 1, 1
    for j in range(n-1):
        p = next((i for i in range(j, n) if a[i][j]), None)
        if p is None:
            return 0
        if p != j:
            a[j], a[p] = a[p], a[j]
            sign = -sign
        pivot = a[j][j]
        for i in range(j+1, n):
            coeff = a[i][j]
            for t in range(j+1, n):
                a[i][t] = (a[i][t]*pivot - coeff*a[j][t]) // previous
        previous = pivot
    return sign*a[-1][-1]

def main():
    data = json.loads(Path(__file__).with_name('cyclic_five.json').read_text())
    orbits = [[tuple((x+t)%5 for x in r) for t in range(5)]
              for r in RANKINGS if r[0] == 0]
    require([''.join(map(str,o[0])) for o in orbits] == data['orbit_representatives'],
            'Incorrect ranking representatives')
    obs = [[sum(profile(r,s)==(a,b) for r in o) for o in orbits] for s,a,b in CELLS]
    keys = [label(*x) for x in CELLS]
    require(keys == data['keys'], 'Incorrect cells')
    coords = data['coordinates']
    require(coords[0]=='1', 'First coordinate must be 1')
    # Columns represent distributions uniform on a size-five ranking orbit.
    # V and obs are both scaled by 5 to keep all entries integral.
    V = [[5]*len(orbits)] + [obs[keys.index(q)] for q in coords[1:]]
    M = Matrix(V)
    require(M.T.tolist() == data['vertices'], 'Vertex table error')
    G = Matrix.hstack(*M.nullspace())
    require(G.shape == (24,6) and M.rows == 18, 'Incorrect rank')
    G = [[int(x) for x in row] for row in G.tolist()]
    require((M * Matrix(G)).is_zero_matrix and Matrix(G).rank()==6, 'Gale basis error')
    require(len(data['reconstruction']) == 160, 'Reconstruction table error')
    for row, expected in zip(data['reconstruction'],obs):
        terms = [(F(x),vs) for x,vs in zip(row,V) if F(x)]
        require(len(row)==18 and all(sum(x*vs[j] for x,vs in terms)==value
                    for j,value in enumerate(expected)), 'Reconstruction error')
    masks = set()
    for h in data['facets']:
        require(len(h)==18 and all(isinstance(x,int) for x in h)
                and reduce(gcd,h)==1,'Nonprimitive or malformed coefficients')
        evaluations = [sum(q*v for q,v in zip(h,column)) for column in zip(*V)]
        require(min(evaluations)==0 and max(evaluations)>0, 'Row not supporting')
        mask = tuple(i for i,v in enumerate(evaluations) if v)
        require(mask not in masks, 'Duplicate facet')
        masks.add(mask)
    # A facet contains 17 affinely independent vertices. For each choice of 17,
    # the complement T has size seven. A normal supported on T is in the row
    # space of M iff its seven entries annihilate the corresponding Gale rows.
    # If their rank is six, the unique possible normal has signed minors below.
    # Any nonzero such normal of one sign gives a facet by complementary ranks.
    minors = {s:det([G[j] for j in s]) for s in combinations(range(24),6)}
    expected = set()
    for subset in combinations(range(24),7):
        coeff = [(-1)**i * minors[subset[:i]+subset[i+1:]] for i in range(7)]
        if (min(coeff)>=0 or max(coeff)<=0) and any(coeff):
            expected.add(tuple(j for j,c in zip(subset,coeff) if c))
    require(masks==expected, 'Incomplete or incorrect list of supporting facets')
    print('Cyclic five-option polytope: affine dimension 17.')
    print(f'Checked 24 ranking-orbit points, {len(minors)} minors and 346104 seven-subsets.')
    print('Exact facet count:', len(masks))
    print('Facet counts by number of strictly positive orbit values:',
          sorted(Counter(map(len, masks)).items()))

if __name__ == '__main__':
    main()
