#!/usr/bin/env python3
"""Self-contained exact Zeno-generator checks and floating full-dynamics diagnostics.
Requires numpy, scipy, sympy. No input files or network calls.
The analytic uniform error estimate is proved in the accompanying note.
"""
from pathlib import Path
import itertools,json
import numpy as np
import scipy
from scipy.linalg import expm
import sympy as sp

n=3
m=2**n
records=list(itertools.product((1,-1),repeat=n))
h=[sp.Rational(31,100),sp.Rational(27,100),sp.Rational(19,100)]
H=sp.zeros(m)
for i,z in enumerate(records):
    H[i,i]=sp.Rational(13,100)*z[0]*z[1]+sp.Rational(7,100)*z[1]*z[2]+sp.Rational(3,100)*z[0]
    for k in range(n):
        y=list(z);y[k]*=-1;j=records.index(tuple(y))
        H[i,j]=-h[k]
K=-sp.I*(sp.kronecker_product(sp.eye(m),H)-sp.kronecker_product(H.T,sp.eye(m)))
pidx=[i+m*i for i in range(m)]
qidx=[i for i in range(m*m) if i not in pidx]
B=K.extract(pidx,qidx); Cblock=K.extract(qidx,pidx)
expected=sp.zeros(m)
for i,z in enumerate(records):
    for k in range(n):
        y=list(z);y[k]*=-1;j=records.index(tuple(y))
        rate=3*h[k]**2
        expected[i,j]+=rate
        expected[i,i]-=rate
assert Cblock.H*Cblock == -sp.Rational(2,3)*expected
covariances={'independent':sp.eye(n)/n,
             'independent_triangle_edge_sources':sp.ones(n)/6+sp.eye(n)/6}
Knum=np.array(K,dtype=complex)
Hnum=np.array(H,dtype=float)
kbound=2*float(np.linalg.norm(Hnum,2))
classical=np.array(expected,dtype=float)
rho_record=np.zeros((m,m),complex);rho_record[0,0]=1
psi=np.zeros(m,complex);psi[0]=1/np.sqrt(2);psi[-1]=1j/np.sqrt(2)
rho_cat=np.outer(psi,psi.conj())
rows=[];spectral_rows=[];finite_populations={}
for name,cov in covariances.items():
    gamma=[]
    for col in range(m):
        for row in range(m):
            dz=sp.Matrix([records[row][i]-records[col][i] for i in range(n)])
            gamma.append((dz.T*cov*dz)[0]/2)
    d=min(v for v in gamma if v>0)
    assert d==sp.Rational(2,3)
    inverse=sp.diag(*[-1/gamma[i] for i in qidx])
    actual=-B*inverse*Cblock
    assert actual==expected
    Dnum=-np.diag([float(g) for g in gamma])
    # Full Liouvillian at finite noise strength has exactly one peripheral eigenvalue.
    for kap in (1,16):
        eig=np.linalg.eigvals(kap*Dnum+Knum)
        near=[v for v in eig if abs(v.real)<1e-9]
        assert len(near)==1 and abs(near[0])<1e-9
        actual_gap=min(-v.real for v in eig if abs(v.real)>=1e-9)
        hstar=float(min(abs(v) for v in h))
        gmax=float(max(gamma))
        spectral_bound=kap*float(d)*hstar*hstar/((kap*gmax+kbound)**2+hstar*hstar)
        assert actual_gap>=spectral_bound-1e-10
        stationary=expm(30*(kap*Dnum+Knum)) @ (np.eye(m)/m).reshape(-1,order='F')
        assert np.linalg.norm(stationary-(np.eye(m)/m).reshape(-1,order='F'))<1e-10
        spectral_rows.append(dict(covariance=name,kappa=kap,
                                  peripheral_eigenvalues=len(near),
                                  numerical_spectral_gap=float(actual_gap),
                                  analytic_gap_lower_bound=float(spectral_bound)))
    for kap in (16,32,64,128):
        assert kap>=2*kbound/float(d)
        for initial_name,rho0 in [('record',rho_record),('coherent_cat',rho_cat)]:
            vec=rho0.reshape(-1,order='F')
            p0=np.diag(rho0).real
            q0=rho0-np.diag(p0)
            for s in (.03,.2,.6):
                full=(expm(s*(kap*kap*Dnum+kap*Knum)) @ vec).reshape((m,m),order='F')
                target=expm(s*classical)@p0
                pop_error=float(np.linalg.norm(np.diag(full)-target))
                full_error=float(np.linalg.norm(full-np.diag(target)))
                pop_bound=3*kbound/(kap*float(d))*(1+s*kbound*kbound/float(d))*np.linalg.norm(rho0)
                full_bound=(np.exp(-kap*kap*float(d)*s)*np.linalg.norm(q0)
                            +kbound/(kap*float(d))*(4+3*s*kbound*kbound/float(d))*np.linalg.norm(rho0))
                assert pop_error<=pop_bound+1e-10 and full_error<=full_bound+1e-10
                assert np.linalg.norm(full-full.conj().T)<1e-10 and abs(np.trace(full)-1)<1e-9
                rows.append(dict(covariance=name,kappa=kap,initial=initial_name,slow_time=s,
                                 population_error=pop_error,full_HS_error=full_error,
                                 population_bound=float(pop_bound),full_HS_bound=float(full_bound)))
    full=(expm(2*(2*Dnum+Knum)) @ rho_record.reshape(-1,order='F')).reshape((m,m),order='F')
    finite_populations[name]=np.diag(full).real
finite_difference=float(np.linalg.norm(finite_populations['independent']-finite_populations['independent_triangle_edge_sources']))
assert finite_difference>1e-5
out=dict(status='exact effective-generator identities and floating dynamical diagnostics passed',
         spins=n, diagonal_interaction='13/100 Z0Z1 + 7/100 Z1Z2 + 3/100 Z0',
         h=[str(x) for x in h], classical_single_flip_rates=[str(3*x*x) for x in h],
         exact_common_dephasing_gap='2/3',commutator_norm_upper_for_display=kbound,
         finite_noise_population_difference_at_kappa_2_time_2=finite_difference,
         spectral_diagnostics=spectral_rows,comparisons=rows,
         dependencies={'numpy':np.__version__,'scipy':scipy.__version__,'sympy':sp.__version__},
         scope='effective-generator identities exact in SymPy; exponentials and eigenvalues floating diagnostics; all-size uniform error and long-time result are written proofs; no PC-308 resolution')
Path(__file__).with_name('full_dynamics_results.json').write_text(json.dumps(out,indent=2)+'\n')
print(json.dumps({k:v for k,v in out.items() if k!='comparisons'},indent=2))
print('Comparisons:',len(rows))
print('Largest-kappa errors:',[{k:r[k] for k in ('covariance','initial','full_HS_error','population_error')} for r in rows if r['kappa']==128 and r['slow_time']==.6])
