"""Exact proof that any four-by-four integer demand has an integral shortest schedule.

Uses only Python's standard library and python-flint for integer nullspaces and
Smith normal forms. No floating-point geometry is used.
"""
from functools import cache
from itertools import permutations, product
from math import gcd, prod
from flint import fmpz_mat

perms = list(permutations(range(4)))
columns = [tuple([1] + [int(p[r] == c) for r in range(3) for c in range(3)]) for p in perms]
entire = (1 << len(columns))-1

def indices(mask):
    return [i for i in range(24) if mask >> i & 1]

def dot(a,b):
    return sum(x*y for x,y in zip(a,b))

def compose(p,q):
    return tuple(p[j] for j in q)

def inverse(p):
    return tuple(p.index(j) for j in range(4))

# Relabel both sides of the switch and optionally transpose.
actions = [tuple(1 << perms.index(compose(left,compose(p,right))) for p in original)
           for left,right in product(perms,repeat=2) for original in (perms,list(map(inverse,perms)))]
representative = {0:0}
def canonical(mask):
    if mask not in representative:
        vertices = indices(mask)
        orbit = {sum(action[i] for i in vertices) for action in actions}
        first = min(orbit)
        for other in orbit:
            representative[other] = first
    return representative[mask]

def normal_values(mask):
    """For each column, exact evaluations by a basis of the annihilator."""
    if not mask:
        return columns
    A=fmpz_mat([columns[i] for i in indices(mask)])
    null, n = A.nullspace()
    forms = [[int(null[j,i]) for j in range(10)] for i in range(n)]
    return [tuple(dot(row,v) for row in forms) for v in columns]

def direction(x):
    g = gcd(*x)
    if not g:
        return ()
    if next(a for a in x if a)<0:
        g = -g
    return tuple(a//g for a in x)

def extend(mask):
    # Distinct rational lines in the quotient by span(mask) give all one-rank extensions.
    classes = {}
    for i,scores in enumerate(normal_values(mask)):
        if mask >> i & 1:
            continue
        line = direction(scores)
        assert line
        classes[line] = classes.get(line,mask) | (1 << i)
    return {canonical(m) for m in classes.values()}

@cache
def independent_generators(mask):
    ids=indices(mask)
    A=fmpz_mat([columns[i] for i in ids])
    reduced,_,rank=A.transpose().rref()
    pivots=[next(j for j in range(len(ids)) if reduced[k,j]) for k in range(rank)]
    return tuple(ids[j] for j in pivots)

@cache
def index_of(rows):
    """Index of a basis in the integral lattice of its real span."""
    matrix=fmpz_mat([columns[i] for i in rows]).snf()
    return prod(abs(int(matrix[i,i])) for i in range(len(rows)))

@cache
def normals(mask):
    return normal_values(mask)

def facet_heights(flat,hyperplane):
    """If the hyperplane supports a facet, return each external vertex of lattice height one."""
    others=indices(flat ^ hyperplane)
    values=normals(hyperplane)
    axis=next(j for j,x in enumerate(values[others[0]]) if x)
    side=[values[i][axis] for i in others]
    if min(side)<0<max(side):
        return None
    assert all(side)
    basis=independent_generators(hyperplane)
    index=index_of(basis)
    return {v for v in others if index_of(basis+(v,))==index}

def main():
    levels=[{0}]
    for rank in range(1,11):
        levels.append(set().union(*(extend(flat) for flat in levels[-1])))
    assert levels[-1]=={entire}
    checked={0}
    for rank in range(1,11):
        previous=[m for m,rep in representative.items() if rep in levels[rank-1]]
        for flat in sorted(levels[rank]):
            candidates=set(indices(flat))
            if rank>1:
                for h in previous:
                    if flat & h != h:
                        continue
                    one=facet_heights(flat,h)
                    if one is None:
                        continue
                    assert canonical(h) in checked
                    candidates.intersection_update(one.union(indices(h)))
            assert candidates, ('No valid apex',rank,flat)
            checked.add(flat)
        print('rank',rank,'verified flat classes',len(levels[rank]))
    print('All',len(checked)-1,'nonzero flat classes passed.')

if __name__=='__main__':main()
