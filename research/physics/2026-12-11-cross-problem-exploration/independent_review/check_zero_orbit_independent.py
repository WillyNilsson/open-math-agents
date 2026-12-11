"""Independent exact review of the proposed zero-orbit correction.

No imports from the candidate checker, prior reconstruction, NumPy or SciPy.
Only disjoint-site Cartesian products are needed for this particular seed.
This verifies finite algebra and geometry; it does not test positivity.
"""
import argparse
from collections import Counter
from fractions import Fraction as F
from hashlib import sha256
from itertools import product
import json
from pathlib import Path


def add(p,w,c):
    p[w]=p.get(w,F(0))+c
    if not p[w]: del p[w]


def word(atoms):
    assert len({a[:3] for a in atoms})==len(atoms)
    return tuple(sorted(atoms))


def pair(left,right):
    return {word([(*a,k),(*b,k)]):F(1,4)
            for a,b,k in product(left,right,'XYZ')}


def disjoint_product(a,b):
    p={}
    for (wa,ca),(wb,cb) in product(a.items(),b.items()):
        add(p,word(wa+wb),ca*cb)
    return p


def apply(g,p):
    M,t=g
    return tuple(sum(M[i][j]*p[j] for j in range(3))+t[i] for i in range(3))


def mate(p):
    x,y,z=p
    return (x+(-1 if (y-z)%2 else 1), y+(-1 if (x-z)%2 else 1),z)


def geometry_group():
    result=[]
    for swap,sx,sy,sz in product((0,1),(-1,1),(-1,1),(-1,1)):
        M=((0,sx,0),(sy,0,0),(0,0,sz)) if swap else ((sx,0,0),(0,sy,0),(0,0,sz))
        for t in product((0,1),repeat=3):
            g=(M,t)
            if all(apply(g,mate(p))==mate(apply(g,p)) for p in product((0,1),repeat=3)):
                result.append(g)
    assert len(result)==32
    # Closure modulo 2Z^3 is checked separately from the pairing test.
    for (A,a),(B,b) in product(result,repeat=2):
        C=tuple(tuple(sum(A[i][k]*B[k][j] for k in range(3)) for j in range(3)) for i in range(3))
        c=tuple((sum(A[i][k]*b[k] for k in range(3))+a[i])%2 for i in range(3))
        assert (C,c) in result
    return result


def canonical(w):
    if not w:return ()
    lower=tuple(min(a[j] for a in w)//2*2 for j in range(3))
    return word([(*(a[j]-lower[j] for j in range(3)),a[3]) for a in w])


def moved(p,g):
    return {word([(*apply(g,a[:3]),a[3]) for a in w]):c for w,c in p.items()}


def average(p,group):
    out={}
    for g in group:
        for w,c in moved(p,g).items():add(out,canonical(w),c/F(8))
    return out


def main():
    if not __debug__:
        raise RuntimeError('Assertions must be enabled for this exact review')
    ap=argparse.ArgumentParser();ap.add_argument('input',type=Path);ap.add_argument('--output',type=Path)
    args=ap.parse_args();raw=args.input.read_bytes();data=json.loads(raw)
    groups=[tuple(map(tuple,g)) for g in data['physical_groups']]
    assert len({s for g in groups for s in g})==sum(map(len,groups))
    assert all(len(g)==2 and mate(g[0])==g[1] for g in groups[:9])
    def exchange(e):
        i,j,a,b=e
        return pair(groups[i] if a==2 else (groups[i][a],),groups[j] if b==2 else (groups[j][b],))
    def occupation(k):
        p=pair(groups[k][:1],groups[k][1:]);p[()]=F(3,4);return p
    def seed(key):
        s=data[key];a,b=s['edges'];k=s['spectator']
        assert len(set(a[:2]+b[:2]+[k]))==5
        return disjoint_product(disjoint_product(exchange(a),exchange(b)),occupation(k))
    positive,negative=seed('positive'),seed('negative')
    actual=positive.copy()
    for w,c in negative.items():add(actual,w,-c)
    recorded={word([tuple(a) for a in r['word']]):F(r['numerator'],r['denominator']) for r in data['pauli_terms']}
    assert len(recorded)==len(data['pauli_terms'])==576 and actual==recorded
    group=geometry_group()
    g=(((0,1,0),(-1,0,0),(0,0,-1)),(0,1,1))
    assert g in group and moved(positive,g)==negative
    assert not average(actual,group)
    # Match the physical decomposition's normalization on a triplet charge.
    expected={}
    anchors=[(x,x,z) for x,z in product((0,1),repeat=2)]
    def endpoints(a):
        x,y,z=a
        return ((x,y,z),(x+1,y+1,z)) if (x+z)%2==0 else ((x+1,y,z),(x,y+1,z))
    def normalized_sum(polys):
        out={}
        for poly in polys:
            for w,c in poly.items():add(out,canonical(w),c)
        return out
    charges=[];triangles=[];vertical=[]
    for a in anchors:
        e=endpoints(a);q=pair(e[:1],e[1:]);q[()]=F(3,4);charges.append(q)
        x,y,z=a
        for tip in sorted({(x+i,y+j,z) for i,j in product((0,1),repeat=2)}-set(e)):
            triangles.append(pair(e,(tip,)))
        vertical.append(pair(e,endpoints((x,y,z+1))))
    assert average(occupation(2),group)==normalized_sum(charges)
    expected_B_half={w:c/2 for w,c in normalized_sum(triangles).items()}
    assert average(triangles[0],group)==expected_B_half
    assert average(vertical[0],group)==normalized_sum(vertical)
    support={a[:3] for w in actual for a in w}
    assert len(support)==14 and support==set(s for g0 in groups[:7] for s in g0)
    spans=set()
    for h in group:
        sites=[apply(h,p) for p in support]
        span=tuple(max(p[j] for p in sites)-min(p[j] for p in sites) for j in range(3))
        assert span==(3,3,1)
        assert len({tuple(x%4 for x in p) for p in sites})==14
        spans.add(span)
    changed=[];witnesses={}
    for k,sites in enumerate(groups[:9]):
        a,b=sites;swap={a:b,b:a};diff={}
        for w,c in actual.items():
            add(diff,word([(*swap.get(t[:3],t[:3]),t[3]) for t in w]),c)
            add(diff,w,-c)
        if diff:
            changed.append(k)
            sample=min(diff,key=lambda w:(len(w),w))
            witnesses[str(k)]={'word':sample,'coefficient':str(diff[sample])}
    assert changed==[2,3]
    owner={s:k for k,g0 in enumerate(groups) for s in g0}
    pattern_count=sum(sorted(Counter(owner[a[:3]] for a in w).values())==[1,1,1,1,2] for w in actual)
    assert pattern_count==432
    result={'status':'independent_exact_algebra_pass','input_sha256':sha256(raw).hexdigest(),
            'positive_seed_terms':len(positive),'negative_seed_terms':len(negative),'difference_terms':len(actual),
            'exact_seed_relation':'negative = g(positive), g(x,y,z)=(y,1-x,1-z)',
            'physical_symmetry_cosets':len(group),'orbit_normalization':'4/32=1/8',
            'normalization_checks':['A(Q)=D','A(planar triangle)=B/2','A(vertical exchange)=V'],
            'spans_of_every_image':sorted(spans),'all_even_periods_at_least_four':'injective because every coordinate span is strictly less than 4',
            'changed_under_dimer_swap':changed,'exact_swap_difference_witnesses':witnesses,
            'five_dimer_six_pauli_words':pattern_count,
            'scope':'Exact local algebra, geometry and zero orbit; no PSD or target ground-state certificate.'}
    print(json.dumps(result,indent=2))
    if args.output:args.output.write_text(json.dumps(result,indent=2)+'\n')


if __name__=='__main__':main()
