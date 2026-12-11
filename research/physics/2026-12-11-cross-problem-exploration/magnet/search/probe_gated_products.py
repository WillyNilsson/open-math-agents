"""Screen genuinely additional Q_k E_1 E_2 bulk orbit differences.

E_1 and E_2 have disjoint complete-dimer endpoints. Q_k is a spectator.
Only exact orbit/support statements are proved; functional values are floats.
"""
import json,time
from collections import defaultdict
from itertools import combinations,product
import numpy as np
from probe_new_offdiagonal import (HERE,Sector,groups_at,physical_edge,connected,
    polynomial,orbit,group,transform,add,F)

def signature(groups,edges,marks):
    out=[]
    for sym in group():
        blocks=[]
        for i,j,a,b in edges:
            blocks.extend([groups[i] if a==2 else (groups[i][a],),groups[j] if b==2 else (groups[j][b],)])
        blocks.extend(groups[k] for k in marks)
        image=[tuple(sorted(transform(s,sym) for s in g)) for g in blocks]
        origin=tuple(x-x%2 for x in min(s for g in image for s in g))
        rel=[tuple(tuple(x-y for x,y in zip(s,origin)) for s in g) for g in image]
        out.append((tuple(sorted(tuple(sorted(rel[2*j:2*j+2])) for j in range(len(edges)))),tuple(sorted(rel[2*len(edges):]))))
    return min(out)

def apply(sec,edge):
    out=np.zeros_like(sec.vec)
    for src,dst,c in sec.edge_steps(*edge):out[dst]+=c*sec.vec[src]
    return out

def main():
    if not __debug__:
        raise RuntimeError("Run with assertions enabled; Python -O is not accepted.")
    t=time.monotonic();spec=json.loads((HERE/'prior_bulk.json').read_text());parent=json.loads((HERE/'prior_bulk_parent.json').read_text())
    bg=tuple(tuple(tuple(p) for p in g) for g in spec['groups']);points=list(map(tuple,parent['points']))
    mapping=tuple(bg.index(g) for g in groups_at(points));coords=[points[mapping.index(k)] for k in range(9)]
    data=np.load(HERE/'prior_limit15_vectors.npz',allow_pickle=False);keys=list(data.files)
    dual=json.loads((HERE/'offdiagonal_probe_q3.json').read_text());weights=dict(zip(keys,dual['multipliers']))
    edges=[]
    from prior_mixed_cells import endpoints,apices
    for a,b in combinations(points,2):
        if sum(abs(x-y) for x,y in zip(a,b))==1:edges.append(physical_edge(bg,a,b))
    for a in points:
        for b in points:
            if a!=b and set(apices(a))&set(endpoints(b)):edges.append(physical_edge(bg,a,b,True))
    edge_pairs={};classes=defaultdict(list)
    for x,y in combinations(range(len(edges)),2):
        a,b=edges[x],edges[y];used=set(a[:2])|set(b[:2])
        if len(used)!=4 or (a[3]==2 and b[3]==2):continue
        for k in sorted(set(range(9))-used):
            cs=[coords[j] for j in used|{k}]
            if not connected(cs) or len({c[2] for c in cs})<2:continue
            edge_pairs.setdefault((x,y),[]).append(k)
            classes[signature(bg,[a,b],[k])].append((x,y,k))
    values={k:0. for entries in classes.values() for k in entries}
    for mask in range(8):
        for parity,tag in [(1,'p'),(-1,'m')]:
            rays={k:data[k] for k in keys if k.startswith(f'bulk{mask}{tag}_')}
            if not rays:continue
            sec=Sector(9,2,[1,4,7],mask,parity,rays);w=np.array([weights[k] for k in sec.keys])
            action={j:apply(sec,edge) for j,edge in enumerate(edges)}
            for (x,y),marks in edge_pairs.items():
                row=(action[x]*action[y])@w
                for k,value in zip(marks,row@sec.occ[:,marks]):values[x,y,k]+=float(value)
    choices=[]
    for entries in classes.values():
        for a,b in combinations(entries,2):
            hi,lo=(a,b) if values[a]>=values[b] else (b,a)
            choices.append((values[hi]-values[lo],hi,lo))
    choices.sort(reverse=True)
    result={'status':'floating_functional_diagnostic_with_exact_orbit_check','prior_commit':dual['prior_commit'],
            'primitive_edges':edges,'candidate_operators':len(values),'candidate_differences':len(choices),
            'physical_groups':bg,'directions':[]}
    from prior_certificate import times,onsite
    def poly(a):
        x,y,k=a;p=times(polynomial(bg,edges[x],()),polynomial(bg,edges[y],()))
        return times(p,onsite(bg[k]))
    for slope,hi,lo in choices[:12]:
        p=poly(hi)
        for word,c in poly(lo).items():add(p,word,-c)
        assert p and not orbit(p)
        owner={s:k for k,g in enumerate(bg) for s in g};new_words=[]
        for word in p:
            counts={}
            for atom in word:counts[owner[atom[:3]]]=counts.get(owner[atom[:3]],0)+1
            if sorted(counts.values())==[1,1,1,1,2]:new_words.append(word)
        # This pattern cannot occur in a single exchange with triplet spectators,
        # or in an ungated Jordan product of two exchanges.
        assert new_words
        support={a[:3] for word in p for a in word};cases=0
        for sym in group():
            image=[transform(s,sym) for s in support];span=[max(v)-min(v) for v in zip(*image)]
            for per in product(*(range(4,max(6,2*(v//2+1)+1),2) for v in span)):
                assert len({tuple(a%b for a,b in zip(s,per)) for s in image})==len(image);cases+=1
        result['directions'].append({'slope':slope,'positive':{'edges':[edges[hi[0]],edges[hi[1]]],'spectator':hi[2]},
          'negative':{'edges':[edges[lo[0]],edges[lo[1]]],'spectator':lo[2]},'physical_pauli_words':len(p),
          'novel_support_pattern_words':len(new_words),'sample_novel_word':new_words[0],
          'exact_orbit_residual_words':0,'physical_support_size':len(support),'periodic_injectivity_cases':cases,
          'necessary_coefficient_against_prior_functional':(.63-.615793683086)/slope if slope else None})
    result['elapsed_seconds']=time.monotonic()-t
    (HERE/'gated_product_probe.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps({k:v for k,v in result.items() if k not in ['directions','physical_groups','primitive_edges']}),flush=True)
    print(json.dumps(result['directions'][:4]),flush=True)

if __name__=='__main__':main()
