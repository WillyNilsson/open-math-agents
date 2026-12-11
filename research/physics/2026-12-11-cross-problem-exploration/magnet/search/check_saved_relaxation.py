"""Fast numerical audit of the archived necessary-ray functional.

Requires NumPy only.  It does not rebuild physical operators, solve a new
optimization problem, or claim an exact separating/PSD certificate.
"""
import json
from pathlib import Path
import numpy as np

def main():
    if not __debug__:raise RuntimeError('Assertions must be enabled.')
    root=Path(__file__).resolve().parent
    archive=np.load(root/'adaptive_ray_constraints.npz',allow_pickle=False)
    features,baseline,dual=(archive[k] for k in ('matrix','baseline','dual'))
    report=json.loads((root/'adaptive_search.json').read_text())
    records=json.loads((root/'adaptive_ray_records.json').read_text())
    directions=json.loads((root/'adaptive_selected_directions.json').read_text())
    assert features.shape==(367,87) and baseline.shape==dual.shape==(367,)
    assert len(records)==367 and len(directions)==16
    assert all(np.isfinite(a).all() for a in (features,baseline,dual))
    assert float(dual.min())>=0
    target=np.zeros(87);target[70]=-1
    residual=float(np.max(np.abs(features.T@dual-target)))
    ceiling=153951/250000+float(dual@baseline)
    expected=report['final_ray_ceiling']['ceiling']
    assert residual<1e-8 and abs(ceiling-expected)<1e-9
    active=np.flatnonzero(dual>1e-10)
    assert len(active)==87
    vectors=np.load(root/'adaptive_active_spectral_rays.npz',allow_pickle=False)
    wanted={records[int(i)]['key'] for i in active if records[int(i)]['origin']!='published'}
    assert set(vectors.files)==wanted
    maximum_norm_error=0.
    for key in vectors.files:
        v=vectors[key]
        assert v.ndim==1 and np.isfinite(v).all()
        maximum_norm_error=max(maximum_norm_error,abs(float(v@v)-1))
    assert maximum_norm_error<1e-8
    result={'status':'numerical_archive_checks_pass','variables':87,'necessary_rays':367,
            'active_multipliers':87,'active_float_vectors':len(vectors.files),
            'active_published_integer_rays':87-len(vectors.files),
            'numerical_ray_ceiling':ceiling,'maximum_cancellation_residual':residual,
            'maximum_float_vector_norm_error':maximum_norm_error,
            'scope':'Floating archive consistency only; no physical-operator reconstruction, exact separation, or PSD assertion.'}
    (root/'saved_relaxation_check.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps(result,indent=2))

if __name__=='__main__':main()
