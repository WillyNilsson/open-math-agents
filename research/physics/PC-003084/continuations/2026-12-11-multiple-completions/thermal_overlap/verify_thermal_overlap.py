#!/usr/bin/env python3
"""Finite diagnostics for the thermal energy-transfer moment inequality."""
from __future__ import annotations
import hashlib
import json
import platform
from pathlib import Path
import time
import numpy as np
import scipy
from scipy.linalg import expm

ROOT = Path(__file__).resolve().parent
RNG = np.random.default_rng(20261212)
CASES = []


def check(label, actual, bound, equality=False, **meta):
    actual, bound = float(actual), float(bound)
    error = abs(actual-bound) if equality else max(0.0, actual-bound)
    tolerance = 2e-10*max(1.0, abs(actual), abs(bound))
    row = dict(label=label, actual=actual, bound=bound, equality=equality,
               error=error, tolerance=tolerance, passed=bool(error<=tolerance), **meta)
    CASES.append(row)
    assert row['passed'], row


def random_hermitian(n):
    a = RNG.normal(size=(n,n))+1j*RNG.normal(size=(n,n))
    return (a+a.conj().T)/2


def evaluate(h, d, beta):
    vals, vecs = np.linalg.eigh(h)
    p = np.exp(-beta*vals-np.max(-beta*vals))
    p /= p.sum()
    rho = (vecs*p)@vecs.conj().T
    srho = (vecs*np.sqrt(p))@vecs.conj().T
    comm = h@d-d@h
    q = float(np.trace(srho@d.conj().T@srho@d).real)
    r = float(np.trace(rho@(d.conj().T@d+d@d.conj().T)).real/2)
    v = float(np.trace(rho@(comm.conj().T@comm+comm@comm.conj().T)).real/2)
    de = vecs.conj().T@d@vecs
    weights = (p[:,None]+p[None,:])*np.abs(de)**2/2
    omega = vals[:,None]-vals[None,:]
    qs = float(np.sum(weights/np.cosh(beta*omega/2)))
    return q, r, v, qs, float(np.sum(weights*omega**2)), float(np.linalg.norm(comm,2))


def main():
    start = time.monotonic()
    for n in (1,2,3,5,8):
        for sample in range(5):
            h = random_hermitian(n)
            h /= max(1, np.linalg.norm(h,2))
            if sample == 0:
                h = np.zeros((n,n),dtype=complex)
            elif sample == 1:
                h = np.diag([j%2 for j in range(n)]).astype(complex)
            for beta in (-3.0,-0.2,0.0,0.2,1.0,5.0):
                arbitrary = RNG.normal(size=(n,n))+1j*RNG.normal(size=(n,n))
                hermitian = random_hermitian(n)
                unitary = expm(1j*hermitian)
                for kind,d in [('nonnormal',arbitrary),('hermitian',hermitian),
                               ('unitary',unitary),('commuting',h+2*np.eye(n))]:
                    q,r,v,qs,vs,kappa = evaluate(h,d,beta)
                    meta = dict(dimension=n,sample=sample,beta=beta,kind=kind)
                    check('spectral_Q',q,qs,True,**meta)
                    check('spectral_V',v,vs,True,**meta)
                    check('nonnegative',-q,0,**meta)
                    check('upper_R',q,r,**meta)
                    check('lower_moment',r/np.cosh(abs(beta)*np.sqrt(max(0,v/r))/2),q,**meta)
                    if kind == 'unitary':
                        check('unitary_R',r,1,True,**meta)
                        check('unitary_sharp_bound',1/np.cosh(abs(beta)*kappa/2),q,**meta)
                    if kind == 'commuting' or beta == 0:
                        check('commuting_or_beta_zero',q,r,True,**meta)
    x = np.array([[0,1],[1,0]],dtype=complex)
    z = np.diag([1,-1]).astype(complex)
    for kappa in (0.0,0.2,1.0,3.0,8.0):
        for beta in (-2.0,0.0,0.1,1.0,3.0):
            q,r,v,_,_,actual_kappa = evaluate(kappa*z/2,x,beta)
            check('two_level_commutator',actual_kappa,kappa,True,kappa=kappa,beta=beta)
            check('two_level_moment',v,kappa**2,True,kappa=kappa,beta=beta)
            check('two_level_saturation',q,1/np.cosh(abs(beta)*kappa/2),True,kappa=kappa,beta=beta)
    result = dict(scope='Finite matrix diagnostics, not a Lean or universal proof',
                  date='2026-12-11',python=platform.python_version(),
                  numpy=np.__version__,scipy=scipy.__version__,seed=20261212,
                  assertions=len(CASES),passed=all(c['passed'] for c in CASES),
                  script_sha256=hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
                  theorem_sha256=hashlib.sha256((ROOT/'THERMAL_OVERLAP_THEOREM.md').read_bytes()).hexdigest(),
                  seconds=round(time.monotonic()-start,3),cases=CASES)
    (ROOT/'thermal_overlap_checks.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps({k:v for k,v in result.items() if k!='cases'},indent=2))


if __name__ == '__main__':
    main()
