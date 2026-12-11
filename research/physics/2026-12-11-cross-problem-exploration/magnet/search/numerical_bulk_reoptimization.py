"""Bounded floating-point PSD search in an enlarged 20-spin local family.

This program does not certify positivity. It reuses two selected reconstruction
routines from immutable public inputs and records eigensolver residuals.
Run with OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1.
"""
import argparse,ast,json,time
from collections import defaultdict
from fractions import Fraction as F
from functools import lru_cache
from itertools import product
from math import lcm
from pathlib import Path
import numpy as np
from scipy import sparse
from scipy.optimize import linprog
from scipy.sparse.linalg import eigsh,LinearOperator
from probe_new_offdiagonal import HERE,Sector,FACES_BULK,face_edges,groups_at
from prior_certificate import dot,onsite,times,add,local_atoms
from prior_mixed_cells import endpoints

def load_selected(path,names,namespace):
    tree=ast.parse(path.read_text());selected=[]
    for node in tree.body:
        if isinstance(node,(ast.FunctionDef,ast.ClassDef)) and node.name in names:selected.append(node)
    assert {n.name for n in selected}==set(names)
    exec(compile(ast.Module(body=selected,type_ignores=[]),str(path),'exec'),namespace)

def reconstruction_functions():
    ns=dict(defaultdict=defaultdict,F=F,lru_cache=lru_cache,product=product,lcm=lcm,np=np,sparse=sparse,
            DIMER_U=np.array([[0,1,0,0],[1,0,1,0],[-1,0,1,0],[0,0,0,1]],dtype=np.int64))
    load_selected(HERE/'prior_fusion.py',['mate','LocalPencil'],ns)
    qs=dict(F=F,lru_cache=lru_cache,product=product,np=np,add=add,dot=dot,onsite=onsite,endpoints=endpoints,BASE_ATOMS=local_atoms)
    load_selected(HERE/'prior_quadratic.py',['jordan','blocks_for','hop_poly','expanded_atoms'],qs)
    return ns['LocalPencil'],qs['expanded_atoms']

class Embedding:
    edge_steps=Sector.edge_steps
    def __init__(self,states,f=9,extra=2):
        self.f=f;self.extra=extra;self.states=states;self.steps={}
        self.lookup=np.full(1<<(2*f+extra),-1,dtype=np.int32);self.lookup[states]=np.arange(len(states))
        self.occ=np.column_stack([((states>>(2*j))&3)!=0 for j in range(f)])
        self.pattern=self.occ.astype(np.int16)@(1<<np.arange(f))
    def matrix(self,edge,gate=None):
        rr=[];cc=[];dd=[]
        for src,dst,c in self.edge_steps(*edge):
            vals=np.full(len(src),c)
            if gate is not None:vals*=gate[src]
            keep=abs(vals)>0
            rr.append(dst[keep]);cc.append(src[keep]);dd.append(vals[keep])
        if not dd:return sparse.csr_matrix((len(self.states),)*2)
        m=sparse.coo_matrix((np.concatenate(dd),(np.concatenate(rr),np.concatenate(cc))),shape=(len(self.states),)*2).tocsr()
        return m

def edge_from_bond(groups,bond):
    out=[]
    for end in bond:
        end=tuple(tuple(s) for s in end)
        owners=[j for j,g in enumerate(groups) if set(end)<=set(g)]
        assert len(owners)==1
        j=owners[0];side=3 if j>=9 else (2 if len(end)==2 else groups[j].index(end[0]))
        out.append((j,side))
    assert out[0][0]!=out[1][0]
    return out[0][0],out[1][0],out[0][1],out[1][1]

def build_inputs(cache):
    spec=json.loads((HERE/'prior_bulk.json').read_text());parent=json.loads((HERE/'prior_bulk_parent.json').read_text())
    groups=tuple(tuple(tuple(p) for p in g) for g in spec['groups'])
    mapping=[groups.index(g) for g in groups_at(parent['points'])]
    weights=json.loads((HERE/'prior_weights.json').read_text())
    # One formerly frozen direction and the three strongest new product directions.
    triangle=json.loads((HERE/'offdiagonal_probe_q3.json').read_text())['top_directions'][0]
    products=json.loads((HERE/'gated_product_probe.json').read_text())['directions'][:3]
    nvars=1+8+15+1+len(products)
    cache.mkdir(exist_ok=True)
    all_files=[cache/f'mask{m}_base.npz' for m in range(8)]
    if not all(p.exists() for p in all_files):
        LocalPencil,expanded=reconstruction_functions()
        parent_poly={};den=parent['rational_certificate']['denominator']
        for w,poly in zip(parent['rational_certificate']['numerators'],expanded(parent['points'],parent['extra'],parent['operators'])):
            for word,c in poly.items():add(parent_poly,word,F(w,den)*c)
        pencil=LocalPencil(parent_poly,{},declared_groups=groups)
        assert pencil.passive==[1,4,7]
        table=np.zeros((len(spec['bonds'])+1,512),dtype=np.int64);patterns=np.arange(512)
        for value,e1,m1,e2,m2 in spec['terms']:
            table[e1,patterns&m1==m1]+=value;table[e2,patterns&m2==m2]-=value
        for mask in range(8):
            start=time.monotonic();states,z=pencil.states(mask);_,(mat,_)=pencil.matrices(mask)
            norm=np.sqrt((1+z%2).astype(np.float64));base=mat.astype(float)/pencil.den[0]
            base=base.multiply(1/norm[:,None]).multiply(1/norm[None,:]).tocsr()
            em=Embedding(states);parts=[base]
            parts.append(sparse.diags(table[0,em.pattern]/spec['denominator']))
            for j,bond in enumerate(spec['bonds'],1):
                gate=table[j,em.pattern]/spec['denominator']
                if np.any(gate):parts.append(em.matrix(edge_from_bond(groups,bond),gate))
                em.steps.clear()
            base=sum(parts,sparse.csr_matrix(base.shape));base.eliminate_zeros()
            asym=float(abs(base-base.T).max());assert asym<1e-12
            sparse.save_npz(all_files[mask],base)
            np.save(cache/f'mask{mask}_states.npy',states)
            print(json.dumps({'stage':'base_rebuilt','mask':mask,'dimension':len(states),'nnz':base.nnz,'asymmetry':asym,'seconds':time.monotonic()-start}),flush=True)
    blocks=[]
    for mask in range(8):
        base=sparse.load_npz(all_files[mask]);states=np.load(cache/f'mask{mask}_states.npy');em=Embedding(states)
        parts=[]
        # d/dg of the single-bulk correction used in #505; orbit sum exactly B.
        p=sparse.csr_matrix(base.shape)
        for face in FACES_BULK:
            es=face_edges(groups,face);p+=em.matrix(es[0])*(2/3)+em.matrix(es[1])*(1/3)
        parts.append(p)
        parts.extend(sparse.diags(em.occ[:,i].astype(float)-em.occ[:,8]) for i in range(8))
        for left,right in weights['pairs']:
            q=em.occ[:,[mapping[i] for i in left]].all(axis=1).astype(float)-em.occ[:,[mapping[i] for i in right]].all(axis=1)
            parts.append(sparse.diags(q))
        def marked_triangle(d):return em.matrix(tuple(d['edge']),em.occ[:,d['spectators']].all(axis=1))
        parts.append(marked_triangle(triangle['positive'])-marked_triangle(triangle['negative']))
        def marked_product(d):
            a,b=map(tuple,d['edges']);m=em.matrix(a)@em.matrix(b)
            return m.multiply(em.occ[:,d['spectator'],None]).tocsr()
        for d in products:parts.append(marked_product(d['positive'])-marked_product(d['negative']))
        assert len(parts)==nvars
        parts=[m.tocsr() for m in parts]
        assert all(float(abs(m-m.T).max())<1e-12 for m in parts)
        blocks.append((mask,base,parts))
    x=np.zeros(nvars);x[0]=weights['g_numerator']/weights['g_denominator']-float(F(spec['coupling']))
    x[1:9]=np.array(weights['sites'][:8])/weights['grid'];x[9:24]=np.array(weights['internal'])/weights['grid']
    # Eliminating y8 imposes zero total charge, adding +1e-6 Q8 to #505's
    # published positive local operator. Thus this initial point is a check.
    return blocks,x,float(F(spec['coupling']))

def main():
    if not __debug__:
        raise RuntimeError("Run with assertions enabled; Python -O is not accepted.")
    ap=argparse.ArgumentParser();ap.add_argument('--steps',type=int,default=10);ap.add_argument('--seed',type=int,default=985052026)
    ap.add_argument('--cache',type=Path,default=HERE/'numeric_bulk_cache');ap.add_argument('--output',type=Path,default=HERE/'bulk_reoptimization.json')
    args=ap.parse_args();start=time.monotonic();blocks,x,t=build_inputs(args.cache)
    rng=np.random.default_rng(args.seed);warm={};cuts=[];rhs=[];history=[];best=None
    for step in range(args.steps+1):
        mins=[];res=[];records=[]
        for mask,base,parts in blocks:
            op=base+sum((c*m for c,m in zip(x,parts) if c),sparse.csr_matrix(base.shape))
            vals,vecs=eigsh(op+sparse.eye(op.shape[0],format='csr'),k=2,which='SA',v0=warm.get(mask,rng.standard_normal(base.shape[0])),tol=1e-8,maxiter=3000,ncv=60)
            vals-=1
            warm[mask]=vecs[:,0];errs=np.linalg.norm(op@vecs-vecs*vals,axis=0)
            mins.append(float(vals[0]));res.extend(errs.tolist())
            for vec in vecs.T:
                cuts.append([-float(vec@(m@vec)) for m in parts]);rhs.append(float(vec@(base@vec)))
            records.append({'mask':mask,'eigenvalues':vals.tolist(),'residuals':errs.tolist()})
        rec={'step':step,'g':t+x[0],'minimum_eigenvalue':min(mins),'max_eigen_residual':max(res),'coefficients':x.tolist(),'blocks':records}
        history.append(rec)
        print(json.dumps({k:rec[k] for k in ['step','g','minimum_eigenvalue','max_eigen_residual']}),flush=True)
        if min(mins)>-1e-8 and (best is None or rec['g']>best['g']):best=rec
        if step==args.steps:break
        obj=np.zeros(len(x));obj[0]=-1
        bounds=[(-.0001,.02)]+[(-.2,.2)]*8+[(-.5,.5)]*15+[(-.5,.5)]*(len(x)-24)
        lp=linprog(obj,A_ub=np.asarray(cuts),b_ub=np.asarray(rhs),bounds=bounds,method='highs')
        assert lp.success,lp.message
        # The LP is only an outer relaxation. Mixing limits jumps between cuts.
        x=.4*x+.6*lp.x
    output={'status':'floating_search_only_no_exact_psd_certificate','seed':args.seed,'steps':args.steps,
            'bound_constraints':'g-t in [-.0001,.02], site charges +/- .2, all other coefficients +/- .5',
            'base_coupling':t,'best_numerically_psd':best,'history':history,'elapsed_seconds':time.monotonic()-start}
    args.output.write_text(json.dumps(output,indent=2)+'\n')

if __name__=='__main__':main()
