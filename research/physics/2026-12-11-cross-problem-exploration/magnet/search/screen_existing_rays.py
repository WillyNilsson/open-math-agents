"""Necessary-condition LP using all 71 published rays, not a PSD test."""
import json,time
import numpy as np
from scipy.optimize import linprog
from scipy import sparse
from probe_new_offdiagonal import HERE,Sector
from numerical_bulk_reoptimization import build_inputs

def main():
    if not __debug__:
        raise RuntimeError("Run with assertions enabled; Python -O is not accepted.")
    start=time.monotonic();blocks,_,t=build_inputs(HERE/'numeric_bulk_cache')
    blockmap={m:(a,p) for m,a,p in blocks}
    z=np.load(HERE/'prior_limit15_vectors.npz',allow_pickle=False);keys=list(z.files)
    old=np.load(HERE/'dual_feature_matrix.npz')['matrix'].T
    b=np.zeros(71);new=np.zeros((71,4))
    for mask,(base,parts) in blockmap.items():
        for parity,tag in [(1,'p'),(-1,'m')]:
            rays={k:z[k] for k in keys if k.startswith(f'bulk{mask}{tag}_')}
            if not rays:continue
            sec=Sector(9,2,[1,4,7],mask,parity,rays);v=sec.vec
            bs=np.sum(v*(base@v),axis=0)
            ns=np.column_stack([np.sum(v*(p@v),axis=0) for p in parts[24:]])
            for j,k in enumerate(sec.keys):i=keys.index(k);b[i]=bs[j];new[i]=ns[j]
    target=.63-t
    old_only=linprog(np.zeros(71),A_ub=-old,b_ub=b,bounds=[(None,None)]*70+[(target,target)],method='highs')
    allfeatures=np.column_stack([old,new]);objective=np.zeros(79);objective[75:]=1
    # Four additional variables bound the absolute magnitudes of new coefficients.
    ineq=np.zeros((71+8,79));ineq[:71,:75]=-allfeatures;rhs=np.r_[b,np.zeros(8)]
    for j in range(4):
        ineq[71+2*j,71+j]=1;ineq[71+2*j,75+j]=-1
        ineq[72+2*j,71+j]=-1;ineq[72+2*j,75+j]=-1
    lp=linprog(objective,A_ub=ineq,b_ub=rhs,bounds=[(None,None)]*70+[(target,target)]+[(None,None)]*4+[(0,None)]*4,method='highs')
    result={'status':'floating_necessary_constraint_screen_only','target_g':.63,'rays':71,
        'old_family_lp_status':int(old_only.status),'old_family_message':old_only.message,
        'enlarged_lp_status':int(lp.status),'enlarged_message':lp.message,
        'elapsed_seconds':time.monotonic()-start}
    if lp.success:
        result.update(minimum_new_l1=lp.fun,new_coefficients=lp.x[71:75].tolist(),
            max_old_absolute_coefficient=float(max(abs(lp.x[:70]))),
            max_inequality_violation=float(max(ineq@lp.x-rhs)),coefficients=lp.x[:75].tolist())
    weights=np.load(HERE/'dual_feature_matrix.npz')['weights']
    result['reconstructed_old_ceiling']=float(t+weights@b)
    result['new_direction_slopes']=(weights@new).tolist()
    np.savez_compressed(HERE/'existing_ray_constraints.npz',matrix=allfeatures,baseline=b,keys=np.array(keys))
    (HERE/'existing_ray_screen.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps({k:v for k,v in result.items() if k!='coefficients'},indent=2))

if __name__=='__main__':main()
