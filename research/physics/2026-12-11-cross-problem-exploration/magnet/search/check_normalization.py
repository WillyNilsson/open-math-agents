"""Cross-check normalized exchange matrices against integer Pauli construction."""
import json
import numpy as np
from numerical_bulk_reoptimization import reconstruction_functions,Embedding,edge_from_bond,HERE
from probe_new_offdiagonal import all_states
from prior_certificate import dot

def main():
    if not __debug__:raise RuntimeError('Assertions must be enabled.')
    spec=json.loads((HERE/'prior_bulk.json').read_text())
    groups=tuple(tuple(tuple(p) for p in g) for g in spec['groups'])
    LocalPencil,_=reconstruction_functions();states,_=all_states(9,2,[1,4,7],0)
    em=Embedding(states);rows=[]
    for i in [0,5,20,50,100,150,199,len(spec['bonds'])-1]:
        left,right=(tuple(tuple(a) for a in end) for end in spec['bonds'][i])
        op=LocalPencil(dot(left,right),{},declared_groups=groups)
        op.active=[0,2,3,5,6,8];op.passive=[1,4,7]
        ids,z=op.states(0);assert np.array_equal(ids,states)
        _,(matrix,_)=op.matrices(0);norm=np.sqrt((1+z%2).astype(np.float64))
        integer_version=(matrix.astype(float)/op.den[0]).multiply(1/norm[:,None]).multiply(1/norm[None,:]).tocsr()
        direct=em.matrix(edge_from_bond(groups,spec['bonds'][i]))
        error=float(abs(integer_version-direct).max());assert error<1e-14
        rows.append({'bond_index':i,'maximum_error':error})
    result={'status':'floating_normalization_crosscheck_pass','rows':rows,'max_error':max(r['maximum_error'] for r in rows),
            'scope':'Independent exact-integer versus direct normalized two-spin matrices, mask zero, selected bonds'}
    (HERE/'normalization_crosscheck.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps(result,indent=2))

if __name__=='__main__':main()
