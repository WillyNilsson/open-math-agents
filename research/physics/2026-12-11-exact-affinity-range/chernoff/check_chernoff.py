#!/usr/bin/env python3
"""Deterministic diagnostics for the proposed all-order Chernoff inequalities.

These floating-point checks are not a proof. The separate mathematical note
identifies every analytical ingredient and the scope of formal verification.
"""
from pathlib import Path
import json
import hashlib
import numpy as np
import scipy
from scipy.linalg import eigh
from scipy.optimize import minimize_scalar
from scipy.special import logsumexp
import mpmath as mp

SEED = 2026121109
rng = np.random.default_rng(SEED)
mp.mp.dps = 80


def logcosh(x):
    return np.logaddexp(x, -x) - np.log(2.0)


def state(n, spread):
    z = rng.normal(size=(n,n)) + 1j*rng.normal(size=(n,n))
    u, _ = np.linalg.qr(z)
    ell = rng.uniform(-spread, 0, size=n)
    ell -= logsumexp(ell)
    rho = (u*np.exp(ell)) @ u.conj().T
    lrho = (u*ell) @ u.conj().T
    return rho, lrho, u, ell


def main():
    minima = dict(hilbert=np.inf, log_width=np.inf, golden_thompson=np.inf,
                  reverse_test=np.inf)
    rows=[]
    orders=np.linspace(0,1,25)
    for n in range(2,9):
        for k in range(60):
            spread=[0.1,1,4,8,12,16][k%6]
            rho,X,u,lp=state(n,spread)
            sigma,Y,v,lq=state(n,spread)
            overlap=np.abs(u.conj().T@v)**2
            terms=np.log(overlap)
            def logq(s):
                return float(logsumexp(s*lp[:,None]+(1-s)*lq[None,:]+terms))
            ev=eigh(rho,sigma,eigvals_only=True)
            if np.min(ev)<=0:
                raise AssertionError('Numerically nonpositive generalized eigenvalue')
            h=float(np.log(ev[-1])-np.log(ev[0]))
            le=np.linalg.eigvalsh(X-Y)
            width=float(le[-1]-le[0])
            sinv=(v*np.exp(-lq/2))@v.conj().T
            t,ut=np.linalg.eigh(sinv@rho@sinv)
            reverse_weights=np.real(np.diag(ut.conj().T@sigma@ut))
            if np.min(t)<=0 or np.min(reverse_weights)<=0:
                raise AssertionError('Numerically nonpositive reverse test')
            opt=minimize_scalar(logq,bounds=(0,1),method='bounded',options={'xatol':1e-13})
            qc=min(logq(0),logq(1),float(opt.fun))
            gh=qc+logcosh(h/4)
            gw=qc+logcosh(width/4)
            minima['hilbert']=min(minima['hilbert'],gh)
            minima['log_width']=min(minima['log_width'],gw)
            for s in orders:
                z=float(logsumexp(np.linalg.eigvalsh((1-s)*Y+s*X)))
                rev=float(logsumexp(np.log(reverse_weights)+s*np.log(t)))
                minima['golden_thompson']=min(minima['golden_thompson'],logq(s)-z)
                minima['reverse_test']=min(minima['reverse_test'],logq(s)-rev)
            rows.append({'dimension':n,'spectral_spread':spread,'hilbert':h,
                         'log_width':width,'optimal_order':float(opt.x),
                         'log_chernoff':qc,'hilbert_log_margin':gh,'width_log_margin':gw})
    scalar_min=mp.inf
    scalar_count=0
    for xstr in ['0.00000001','0.001','0.1','1','5','20','100']:
        x=mp.mpf(xstr)
        for sstr in ['0.00000001','0.001','0.01','0.1','0.25','0.49','0.5','0.75','0.9','0.99999999']:
            s=mp.mpf(sstr)
            optlog=(1-s)*mp.log(mp.sinh((1-s)*x)/(1-s))+s*mp.log(mp.sinh(s*x)/s)-mp.log(mp.sinh(x))
            margin=optlog+mp.log(mp.cosh(x/2))
            scalar_min=min(scalar_min,margin)
            scalar_count+=1
    equality_errors=[]
    for h in [0.,1e-5,0.1,1.,4.,20.,80.]:
        lp=np.array([h/4,-h/4]);lp-=logsumexp(lp)
        lq=lp[::-1]
        exact=float(logsumexp((lp+lq)/2))
        equality_errors.append(abs(exact+logcosh(h/4)))
    report={'seed':SEED,'diagnostic_only':True,'matrix_pairs':len(rows),
            'orders_per_pair':len(orders),'matrix_orders':len(rows)*len(orders),
            'matrix_dimensions':[2,3,4,5,6,7,8],
            'versions':{'numpy':np.__version__,'scipy':scipy.__version__,'mpmath':mp.__version__},
            'minimum_log_margins':{k:float(v) for k,v in minima.items()},
            'scalar_80_digit_cases':scalar_count,'scalar_minimum_log_margin':str(scalar_min),
            'max_equality_log_error':max(equality_errors),
            'tolerance':2e-7,'passed':bool(all(v>=-2e-7 for v in minima.values()) and scalar_min>=-mp.mpf('1e-70') and max(equality_errors)<1e-12),
            'source_sha256':hashlib.sha256(Path(__file__).read_bytes()).hexdigest()}
    root=Path(__file__).resolve().parent
    (root/'chernoff_diagnostics.json').write_text(json.dumps(report,indent=2)+'\n')
    (root/'chernoff_cases.json').write_text(json.dumps(rows,indent=2)+'\n')
    print(json.dumps(report,indent=2))
    if not report['passed']:
        raise SystemExit(1)


if __name__=='__main__':
    main()
