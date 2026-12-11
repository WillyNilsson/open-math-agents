"""Exact stdlib audit of every direction selected by adaptive numerical pricing.

Verifies zero orbit, vacuum-annihilating seed structure, and periodic support.
It does not verify positivity of any weighted combination.
"""
import json
from pathlib import Path
from itertools import product
from fractions import Fraction as R
from verify_zero_orbit import dot,multiply,put,transform,symmetries,canonical

def main():
    if not __debug__:raise RuntimeError('Assertions must be enabled.')
    root=Path(__file__).resolve().parent
    source=json.loads((root/'new_bulk_direction.json').read_text())
    groups=tuple(tuple(tuple(p) for p in g) for g in source['physical_groups'])
    directions=json.loads((root/'adaptive_selected_directions.json').read_text())
    def exchange(e):
        i,j,a,b=e
        return dot(groups[i] if a==2 else (groups[i][a],),groups[j] if b==2 else (groups[j][b],))
    def projector(k):
        q=dot(groups[k][:1],groups[k][1:]);q[()]=R(3,4);return q
    reports=[]
    for index,d in enumerate(directions):
        poly={}
        for sign,key in [(1,'positive'),(-1,'negative')]:
            s=d[key]
            if d['type']=='triangle':
                e=s['edge'];marks=s['spectators'];assert set(e[:2]).isdisjoint(marks) and marks
                p=exchange(e)
                for k in marks:p=multiply(p,projector(k))
            else:
                assert d['type']=='product'
                a,b=s['edges'];k=s['spectator'];assert len(set(a[:2])|set(b[:2])|{k})==5
                p=multiply(multiply(exchange(a),exchange(b)),projector(k))
            for w,c in p.items():put(poly,w,sign*c)
        assert poly
        # Q_k = (I + swap_k)/2.  Swap invariance verifies that the passive
        # triplet sectors used by the numerical block decomposition survive.
        for k in (1,4,7):
            pair=groups[k];swap={pair[0]:pair[1],pair[1]:pair[0]};mapped={}
            for w,c in poly.items():
                image=tuple(sorted((*swap.get(a[:3],a[:3]),a[3]) for a in w))
                put(mapped,image,c)
            assert mapped==poly
        total={};syms=symmetries()
        for g in syms:
            for w,c in poly.items():put(total,canonical(tuple((*transform(a[:3],g),a[3]) for a in w)),R(1,8)*c)
        assert not total
        support={a[:3] for w in poly for a in w};assert support<={p for grp in groups for p in grp}
        cases=0
        for g in syms:
            sites=[transform(p,g) for p in support];span=[max(v)-min(v) for v in zip(*sites)]
            for box in product(*(range(4,max(6,2*(s//2+1)+1),2) for s in span)):
                assert len({tuple(a%b for a,b in zip(p,box)) for p in sites})==len(sites);cases+=1
        reports.append({'index':index,'type':d['type'],'pauli_words':len(poly),'orbit_residual_words':0,
                        'support_size':len(support),'periodic_injectivity_cases':cases,
                        'conserved_triplet_projectors':[1,4,7],
                        'vacuum_annihilation':'Each seed contains a disjoint triplet spectator projector.',
                        'written_operator_norm_bound':2 if d['type']=='triangle' else 4})
    result={'status':'exact_identity_checks_pass','direction_count':len(reports),'directions':reports,
            'scope':'Zero translated sums and vacuum/support properties only; no PSD assertion.'}
    (root/'selected_direction_verification.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps({'status':result['status'],'direction_count':len(reports),'scope':result['scope']}))

if __name__=='__main__':main()
