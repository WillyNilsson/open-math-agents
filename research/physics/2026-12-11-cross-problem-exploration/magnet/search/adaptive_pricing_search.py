"""Bounded adaptive pricing/cutting rounds beyond the initial four directions.

Prices the 98 gated-product and 60 controlled-triangle differences against
the newest numerical separating functional. No exact PSD/obstruction claim.
"""
import argparse,json,time
from collections import defaultdict
from itertools import combinations
import numpy as np
from scipy import sparse
from scipy.optimize import linprog
from scipy.sparse.linalg import eigsh,ArpackNoConvergence
from probe_new_offdiagonal import (HERE,Sector,all_states,groups_at,physical_edge,
    connected,signature as tri_signature,polynomial,orbit,add)
from probe_gated_products import signature as product_signature
from numerical_bulk_reoptimization import Embedding
from full_family_search import make_full_blocks
from prior_mixed_cells import endpoints,apices
from prior_certificate import times,onsite

def bank(groups,points):
    mapping=[groups.index(g) for g in groups_at(points)];coords=[points[mapping.index(k)] for k in range(9)]
    triangles=[];edges=[]
    for a,b in combinations(points,2):
        if sum(abs(x-y) for x,y in zip(a,b))==1:edges.append(physical_edge(groups,a,b))
    for a in points:
        for b in points:
            if a!=b and set(apices(a))&set(endpoints(b)):
                e=physical_edge(groups,a,b,True);triangles.append(e);edges.append(e)
    tb=defaultdict(list);pb=defaultdict(list)
    for e in triangles:
        for mark in combinations(sorted(set(range(9))-set(e[:2])),3):
            cs=[coords[j] for j in (*e[:2],*mark)]
            if connected(cs) and len({c[2] for c in cs})>1:tb[tri_signature(groups,e,mark)].append({'edge':list(e),'spectators':list(mark)})
    for a,b in combinations(edges,2):
        used=set(a[:2])|set(b[:2])
        if len(used)!=4 or (a[3]==2 and b[3]==2):continue
        for k in sorted(set(range(9))-used):
            cs=[coords[j] for j in used|{k}]
            if connected(cs) and len({c[2] for c in cs})>1:
                pb[product_signature(groups,[a,b],[k])].append({'edges':[list(a),list(b)],'spectator':k})
    out=[]
    for kind,classes in [('triangle',tb),('product',pb)]:
        for seeds in classes.values():
            for a,b in combinations(seeds,2):out.append({'type':kind,'positive':a,'negative':b})
    assert sum(d['type']=='triangle' for d in out)==60
    assert sum(d['type']=='product' for d in out)==98
    return out

def canonical(d):
    def seed(s):
        if d['type']=='triangle':return (tuple(s['edge']),tuple(s['spectators']))
        return (tuple(sorted(tuple(e) for e in s['edges'])),s['spectator'])
    return d['type'],tuple(sorted((seed(d['positive']),seed(d['negative']))))

def poly(groups,d):
    out={}
    for sign,key in [(1,'positive'),(-1,'negative')]:
        s=d[key]
        if d['type']=='triangle':p=polynomial(groups,s['edge'],s['spectators'])
        else:
            a,b=s['edges'];p=times(times(polynomial(groups,a,()),polynomial(groups,b,())),onsite(groups[s['spectator']]))
        for w,c in p.items():add(out,w,sign*c)
    assert out and not orbit(out)
    return out

class Density(Embedding):
    exchange=Sector.exchange

def sector_density(kind,mask,records,published,new):
    f,extra,passive=(9,2,[1,4,7]) if kind=='bulk' else (6,0,[0,3,4])
    states,_=all_states(f,extra,passive,mask);em=Density(states,f,extra)
    indices=[i for i,r in enumerate(records) if r['kind']==kind and r['mask']==mask]
    cols={}
    for parity in [1,-1]:
        rays={r['key']:published[r['key']] for r in records if r['kind']==kind and r['mask']==mask and r['origin']=='published' and r['parity']==parity}
        if rays:
            sec=Sector(f,extra,passive,mask,parity,rays)
            cols.update((k,sec.vec[:,j]) for j,k in enumerate(sec.keys))
    em.keys=indices
    em.vec=np.column_stack([cols[r['key']] if r['origin']=='published' else new[r['key']] for r in (records[i] for i in indices)])
    return em,indices

def feature_bank(candidates,records,published,new):
    matrix=np.zeros((len(records),len(candidates)))
    for mask in range(8):
        em,indices=sector_density('bulk',mask,records,published,new)
        action={};seed_cache={}
        def act(edge):
            edge=tuple(edge)
            if edge not in action:
                a=np.zeros_like(em.vec)
                for src,dst,c in em.edge_steps(*edge):a[dst]+=c*em.vec[src]
                action[edge]=a
            return action[edge]
        def seed(kind,s):
            key=kind,json.dumps(s,sort_keys=True)
            if key not in seed_cache:
                if kind=='triangle':v=em.exchange(tuple(s['edge']),tuple(s['spectators']))
                else:
                    a,b=s['edges'];v=np.sum(act(a)*act(b)*em.occ[:,s['spectator'],None],axis=0)
                seed_cache[key]=v
            return seed_cache[key]
        for j,d in enumerate(candidates):matrix[indices,j]=seed(d['type'],d['positive'])-seed(d['type'],d['negative'])
    return matrix

def append_operator(blocks,d):
    out=[]
    for kind,mask,base,parts in blocks:
        if kind=='seam':op=sparse.csr_matrix(base.shape)
        else:
            states,_=all_states(9,2,[1,4,7],mask);em=Embedding(states)
            def seed(s):
                if d['type']=='triangle':return em.matrix(tuple(s['edge']),em.occ[:,s['spectators']].all(axis=1))
                a,b=s['edges'];return (em.matrix(tuple(a))@em.matrix(tuple(b))).multiply(em.occ[:,s['spectator'],None]).tocsr()
            op=seed(d['positive'])-seed(d['negative'])
            assert float(abs(op-op.T).max())<1e-12
        out.append((kind,mask,base,parts+[op]))
    return out

def ceiling(features,baseline,t):
    c=np.zeros(features.shape[1]);c[70]=-1
    lp=linprog(c,A_ub=-features,b_ub=baseline,bounds=[(None,None)]*len(c),method='highs')
    if not lp.success:return None,{'status':int(lp.status),'message':lp.message}
    dual=-lp.ineqlin.marginals
    return dual,{'status':0,'ceiling':t-lp.fun,'positive_multipliers':int(sum(dual>1e-10)),
        'cancellation_residual':float(max(abs(features.T@dual+c*-1)))}

def feasible(features,baseline,t):
    n=features.shape[1];c=np.r_[np.zeros(n),np.full(n,1e-7)];c[n+71:]=1
    A=np.zeros((len(baseline)+2*n,2*n));A[:len(baseline),:n]=-features;b=np.r_[baseline,np.zeros(2*n)]
    for j in range(n):A[len(baseline)+2*j,j]=1;A[len(baseline)+2*j,n+j]=-1;A[len(baseline)+2*j+1,j]=-1;A[len(baseline)+2*j+1,n+j]=-1
    bounds=[(None,None)]*70+[(.63-t,.63-t)]+[(None,None)]*(n-71)+[(0,None)]*n
    return linprog(c,A_ub=A,b_ub=b,bounds=bounds,method='highs',options={'dual_feasibility_tolerance':1e-9,'primal_feasibility_tolerance':1e-9})

def main():
    if not __debug__:raise RuntimeError('Assertions must be enabled.')
    ap=argparse.ArgumentParser();ap.add_argument('--rounds',type=int,default=2);ap.add_argument('--cuts-per-round',type=int,default=3);ap.add_argument('--batch',type=int,default=4);ap.add_argument('--seed',type=int,default=985052027);args=ap.parse_args()
    start=time.monotonic();blocks,t=make_full_blocks();r=np.load(HERE/'full_family_cuts.npz');features=r['matrix'];baseline=r['baseline']
    records=json.loads((HERE/'all_ray_records.json').read_text());archive=np.load(HERE/'prior_limit15_vectors.npz',allow_pickle=False);published={k:archive[k] for k in archive.files}
    nv=np.load(HERE/'new_spectral_rays.npz');new={k:nv[k] for k in nv.files}
    spec=json.loads((HERE/'prior_bulk.json').read_text());groups=tuple(tuple(tuple(p) for p in g) for g in spec['groups']);points=list(map(tuple,json.loads((HERE/'prior_bulk_parent.json').read_text())['points']))
    candidates=bank(groups,points)
    tri=json.loads((HERE/'offdiagonal_probe_q3.json').read_text())['top_directions'][0]
    products=json.loads((HERE/'gated_product_probe.json').read_text())['directions'][:3]
    selected=[{'type':'triangle','positive':tri['positive'],'negative':tri['negative']}]+[{'type':'product','positive':d['positive'],'negative':d['negative']} for d in products]
    known={canonical(d) for d in selected};history=[];rng=np.random.default_rng(args.seed);warm={};status='round_limit'
    for roundno in range(args.rounds):
        dual,summary=ceiling(features,baseline,t)
        if dual is None:status='unbounded_or_failed_ray_ceiling';history.append(summary);break
        matrix=feature_bank(candidates,records,published,new);prices=dual@matrix;chosen=[];aug=features
        for j in np.argsort(-abs(prices)):
            if canonical(candidates[j]) in known or abs(prices[j])<1e-9:continue
            trial=np.column_stack([aug,matrix[:,j]])
            if np.linalg.matrix_rank(trial,tol=1e-9)<=np.linalg.matrix_rank(aug,tol=1e-9):continue
            chosen.append(int(j));aug=trial
            if len(chosen)==args.batch:break
        batch=[]
        for j in chosen:
            d=candidates[j];p=poly(groups,d);known.add(canonical(d));selected.append(d);blocks=append_operator(blocks,d)
            batch.append({'bank_index':j,'price':float(prices[j]),'direction':d,'pauli_words':len(p),'exact_orbit_residual_words':0})
        features=aug
        entry={'round':roundno,'prior_ray_ceiling':summary,'priced_directions':len(candidates),'added':batch,'cuts':[]};history.append(entry)
        print(json.dumps({'stage':'pricing','round':roundno,'prior_ceiling':summary,'added':batch}),flush=True)
        if not batch:status='no_priced_escape';break
        for step in range(args.cuts_per_round):
            lp=feasible(features,baseline,t)
            if not lp.success:
                entry['cuts'].append({'step':step,'lp_status':int(lp.status),'message':lp.message});break
            x=lp.x[:features.shape[1]];rows=[];bs=[];checks=[];worst=0.;maxres=0.
            for kind,mask,base,parts in blocks:
                op=base+sum((c*p for c,p in zip(x,parts) if c),sparse.csr_matrix(base.shape))
                if op.nnz==0:continue
                key=(kind,mask)
                try:
                    vals,vecs=eigsh(op+sparse.eye(op.shape[0],format='csr'),k=min(2,op.shape[0]-1),which='SA',v0=warm.get(key,rng.standard_normal(op.shape[0])),tol=2e-8,ncv=min(60,op.shape[0]),maxiter=2500);vals-=1
                except ArpackNoConvergence as exc:
                    status='eigensolver_nonconvergence';checks.append({'kind':kind,'mask':mask,'error':str(exc)});break
                warm[key]=vecs[:,0];errs=np.linalg.norm(op@vecs-vecs*vals,axis=0);worst=min(worst,float(vals[0]));maxres=max(maxres,float(errs.max()))
                checks.append({'kind':kind,'mask':mask,'eigenvalues':vals.tolist(),'residuals':errs.tolist()})
                for v in vecs.T:
                    rows.append([float(v@(p@v)) for p in parts]);bs.append(float(v@(base@v)))
                    name=f'adaptive_{len(records):04d}';new[name]=v.copy();records.append({'origin':'new_float_ray','key':name,'kind':kind,'mask':mask,'parity':None})
            features=np.vstack([features,rows]);baseline=np.r_[baseline,bs]
            entry['cuts'].append({'step':step,'worst_eigenvalue':worst,'maximum_eigen_residual':maxres,'coefficients':x.tolist(),'checks':checks,'ray_count':len(records)})
            print(json.dumps({'stage':'cutting','round':roundno,'step':step,'minimum':worst,'max_residual':maxres,'ray_count':len(records)}),flush=True)
            if status=='eigensolver_nonconvergence':break
            if worst>=-1e-8 and maxres<1e-7:status='numerically_psd_candidate';break
        if status in ['numerically_psd_candidate','eigensolver_nonconvergence']:break
    dual,summary=ceiling(features,baseline,t)
    result={'status':status,'proof_status':'NO_EXACT_PSD_CERTIFICATE_OR_EXACT_OBSTRUCTION','target_g':.63,'target_h':.09,
            'seed':args.seed,'rounds_requested':args.rounds,'cuts_per_round':args.cuts_per_round,'batch':args.batch,
            'final_ray_ceiling':summary,'final_variable_count':features.shape[1],'final_ray_count':len(records),'history':history,'elapsed_seconds':time.monotonic()-start}
    (HERE/'adaptive_search.json').write_text(json.dumps(result,indent=2)+'\n')
    (HERE/'adaptive_selected_directions.json').write_text(json.dumps(selected,indent=2)+'\n')
    (HERE/'adaptive_ray_records.json').write_text(json.dumps(records,indent=2)+'\n')
    np.savez_compressed(HERE/'adaptive_ray_constraints.npz',matrix=features,baseline=baseline,dual=dual)
    used={records[i]['key'] for i in range(len(records)) if dual is not None and dual[i]>1e-10 and records[i]['origin']!='published'}
    np.savez_compressed(HERE/'adaptive_active_spectral_rays.npz',**{k:new[k] for k in used})
    print(json.dumps({k:v for k,v in result.items() if k!='history'}),flush=True)

if __name__=='__main__':main()
