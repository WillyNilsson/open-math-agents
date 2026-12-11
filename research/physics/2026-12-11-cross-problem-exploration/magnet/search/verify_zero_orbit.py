"""Standalone exact checker for new_bulk_direction.json; Python stdlib only.

This verifies an operator identity and periodic support, not positivity.
It does not load the third-party matrix reconstruction or numerical results.
"""
import argparse,json
from collections import Counter
from fractions import Fraction as R
from itertools import product
from pathlib import Path

def put(poly,word,coefficient):
    poly[word]=poly.get(word,R(0))+coefficient
    if not poly[word]:del poly[word]

def dot(left,right):
    p={}
    for a,b,axis in product(left,right,'XYZ'):
        assert a!=b
        put(p,tuple(sorted(((*a,axis),(*b,axis)))),R(1,4))
    return p

def multiply(a,b):
    real={};imaginary={}
    for wa,ca in a.items():
        for wb,cb in b.items():
            sites={t[:3]:t[3] for t in wa};power=0
            for atom in wb:
                site,new=atom[:3],atom[3];old=sites.get(site)
                if old is None:sites[site]=new
                elif old==new:del sites[site]
                else:
                    power+=1 if old+new in ('XY','YZ','ZX') else -1
                    sites[site]=({'X','Y','Z'}-{old,new}).pop()
            word=tuple(sorted((*s,axis) for s,axis in sites.items()))
            put(imaginary if power%2 else real,word,ca*cb*(1 if power%4<2 else -1))
    assert not imaginary,'A declared commuting Hermitian product acquired an imaginary part'
    return real

def dimer(x,y,z):
    assert (x-y)%2==0
    return {(x,y,z),(x+1,y+1,z)} if (x+z)%2==0 else {(x+1,y,z),(x,y+1,z)}

def transform(p,g):
    swap,sx,sy,sz,dx,dy,dz=g;x,y,z=p
    if swap:x,y=y,x
    return sx*x+dx,sy*y+dy,sz*z+dz

def symmetries():
    ans=[]
    for g in product((0,1),(-1,1),(-1,1),(-1,1),(0,1),(0,1),(0,1)):
        valid=True
        for x,z in product((0,1),repeat=2):
            image={transform(p,g) for p in dimer(x,x,z)}
            a,b,c=(min(v) for v in zip(*image))
            if (a-b)%2 or image!=dimer(a,b,c):valid=False;break
        if valid:ans.append(g)
    assert len(ans)==32
    return ans

def canonical(word):
    if not word:return ()
    x,y,z,_=min(word);origin=(x-x%2,y-y%2,z-z%2)
    return tuple(sorted((a-origin[0],b-origin[1],c-origin[2],axis) for a,b,c,axis in word))

def main():
    if not __debug__:
        raise RuntimeError("Run with assertions enabled; Python -O is not accepted.")
    ap=argparse.ArgumentParser();ap.add_argument('input',type=Path,nargs='?',default=Path(__file__).with_name('new_bulk_direction.json'))
    ap.add_argument('--output',type=Path);args=ap.parse_args();d=json.loads(args.input.read_text())
    groups=tuple(tuple(tuple(s) for s in g) for g in d['physical_groups'])
    def exchange(edge):
        i,j,a,b=edge
        left=groups[i] if a==2 else (groups[i][a],)
        right=groups[j] if b==2 else (groups[j][b],)
        return dot(left,right)
    actual={};seeds={}
    for sign,key in [(1,'positive'),(-1,'negative')]:
        spec=d[key];a,b=spec['edges'];k=spec['spectator']
        assert len(set(a[:2])|set(b[:2])|{k})==5
        q=dot(groups[k][:1],groups[k][1:]);q[()]=R(3,4)
        p=multiply(multiply(exchange(a),exchange(b)),q)
        seeds[key]=p
        for word,c in p.items():put(actual,word,sign*c)
    # A short independent explanation of the cancellation: gamma is the
    # physical covering symmetry (x,y,z) -> (y,1-x,1-z).
    gamma=(1,1,-1,-1,0,1,1);mapped={}
    for word,c in seeds['positive'].items():
        image=tuple(sorted((*transform(a[:3],gamma),a[3]) for a in word));put(mapped,image,c)
    assert mapped==seeds['negative'] and gamma in symmetries()
    recorded={tuple(tuple(a) for a in row['word']):R(row['numerator'],row['denominator']) for row in d['pauli_terms']}
    assert actual==recorded and actual
    avg={};syms=symmetries()
    for g in syms:
        for word,c in actual.items():
            transformed=tuple((*transform(a[:3],g),a[3]) for a in word)
            put(avg,canonical(transformed),R(1,8)*c)
    assert not avg
    support={a[:3] for word in actual for a in word};all_sites={s for grp in groups for s in grp}
    assert support<=all_sites
    cases=0
    for g in syms:
        sites=[transform(p,g) for p in support];spans=[max(v)-min(v) for v in zip(*sites)]
        for box in product(*(range(4,max(6,2*(s//2+1)+1),2) for s in spans)):
            assert len({tuple(a%b for a,b in zip(p,box)) for p in sites})==len(sites);cases+=1
    owner={s:k for k,grp in enumerate(groups) for s in grp}
    new=sum(sorted(Counter(owner[a[:3]] for a in word).values())==[1,1,1,1,2] for word in actual)
    assert new>0
    changed=[]
    for k,grp in enumerate(groups[:9]):
        swap={grp[0]:grp[1],grp[1]:grp[0]};difference={}
        for word,c in actual.items():
            image=tuple(sorted((*swap.get(a[:3],a[:3]),a[3]) for a in word))
            put(difference,image,c);put(difference,word,-c)
        if difference:changed.append(k)
    assert changed
    result={'status':'exact_identity_pass','pauli_words':len(actual),'orbit_residual_words':len(avg),
            'explicit_symmetry_identity':'R = P - gamma(P), gamma(x,y,z)=(y,1-x,1-z)',
            'physical_support_size':len(support),'periodic_injectivity_cases':cases,
            'five_dimer_support_pattern_words':new,'noncommuting_triplet_projectors':changed,
            'scope':'Zero translated orbit and finite support only; no positivity or ground-state conclusion.'}
    print(json.dumps(result,indent=2))
    if args.output:args.output.write_text(json.dumps(result,indent=2)+'\n')

if __name__=='__main__':main()
