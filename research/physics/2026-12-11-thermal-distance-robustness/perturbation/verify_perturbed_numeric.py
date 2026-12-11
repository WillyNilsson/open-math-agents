#!/usr/bin/env python3
"""Independent full-matrix diagnostics, not substitutes for Lean proofs.

Test actual Gibbs matrices and literal matrix exponentials after noncommuting
nearest-neighbor parity-preserving perturbations. No private checker is used.
"""
from __future__ import annotations
import json, math, os
from pathlib import Path
os.environ.setdefault('OPENBLAS_NUM_THREADS', '1')
import numpy as np
from scipy.linalg import eigh
from scipy.optimize import brentq

P = {'I': np.eye(2, dtype=complex),
     'X': np.array([[0,1],[1,0]], dtype=complex),
     'Y': np.array([[0,-1j],[1j,0]], dtype=complex),
     'Z': np.diag([1.,-1.]).astype(complex)}

def word(s):
    a = np.ones((1,1), dtype=complex)
    for c in s: a = np.kron(a, P[c])
    return a

def local(n, j, s):
    return word('I'*j+s+'I'*(n-j-len(s)))

def response(root, a, zs):
    ds = [a@z-z@a for z in zs]
    values = [np.trace(root@d.conj().T@root@d).real for d in ds]
    assert min(values) > -2e-10
    return float(sum(values))

def thermal_lower(n, beta, v):
    return 8/math.cosh(abs(beta)*v)+4*(n-2)/math.cosh(abs(beta)*(2+v))

def lower(n, beta, v):
    t = math.pi*n/8
    return max(0., math.sqrt(thermal_lower(n,beta,v))-4*t*math.sqrt(n)*v)**2

def run(n, seed):
    rng = np.random.default_rng(seed)
    gs = [2/n*math.sqrt((j+1)*(n-1-j)) for j in range(n-1)]
    h = sum(g*local(n,j,'XX' if j%2==0 else 'ZZ') for j,g in enumerate(gs))
    target = (-1)**(n//2-1)*word('X'+'Y'*(n-1))
    zs = [local(n,j,'Z') for j in range(n)]
    parity = word('Z'*n)
    # Contains interactions absent from the perfect-transfer model, including
    # simultaneous XX, YY and ZZ terms on every edge plus random Z fields.
    v0 = sum(rng.normal()*local(n,j,s)
             for j in range(n-1) for s in ['XX','XY','YX','YY','ZZ'])
    v0 += sum(rng.normal()*z for z in zs)
    v0 /= np.linalg.norm(v0, 2)
    assert np.linalg.norm(parity@v0-v0@parity) < 1e-10
    records=[]
    for requested_v in [0., .005, .01, .025, .05]:
        v = requested_v*v0
        vnorm = float(np.linalg.norm(v,2))
        hp = h+v
        energy, u = eigh(hp)
        t = math.pi*n/8
        ut = (u*np.exp(1j*t*energy))@u.conj().T
        a = ut@zs[-1]@ut.conj().T
        err = float(np.linalg.norm(a-target,2))
        assert err <= 2*t*vnorm+1e-10
        channel_norms = []
        for j,z in enumerate(zs):
            d=target@z
            knorm=float(np.linalg.norm(hp@d-d@hp,2))
            bound=2*vnorm if j<2 else 4+2*vnorm
            assert knorm <= bound+1e-10
            channel_norms.append(knorm)
        for beta in [0., .25, .5, 1., 2., -.5]:
            probs=np.exp(-beta*energy-np.max(-beta*energy))
            probs/=sum(probs)
            root=(u*np.sqrt(probs))@u.conj().T
            out_response=response(root,target,zs)
            actual_response=response(root,a,zs)
            lout=thermal_lower(n,beta,vnorm)
            lactual=lower(n,beta,vnorm)
            assert out_response >= lout-1e-9
            assert actual_response >= lactual-1e-9
            if n==6 and abs(beta)<=.5 and vnorm<=.010000000001:
                assert actual_response >= (373/100)**2-1e-9
            records.append(dict(n=n,seed=seed,beta=beta,perturbation_norm=vnorm,
                actual_response=actual_response,output_string_response=out_response,
                rigorous_formula_lower=lactual,output_string_lower=lout,
                quadratic_budget=16*(1-1/n),
                operator_error=err,duhamel_error_bound=2*t*vnorm,
                energy_channel_norms=channel_norms))
    return records

def main():
    data=[]
    for n in [4,6,8]: data.extend(run(n,20261211+n))
    thresholds=[]
    for beta in [0.,.25,.5]:
        critical=brentq(lambda v:lower(6,beta,v)-40/3,0.,.2)
        thresholds.append(dict(beta=beta,numerical_zero_of_explicit_margin=critical))
    out=dict(passed=True,scope='Floating-point diagnostics of the exact analytic/Lean bound; no new proof claims from these numerical values',
        records=data,diagnostic_count=len(data),six_site_margin_thresholds=thresholds,
        formal_uniform_window=dict(beta_abs_max=.5,global_perturbation_norm_max=.01,
            response_lower=(373/100)**2,quadratic_budget=40/3))
    Path(__file__).with_name('perturbed_diagnostics.json').write_text(json.dumps(out,indent=2)+'\n')
    print(json.dumps({k:v for k,v in out.items() if k!='records'},indent=2))

if __name__=='__main__': main()
