"""Bounded necessary-ray/negative-spectrum cuts for the enlarged #505 family.

All 70 old free variables are retained, plus four extra bulk directions.
The coupling is fixed to .63 in the feasibility search. Results are numerical
and do not certify PSD or an all-volume ground-state theorem.
"""
import argparse,json,time,re
import numpy as np
from scipy import sparse
from scipy.optimize import linprog
from scipy.sparse.linalg import eigsh,ArpackNoConvergence
from probe_new_offdiagonal import (HERE,Sector,all_states,groups_at,face_edges,
    FACE_ENDS,FACES_BULK,SEAM_POINTS)
from numerical_bulk_reoptimization import Embedding,build_inputs

def make_full_blocks():
    bulk,_,t=build_inputs(HERE/'numeric_bulk_cache');bm={m:(a,p) for m,a,p in bulk}
    spec=json.loads((HERE/'prior_bulk.json').read_text());parent=json.loads((HERE/'prior_bulk_parent.json').read_text())
    weights=json.loads((HERE/'prior_weights.json').read_text());bg=tuple(tuple(tuple(p) for p in g) for g in spec['groups'])
    mapping=[bg.index(g) for g in groups_at(parent['points'])];sg=groups_at(SEAM_POINTS)
    result=[]
    for kind,groups,faces,f,extra,passive in [('seam',sg,[SEAM_POINTS[:4],SEAM_POINTS[4:]+SEAM_POINTS[2:4]],6,0,[0,3,4]),('bulk',bg,FACES_BULK,9,2,[1,4,7])]:
        for mask in range(8):
            states,_=all_states(f,extra,passive,mask);em=Embedding(states,f,extra);n=len(states)
            zero=sparse.csr_matrix((n,n));parts=[];small=kind=='seam';sign=-1 if small else 1
            base=zero if small else bm[mask][0]
            parts.extend(zero if small else sparse.diags(em.occ[:,i].astype(float)-em.occ[:,8]) for i in range(8))
            fix=[[groups.index(g) for g in groups_at(face)] for face in faces]
            for pattern in range(1,16):
                values=np.zeros(n)
                for ids in fix:
                    bits=em.occ[:,ids].astype(np.int16)@(1<<np.arange(4));values+=(bits==pattern)*sign/2
                parts.append(sparse.diags(values))
            ops=[face_edges(groups,face) for face in faces]
            for j in range(8):parts.append(sign/2*sum((em.matrix(op[j]) for op in ops),zero))
            for j,ends in enumerate(FACE_ENDS):
                u,v=sorted(set(range(4))-set(ends))
                for mark in [(u,),(v,),(u,v)]:
                    pieces=[]
                    for ids,op in zip(fix,ops):pieces.append(em.matrix(op[j],em.occ[:,[ids[k] for k in mark]].all(axis=1)))
                    parts.append(sign/2*sum(pieces,zero))
            for left,right in weights['pairs']:
                parts.append(zero if small else sparse.diags(em.occ[:,[mapping[i] for i in left]].all(axis=1).astype(float)-em.occ[:,[mapping[i] for i in right]].all(axis=1)))
            parts.append((2/3)*(em.matrix(ops[0][0])+em.matrix(ops[0][1])+em.matrix(ops[1][0])) if small else zero)
            parts.extend([zero]*4 if small else bm[mask][1][24:])
            assert len(parts)==75
            parts=[p.tocsr() for p in parts]
            assert all(float(abs(p-p.T).max())<1e-12 for p in parts)
            result.append((kind,mask,base,parts))
    return result,t

def main():
    if not __debug__:
        raise RuntimeError("Run with assertions enabled; Python -O is not accepted.")
    ap=argparse.ArgumentParser();ap.add_argument('--steps',type=int,default=8);ap.add_argument('--seed',type=int,default=985052026)
    ap.add_argument('--output',type=str,default='full_family_search.json');args=ap.parse_args();start=time.monotonic()
    blocks,t=make_full_blocks();rays=np.load(HERE/'existing_ray_constraints.npz');features=rays['matrix'];baseline=rays['baseline']
    # Match the individually rebuilt operator matrices against all existing rays.
    archive=np.load(HERE/'prior_limit15_vectors.npz',allow_pickle=False);keys=list(archive.files);maxcheck=0.
    for kind,mask,base,parts in blocks:
        for parity,tag in [(1,'p'),(-1,'m')]:
            selected={k:archive[k] for k in keys if k.startswith(f'{kind}{mask}{tag}_')}
            if not selected:continue
            f,extra,passive=(6,0,[0,3,4]) if kind=='seam' else (9,2,[1,4,7])
            sec=Sector(f,extra,passive,mask,parity,selected)
            calc=np.column_stack([np.sum(sec.vec*(p@sec.vec),axis=0) for p in parts])
            compare=features[[keys.index(k) for k in sec.keys]]
            maxcheck=max(maxcheck,float(abs(calc-compare).max()))
    assert maxcheck<1e-11
    cuts=list(-features);rhs=list(baseline);rng=np.random.default_rng(args.seed);warm={};history=[];status='step_limit'
    ray_records=[];saved_vectors={}
    for key in keys:
        match=re.match(r'(bulk|seam)([0-7])([pm])_',key);assert match
        ray_records.append({'origin':'published','key':key,'kind':match[1],'mask':int(match[2]),'parity':1 if match[3]=='p' else -1})
    for step in range(args.steps):
        # L1 minimizes all new directions; tiny old-coordinate penalty breaks
        # degeneracy without imposing a physical conclusion.
        n=75;objective=np.r_[np.zeros(n),np.full(n,1e-7)];objective[n+71:]=1
        A=np.zeros((len(cuts)+2*n,2*n));A[:len(cuts),:n]=cuts;b=np.r_[rhs,np.zeros(2*n)]
        for j in range(n):A[len(cuts)+2*j,j]=1;A[len(cuts)+2*j,n+j]=-1;A[len(cuts)+2*j+1,j]=-1;A[len(cuts)+2*j+1,n+j]=-1
        bounds=[(-2,2)]*70+[(.63-t,.63-t)]+[(-.5,.5)]*4+[(0,None)]*n
        lp=linprog(objective,A_ub=A,b_ub=b,bounds=bounds,method='highs',options={'dual_feasibility_tolerance':1e-9,'primal_feasibility_tolerance':1e-9})
        if not lp.success:
            status='bounded_ray_lp_infeasible' if lp.status==2 else 'lp_failed'
            history.append({'step':step,'lp_status':int(lp.status),'message':lp.message});break
        x=lp.x[:n];checks=[];worst=0.;maxres=0.
        for kind,mask,base,parts in blocks:
            op=base+sum((c*p for c,p in zip(x,parts) if c),sparse.csr_matrix(base.shape))
            if op.nnz==0:continue
            key=(kind,mask);initial=warm.get(key,rng.standard_normal(op.shape[0]))
            try:
                vals,vecs=eigsh(op+sparse.eye(op.shape[0],format='csr'),k=min(2,op.shape[0]-1),which='SA',v0=initial,tol=2e-8,ncv=min(60,op.shape[0]),maxiter=2500)
                vals-=1
            except ArpackNoConvergence as exc:
                status='eigensolver_nonconvergence';checks.append({'kind':kind,'mask':mask,'error':str(exc)});break
            warm[key]=vecs[:,0];errs=np.linalg.norm(op@vecs-vecs*vals,axis=0)
            worst=min(worst,float(vals[0]));maxres=max(maxres,float(errs.max()))
            checks.append({'kind':kind,'mask':mask,'dimension':op.shape[0],'eigenvalues':vals.tolist(),'residuals':errs.tolist()})
            for vec in vecs.T:
                cuts.append([-float(vec@(p@vec)) for p in parts]);rhs.append(float(vec@(base@vec)))
                name=f'cut_{len(ray_records):04d}';saved_vectors[name]=vec.copy()
                ray_records.append({'origin':'new_float_ray','key':name,'kind':kind,'mask':mask,'parity':None})
        record={'step':step,'target_g':.63,'worst_eigenvalue':worst,'maximum_eigen_residual':maxres,
            'lp_max_violation':float(max(A@lp.x-b)),'new_coefficients':x[71:].tolist(),'all_coefficients':x.tolist(),'checks':checks,'constraint_count':len(cuts)}
        history.append(record)
        print(json.dumps({k:v for k,v in record.items() if k not in ['all_coefficients','checks']}),flush=True)
        if status=='eigensolver_nonconvergence':break
        if worst>=-1e-8 and maxres<1e-7:status='numerically_psd_candidate';break
    cuts=np.asarray(cuts);rhs=np.asarray(rhs)
    free=linprog(np.zeros(75),A_ub=cuts,b_ub=rhs,bounds=[(None,None)]*70+[(.63-t,.63-t)]+[(None,None)]*4,method='highs')
    objective=np.zeros(75);objective[70]=-1
    ceiling=linprog(objective,A_ub=cuts,b_ub=rhs,bounds=[(None,None)]*75,method='highs')
    unrestricted={'fixed_target_status':int(free.status),'fixed_target_message':free.message,'ceiling_status':int(ceiling.status)}
    multipliers=np.zeros(len(cuts))
    if ceiling.success:
        multipliers=-ceiling.ineqlin.marginals
        unrestricted.update(numerical_ceiling=t-ceiling.fun,minimum_multiplier=float(multipliers.min()),
            positive_multipliers=int(sum(multipliers>1e-10)),
            cancellation_error=float(max(abs(cuts.T@(-multipliers)-objective))))
    np.savez_compressed(HERE/'full_family_cuts.npz',matrix=-cuts,baseline=rhs,dual=multipliers)
    np.savez_compressed(HERE/'new_spectral_rays.npz',**saved_vectors)
    (HERE/'all_ray_records.json').write_text(json.dumps(ray_records,indent=2)+'\n')
    result={'status':status,'proof_status':'NO_EXACT_PSD_CERTIFICATE','target_g':.63,'target_h':.09,'seed':args.seed,
            'maximum_rebuilt_ray_feature_error':maxcheck,'coefficient_bounds':'Old free coordinates [-2,2], four new coordinates [-.5,.5]',
            'unrestricted_ray_relaxation':unrestricted,'history':history,'elapsed_seconds':time.monotonic()-start}
    (HERE/args.output).write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps({k:v for k,v in result.items() if k!='history'}),flush=True)

if __name__=='__main__':main()
