"""Independent floating diagnostic of the #505 separating functional.

Reconstructs the public integer rays in normalized local dimer coordinates,
solves their 71 feature cancellation equations, and probes new bulk gauges.
No PSD claim is made. Orbit cancellation of the selected gauge is checked
separately by exact rational Pauli coefficients.
"""
from collections import defaultdict
from fractions import Fraction as F
from functools import lru_cache
from itertools import combinations, product
from pathlib import Path
import json
import time
import argparse
import numpy as np
from scipy import sparse
from prior_mixed_cells import endpoints, apices, spins
from prior_certificate import group, transform, dot, onsite, times, add, norm_word, translated

HERE=Path(__file__).resolve().parent
FACE_ENDS=((0,1),(3,2),(0,2),(1,3),(0,1),(2,3),(0,3),(1,2))
FACES_BULK=(((0,0,0),(1,0,0),(0,0,1),(1,0,1)),
            ((0,-1,0),(0,0,0),(0,-1,1),(0,0,1)))
SEAM_POINTS=[(u,0,z) for z in range(3) for u in range(2)]

def all_states(f,extra,passive,mask):
    n=2*f+extra;states=np.arange(1<<n,dtype=np.int32)
    mag=np.zeros(len(states),dtype=np.int8);zeros=np.zeros(len(states),dtype=np.int8)
    keep=np.ones(len(states),dtype=bool)
    for j in range(f):
        code=(states>>(2*j))&3
        mag+=np.array([0,2,0,-2],dtype=np.int8)[code]
        zeros+=np.isin(code,[0,2])
        if j in passive:keep&=((code!=0)==bool(mask&(1<<passive.index(j))))
    for j in range(extra):mag+=1-2*((states>>(2*f+j))&1)
    keep&=(mag==0)&((states&((1<<(2*f))-1))!=0)
    return states[keep],zeros[keep]

class Sector:
    def __init__(self,f,extra,passive,mask,parity,rays):
        self.f=f;self.extra=extra;self.states,z=all_states(f,extra,passive,mask)
        st=self.states;flipped=st.copy();sign=np.ones(len(st),dtype=np.int8)
        for j in range(f):
            c=(st>>(2*j))&3;flipped^=(c&1)<<(2*j+1);sign[c==0]*=-1
        flipped^=((1<<extra)-1)<<(2*f)
        perm=np.searchsorted(st,flipped);assert np.array_equal(st[perm],flipped)
        ix=np.arange(len(st));pairs=ix[ix<perm];fixed=ix[ix==perm]
        reps=np.r_[pairs,fixed[sign[fixed]==parity]]
        self.keys=list(rays)
        small=np.column_stack([rays[k] for k in self.keys]).astype(float)
        assert small.shape[0]==len(reps)
        vec=np.zeros((len(st),len(rays)))
        vec[reps]=small;vec[perm[pairs]]=parity*sign[pairs,None]*small[:len(pairs)]
        self.occ=np.column_stack([((st>>(2*j))&3)!=0 for j in range(f)])
        vec*=np.sqrt((1+z[:,None]%2).astype(np.float64))
        norm=(vec**2).T@self.occ.sum(axis=1)/f
        assert np.all(norm>0)
        self.vec=vec/np.sqrt(norm)[None,:]
        self.prob=self.vec**2
        self.lookup=np.full(1<<(2*f+extra),-1,dtype=np.int32);self.lookup[st]=ix
        self.pattern=self.occ.astype(np.int16)@(1<<np.arange(f))
        self.steps={}

    def diagonal(self,values):return self.prob.T@values
    def projectors(self,ids):return self.diagonal(self.occ[:,ids].all(axis=1))

    def edge_steps(self,i,j,a,b):
        key=(i,j,a,b)
        if key in self.steps:return self.steps[key]
        za,pa=spins[a];zb,pb=spins[b];d=zb.shape[0]
        mat=np.kron(za,zb)+(np.kron(pa,pb.T)+np.kron(pa.T,pb))/2
        mat[abs(mat)<1e-12]=0
        oi=2*i if i<self.f else 2*self.f+i-self.f
        oj=2*j if j<self.f else 2*self.f+j-self.f
        code=((self.states>>oi)&(za.shape[0]-1))*d+((self.states>>oj)&(d-1))
        result=[]
        for old in np.unique(code):
            src=np.flatnonzero(code==old)
            for new in np.flatnonzero(mat[:,old]):
                diff=((new//d-old//d)<<oi)+((new%d-old%d)<<oj)
                dest=self.lookup[self.states[src]+diff];keep=dest>=0
                if keep.any():result.append((src[keep],dest[keep],float(mat[new,old])))
        self.steps[key]=result;return result

    def exchange(self,edge,spectators=()):
        out=np.zeros(len(self.keys))
        gate=self.occ[:,spectators].all(axis=1) if spectators else None
        for src,dst,c in self.edge_steps(*edge):
            term=self.vec[src]*self.vec[dst]
            if gate is not None:term=term*gate[src,None]
            out+=c*term.sum(axis=0)
        return out

def groups_at(points):return tuple(tuple(sorted(endpoints(p))) for p in points)

def physical_edge(groups,source,target,triangle=False):
    i=groups.index(tuple(sorted(endpoints(source))))
    j=groups.index(tuple(sorted(endpoints(target))))
    if triangle:
        hit=set(apices(source))&set(groups[j]);assert len(hit)==1
        return i,j,2,groups[j].index(hit.pop())
    return i,j,2,2

def face_edges(groups,coords):
    a,b,c,d=coords
    return [physical_edge(groups,a,b,True),physical_edge(groups,d,c,True),
            physical_edge(groups,a,c),physical_edge(groups,b,d),physical_edge(groups,a,b),
            physical_edge(groups,c,d),physical_edge(groups,a,d),physical_edge(groups,b,c)]

def features(sec,groups,faces,small,mapping,basis_pairs):
    cols=[]
    if small:cols.extend(np.zeros(len(sec.keys)) for _ in range(8))
    else:
        site=sec.prob.T@sec.occ
        cols.extend(site[:,i]-site[:,8] for i in range(8))
    fix=[[groups.index(g) for g in groups_at(face)] for face in faces]
    sign=-1 if small else 1
    for pattern in range(1,16):
        values=np.zeros(len(sec.states))
        for ids in fix:
            bits=sec.occ[:,ids].astype(np.int16)@(1<<np.arange(4))
            values+=(bits==pattern)*sign/2
        cols.append(sec.diagonal(values))
    ops=[face_edges(groups,f) for f in faces]
    for j in range(8):cols.append(sign/2*sum(sec.exchange(op[j]) for op in ops))
    for j,ends in enumerate(FACE_ENDS):
        u,v=sorted(set(range(4))-set(ends))
        for mark in [(u,),(v,),(u,v)]:
            cols.append(sign/2*sum(sec.exchange(op[j],tuple(ids[k] for k in mark)) for ids,op in zip(fix,ops)))
    for left,right in basis_pairs:
        cols.append(np.zeros(len(sec.keys)) if small else sec.projectors(tuple(mapping[i] for i in left))-sec.projectors(tuple(mapping[i] for i in right)))
    cols.append((2/3)*(sec.exchange(ops[0][0])+sec.exchange(ops[0][1])+sec.exchange(ops[1][0])) if small else np.zeros(len(sec.keys)))
    out=np.column_stack(cols);assert out.shape==(len(sec.keys),71)
    return out

def connected(points):
    reached={0}
    while True:
        nxt=reached|{j for j,b in enumerate(points) if any(sum(abs(x-y) for x,y in zip(points[i],b))==1 for i in reached)}
        if nxt==reached:return len(reached)==len(points)
        reached=nxt

def signature(groups,edge,marks):
    i,j,a,b=edge;left=groups[i] if a==2 else (groups[i][a],);right=groups[j] if b==2 else (groups[j][b],)
    blocks=[left,right]+[groups[k] for k in marks];out=[]
    for sym in group():
        image=[tuple(sorted(transform(s,sym) for s in block)) for block in blocks]
        origin=tuple(x-x%2 for x in min(s for block in image for s in block))
        relative=[tuple(tuple(x-y for x,y in zip(s,origin)) for s in block) for block in image]
        out.append((tuple(sorted(relative[:2])),tuple(sorted(relative[2:]))))
    return min(out)

def polynomial(groups,edge,marks):
    i,j,a,b=edge;left=groups[i] if a==2 else (groups[i][a],);right=groups[j] if b==2 else (groups[j][b],)
    p=dot(left,right)
    for k in marks:p=times(p,onsite(groups[k]))
    return p

def orbit(poly):
    out={}
    for sym in group():
        for word,c in translated(poly,sym):add(out,norm_word(word),F(4,len(group()))*c)
    return out

def main():
    if not __debug__:
        raise RuntimeError("Run with assertions enabled; Python -O is not accepted.")
    ap=argparse.ArgumentParser();ap.add_argument('--spectators',type=int,choices=(3,4,5,6),default=3)
    opt=ap.parse_args()
    start=time.monotonic();spec=json.loads((HERE/'prior_bulk.json').read_text())
    parent=json.loads((HERE/'prior_bulk_parent.json').read_text());pairs=json.loads((HERE/'prior_limit15.json').read_text())['basis_pairs']
    bg=tuple(tuple(tuple(p) for p in g) for g in spec['groups'])
    points=list(map(tuple,parent['points']));mapping=tuple(bg.index(g) for g in groups_at(points))
    assert mapping==(2,5,1,6,7,3,4,0,8)
    sg=groups_at(SEAM_POINTS);sf=[SEAM_POINTS[:4],SEAM_POINTS[4:]+SEAM_POINTS[2:4]]
    data=np.load(HERE/'prior_limit15_vectors.npz',allow_pickle=False);keys=list(data.files)
    sectors=[];rows={}
    for kind,groups,faces,f,extra,passive in [('seam',sg,sf,6,0,[0,3,4]),('bulk',bg,FACES_BULK,9,2,[1,4,7])]:
        for mask in range(8):
            for parity,tag in [(1,'p'),(-1,'m')]:
                prefix=f'{kind}{mask}{tag}_';rays={k:data[k] for k in keys if k.startswith(prefix)}
                if not rays:continue
                sec=Sector(f,extra,passive,mask,parity,rays)
                fts=features(sec,groups,faces,kind=='seam',mapping,pairs)
                rows.update(zip(sec.keys,fts));sectors.append((kind,sec))
    matrix=np.stack([rows[k] for k in keys]).T;target=np.zeros(71);target[-1]=-1
    multipliers=np.linalg.solve(matrix,target)
    residual=float(np.max(abs(matrix@multipliers-target)))
    print(json.dumps({'stage':'dual_reconstruction','condition_number':float(np.linalg.cond(matrix)),'min_multiplier':float(multipliers.min()),'cancellation_residual':residual}),flush=True)
    assert multipliers.min()>0 and residual<1e-8
    coeff=dict(zip(keys,multipliers));classes=defaultdict(list)
    # A physical planar triangle with disjoint triplet spectators,
    # connected in dimer-centre coordinates and spanning both layers.
    for source in points:
        for dest in points:
            if source==dest or not (set(apices(source))&set(endpoints(dest))):continue
            edge=physical_edge(bg,source,dest,True);i,j,_,_=edge
            for mark in combinations(sorted(set(range(9))-{i,j}),opt.spectators):
                ids=[i,j,*mark];co=[points[mapping.index(k)] for k in ids]
                if not connected(co) or len({p[2] for p in co})<2:continue
                value=0.
                for kind,sec in sectors:
                    if kind=='bulk':value+=float(np.dot([coeff[k] for k in sec.keys],sec.exchange(edge,mark)))
                classes[signature(bg,edge,mark)].append((value,edge,mark))
    candidates=[]
    for entries in classes.values():
        for a,b in combinations(entries,2):
            high,low=(a,b) if a[0]>=b[0] else (b,a)
            candidates.append((high[0]-low[0],high,low))
    candidates.sort(reverse=True)
    result={'status':'floating_functional_diagnostic_with_exact_orbit_check','prior_commit':'aa5f23e340e59e99b2567847d2fab73d1ba887b1',
            'ray_count':len(keys),'spectator_count':opt.spectators,'condition_number':float(np.linalg.cond(matrix)),
            'minimum_multiplier':float(multipliers.min()),'maximum_cancellation_residual':residual,
            'candidate_operators':sum(map(len,classes.values())),'candidate_orbit_differences':len(candidates),
            'physical_groups':bg,'coordinate_to_matrix_mapping':mapping,'top_directions':[]}
    for slope,hi,lo in candidates[:10]:
        poly=polynomial(bg,hi[1],hi[2]);other=polynomial(bg,lo[1],lo[2])
        for w,c in other.items():add(poly,w,-c)
        averaged=orbit(poly);assert not averaged and poly
        support={t[:3] for word in poly for t in word}
        # Exact periodic injectivity for every short even period, plus one
        # even period beyond each coordinate span; larger periods are automatic.
        cases=0
        for sym in group():
            image=[transform(s,sym) for s in support]
            spans=[max(v)-min(v) for v in zip(*image)]
            for periods in product(*(range(4,max(6,2*(x//2+1)+1),2) for x in spans)):
                assert len({tuple(x%period for x,period in zip(s,periods)) for s in image})==len(image)
                cases+=1
        # Noncommutation with a triplet projector is equivalent to failure
        # of invariance under swapping that dimer's two physical spins.
        changes=[]
        for k,g in enumerate(bg[:9]):
            swap={g[0]:g[1],g[1]:g[0]};image={}
            for word,c in poly.items():
                nw=tuple(sorted((*swap.get(t[:3],t[:3]),t[3]) for t in word));add(image,nw,c)
            for word,c in poly.items():add(image,word,-c)
            if image:changes.append(k)
        # A nonzero real matrix expectation proves this is not just a local
        # polynomial identity; the expectation itself is diagnostic precision.
        result['top_directions'].append({'slope':slope,'positive':{'edge':hi[1],'spectators':hi[2]},
                    'negative':{'edge':lo[1],'spectators':lo[2]},'physical_pauli_words':len(poly),
                    'exact_averaged_pauli_words':len(averaged),
                    'maximum_pauli_support':max(map(len,poly)),
                    'physical_support_size':len(support),'periodic_injectivity_cases':cases,
                    'noncommuting_triplet_projectors':changes,
                    'necessary_coefficient_against_prior_functional':(.63-.615793683086)/slope if slope>0 else None})
    result['elapsed_seconds']=time.monotonic()-start
    result['multipliers']=multipliers.tolist()
    (HERE/f'offdiagonal_probe_q{opt.spectators}.json').write_text(json.dumps(result,indent=2)+'\n')
    np.savez_compressed(HERE/'dual_feature_matrix.npz',matrix=matrix,target=target,weights=multipliers)
    print(json.dumps({k:v for k,v in result.items() if k not in ['multipliers','physical_groups','top_directions']}),flush=True)
    print(json.dumps(result['top_directions'][:3]),flush=True)

if __name__=='__main__':main()
