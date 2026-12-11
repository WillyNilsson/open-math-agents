"""Bounded numerical exploration; this is not an exact positivity certificate.

Matrix constructor adapted without edits from Denis Titov's public code at
aa5f23e340e59e99b2567847d2fab73d1ba887b1, problem-98-mixed/mixed_cells.py.
Only new point sets and diagnostics are supplied here. No benchmark is scored.
"""
import argparse
import json
import time
from pathlib import Path
import numpy as np
from scipy import sparse
from scipy.sparse.linalg import eigsh
from prior_mixed_cells import Mixed, apices, endpoints

SQUARE=[(0,0,0),(1,0,0),(1,1,0),(0,1,0)]
SHAPES={
    'cube8': SQUARE+[(u,v,1) for u,v,_ in SQUARE],
    'hinge7': SQUARE+[(0,0,1),(1,0,1),(0,1,1)],
    'three_layer8': SQUARE+[(0,0,1),(1,0,1),(0,0,-1),(1,0,-1)],
    'cross9': SQUARE+[(0,0,1),(1,0,1),(2,0,1),(1,1,1),(1,-1,1)],
}

def spectrum(cell, weights, seed):
    op=sum((w*m for w,m in zip(weights,cell.parts) if w),sparse.csr_matrix((cell.dim,cell.dim)))
    vals,vecs=eigsh(op,k=3,which='SA',tol=2e-10,v0=np.random.default_rng(seed).standard_normal(cell.dim))
    residuals=np.linalg.norm(op@vecs-vecs*vals,axis=0)
    return {'eigenvalues':vals.tolist(),'eigen_residuals':residuals.tolist(),
            'asymmetry_max':float(abs(op-op.T).max())}

def main():
    if not __debug__:
        raise RuntimeError("Run with assertions enabled; Python -O is not accepted.")
    p=argparse.ArgumentParser();p.add_argument('shape',choices=SHAPES);p.add_argument('--steps',type=int,default=50)
    p.add_argument('--tips',type=int,default=0);p.add_argument('--seed',type=int,default=9282026)
    p.add_argument('--output',type=Path,required=True);a=p.parse_args()
    points=SHAPES[a.shape]
    all_sites={s for c in points for s in endpoints(c)}
    tips=sorted({s for c in points for s in apices(c)}-all_sites)[:a.tips]
    t=time.monotonic();cell=Mixed(points,tips,overlap=True)
    cats=np.array(cell.orbits)
    initial=np.zeros(len(cell.parts));initial[cats=='q']=1/len(points)
    initial[cats=='p']=2*.63/sum(cats=='p');initial[cats=='v']=.09/sum(cats=='v')
    before=spectrum(cell,initial,a.seed)
    print(json.dumps({'stage':'initial','shape':a.shape,'dim':cell.dim,'operators':len(cell.parts),'target_spectrum':before}),flush=True)
    opt=cell.optimize(a.steps,seed=a.seed)
    final=spectrum(cell,np.array(opt['weights']),a.seed+1)
    result={'status':'floating_point_exploration_only','seed':a.seed,'steps_requested':a.steps,
            'source_commit':'aa5f23e340e59e99b2567847d2fab73d1ba887b1',
            'target_g':.63,'target_h':.09,'shape':a.shape,'physical_spins':cell.physical,
            'basis':'central magnetization; local all-singlet columns excluded',
            'initial_target_spectrum':before,'optimization':opt,'final_spectrum':final,
            'elapsed_seconds':time.monotonic()-t,
            'cautions':['Eigenvalues and optimizer are floating point, not exact positivity.',
                        'Orbit identities for a final certificate must be checked on physical Pauli words.',
                        'LP upper value bounds the chosen cut relaxation only; not a physical phase boundary.',
                        'No result on a finite fragment alone establishes the full target.']}
    a.output.write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps({'stage':'completed','shape':a.shape,'lower_numeric':opt['lower'],'upper_cut_lp':opt['upper'],
                      'dim':cell.dim,'iterations':opt['iterations'],'final_spectrum':final,'elapsed':result['elapsed_seconds']}),flush=True)

if __name__=='__main__':main()
