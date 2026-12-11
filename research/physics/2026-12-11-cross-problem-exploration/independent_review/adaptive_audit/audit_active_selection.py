"""Bounded active-ray/basis audit. This does NOT verify an exact separator.

No numerical search is performed. Exact integer ray proposals are reconstructed
and fingerprinted, but no operator expectation row is represented as exact.
"""
import argparse
from collections import Counter
from hashlib import sha256
import json
from pathlib import Path
import numpy as np


def states_for(kind,mask):
    f,extra,passive=(9,2,[1,4,7]) if kind=='bulk' else (6,0,[0,3,4])
    states=np.arange(1<<(2*f+extra),dtype=np.int32)
    mag=np.zeros(len(states),dtype=np.int8)
    z=np.zeros(len(states),dtype=np.int8)
    occ=np.zeros(len(states),dtype=np.int8)
    keep=np.ones(len(states),dtype=bool)
    for j in range(f):
        code=(states>>(2*j))&3
        mag+=np.array([0,2,0,-2],dtype=np.int8)[code]
        z+=(code==0)|(code==2)
        occ+=code!=0
        if j in passive:keep&=(code!=0)==bool(mask&(1<<passive.index(j)))
    for j in range(extra):mag+=1-2*((states>>(2*f+j))&1)
    keep&=(mag==0)&(occ!=0)
    return states[keep],z[keep],occ[keep],f,extra


def expand_published(raw,states,f,extra,parity):
    flipped=states.copy();sign=np.ones(len(states),dtype=np.int8)
    for j in range(f):
        c=(states>>(2*j))&3
        flipped^=(c&1)<<(2*j+1)
        sign[c==0]*=-1
    flipped^=((1<<extra)-1)<<(2*f)
    perm=np.searchsorted(states,flipped)
    assert np.array_equal(states[perm],flipped)
    ix=np.arange(len(states));pairs=ix[ix<perm];fixed=ix[ix==perm]
    reps=np.r_[pairs,fixed[sign[fixed]==parity]]
    assert len(raw)==len(reps) and raw.dtype.kind in 'iu'
    result=np.zeros(len(states),dtype=np.int64)
    result[reps]=raw
    result[perm[pairs]]=parity*sign[pairs]*raw[:len(pairs)].astype(np.int64)
    return result


def integer_hash(a):
    return sha256(np.asarray(a,dtype='<i8').tobytes()).hexdigest()


def main():
    if not __debug__:raise RuntimeError('Assertions must be enabled')
    ap=argparse.ArgumentParser();ap.add_argument('--input-dir',type=Path,required=True)
    ap.add_argument('--output',type=Path,default=Path(__file__).with_name('active_selection_audit.json'))
    args=ap.parse_args();root=args.input_dir
    records=json.loads((root/'adaptive_ray_records.json').read_text())
    arrays=np.load(root/'adaptive_ray_constraints.npz',allow_pickle=False)
    published=np.load(root/'prior_limit15_vectors.npz',allow_pickle=False)
    new=np.load(root/'adaptive_active_spectral_rays.npz',allow_pickle=False)
    matrix,baseline,dual=(arrays[k] for k in ('matrix','baseline','dual'))
    assert matrix.shape==(367,87) and baseline.shape==dual.shape==(367,)
    active=np.flatnonzero(dual>1e-10)
    assert len(active)==87
    new_keys={records[i]['key'] for i in active if records[i]['origin']!='published'}
    assert new_keys==set(new.files) and len(new_keys)==38
    cached={};out=[];grid=1<<24
    for i in active:
        rec=records[int(i)];key=(rec['kind'],rec['mask'])
        if key not in cached:cached[key]=states_for(*key)
        states,z,occ,f,extra=cached[key];norms=(1+z%2).astype(np.int64)
        if rec['origin']=='published':
            proposed=expand_published(published[rec['key']],states,f,extra,rec['parity'])
            normalizer='sum(norm_s*w_s^2*occupied_dimers_s)/f'
        else:
            v=new[rec['key']]
            assert v.dtype==np.dtype('float64') and v.shape==states.shape and np.isfinite(v).all()
            proposed=np.rint(v/np.sqrt(norms)*grid).astype(np.int64)
            normalizer='2^48'
        assert np.any(proposed)
        squared_norm=sum(int(n)*int(w)**2 for n,w in zip(norms,proposed))
        triplet_sum=sum(int(n)*int(w)**2*int(o) for n,w,o in zip(norms,proposed,occ))
        assert squared_norm>0 and triplet_sum>0
        out.append({**rec,'row_index':int(i),'dimension':len(states),
                    'dual_weight_float':float(dual[i]),'state_order_sha256':integer_hash(states),
                    'integer_ray_sha256':integer_hash(proposed),'maximum_integer_magnitude':int(abs(proposed).max()),
                    'exact_basis_squared_norm':str(squared_norm),'exact_triplet_weighted_norm':str(triplet_sum),
                    'row_normalizer':normalizer,'complete_dimers':f,
                    'proposal_rule':'original integer parity expansion' if rec['origin']=='published' else 'round(2^24 * normalized_float_coordinate / sqrt(1+z_mod_2))'})
    target=np.zeros(87);target[70]=-1
    residual=float(np.max(abs(matrix.T@dual-target)))
    t=153951/250000
    files=['adaptive_search.json','adaptive_ray_constraints.npz','adaptive_ray_records.json',
           'adaptive_active_spectral_rays.npz','adaptive_selected_directions.json',
           'prior_limit15_vectors.npz','prior_bulk.json','prior_bulk_parent.json','prior_weights.json',
           'prior_fusion.py','prior_quadratic.py','full_family_search.py','adaptive_pricing_search.py']
    hashes={name:sha256((root/name).read_bytes()).hexdigest() for name in files}
    result={'status':'NO_EXACT_SEPARATOR','operation':'Read-only active selection and basis audit; no search',
            'feature_shape':list(matrix.shape),'active_rays':len(active),
            'active_origins':dict(Counter(r['origin'] for r in out)),
            'numerical_only':{'ceiling':t+float(dual@baseline),'cancellation_residual':residual,
                              'minimum_active_multiplier':float(dual[active].min()),
                              'active_matrix_condition_2':float(np.linalg.cond(matrix[active].T)),
                              'target_gap':.63-(t+float(dual@baseline))},
            'exact_basis':'b_s = 2^(-floor(z_s/2)) tensor_product(DIMER_U columns and physical singleton basis); norm_squared(b_s)=1+z_s mod 2',
            'DIMER_U_rows':[[0,1,0,0],[1,0,1,0],[-1,0,1,0],[0,0,0,1]],
            'integer_proposals_are_actual_vectors':True,'exact_operator_expectations_recomputed':False,
            'exact_dual_cancellation_verified':False,'exact_upper_bound_verified':False,
            'input_sha256':hashes,'audit_script_sha256':sha256(Path(__file__).read_bytes()).hexdigest(),
            'active_selection':out}
    args.output.write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps({k:v for k,v in result.items() if k not in ['active_selection','input_sha256','DIMER_U_rows']},indent=2))


if __name__=='__main__':main()
