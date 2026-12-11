#!/usr/bin/env python3
"""Sparse reversible diagnostics for the finite East-plus-adjacent-swap chain.

Every reported eigenpair and Poisson solve has an explicit residual. These
are floating diagnostics, not interval eigenvalue certificates. The default
run is deliberately modest; use --large for selected N=14,16,18 cases.
Requires numpy and scipy. All constants and formulas are included locally.
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path
import time

import numpy as np
import scipy
from scipy import sparse
from scipy.linalg import eigh, solve
from scipy.sparse.linalg import LinearOperator, cg, eigsh

from verify_empty_interval_witness import formula


def symmetric_generator(n,c,epsilon):
    """Return -diag(sqrt(pi)) L diag(1/sqrt(pi)), stationary vector, K."""
    count=1 << n
    states=np.arange(count,dtype=np.int64)
    particles=np.array([int(x).bit_count() for x in states],dtype=float)
    root_pi=np.exp(.5*(particles*np.log(c)+(n-particles)*np.log1p(-c)))
    root_pi/=np.linalg.norm(root_pi)
    diagonal=np.zeros(count)
    row=[];column=[];data=[]
    for i in range(n):
        active=np.ones(count,dtype=bool) if i==0 else ((states >> (i-1)) & 1).astype(bool)
        selected=states[active]
        occupied=(selected >> i) & 1
        diagonal[selected]+=np.where(occupied,1-c,c)
        row.append(selected);column.append(selected ^ (1 << i))
        data.append(np.full(len(selected),-np.sqrt(c*(1-c))))
    for i in range(n-1):
        active=(((states >> i) ^ (states >> (i+1))) & 1).astype(bool)
        selected=states[active]
        diagonal[selected]+=epsilon
        row.append(selected);column.append(selected ^ (1 << i) ^ (1 << (i+1)))
        data.append(np.full(len(selected),-epsilon))
    row.append(states);column.append(states);data.append(diagonal)
    matrix=sparse.coo_matrix((np.concatenate(data),(np.concatenate(row),np.concatenate(column))),
                             shape=(count,count)).tocsr()
    matrix.eliminate_zeros()
    return matrix,root_pi,particles


def one_case(n,c,epsilon):
    started=time.monotonic()
    matrix,stationary,particles=symmetric_generator(n,c,epsilon)
    count=len(stationary)
    stationary_residual=float(np.linalg.norm(matrix@stationary))
    symmetry_residual=float(sparse.linalg.norm(matrix-matrix.T))
    assert symmetry_residual<1e-13
    observable=stationary*(particles-n*c)
    observable-=stationary*np.dot(stationary,observable)
    variance=float(np.dot(observable,observable))
    assert abs(variance-n*c*(1-c))<1e-11
    matvec_calls=0

    def action(v):
        nonlocal matvec_calls
        matvec_calls+=1
        return matrix@v+stationary*np.dot(stationary,v)

    if n<=8:
        lifted=matrix.toarray()+np.outer(stationary,stationary)
        eigenvalues,eigenvectors=eigh(lifted,subset_by_index=(0,0),check_finite=False)
        eigvalue=float(eigenvalues[0]);eigvector=eigenvectors[:,0]
        poisson=solve(lifted,observable,assume_a='pos',check_finite=False)
        cg_iterations=0
        method='dense symmetric LAPACK'
    else:
        lifted=LinearOperator((count,count),matvec=action,dtype=float)
        rng=np.random.default_rng(20261211)
        seed=rng.normal(size=count)
        seed-=stationary*np.dot(stationary,seed)
        eigenvalues,eigenvectors=eigsh(lifted,k=1,which='SA',v0=seed,
                                      tol=2e-10,ncv=32,maxiter=30000)
        eigvalue=float(eigenvalues[0]);eigvector=eigenvectors[:,0]
        diagonal=matrix.diagonal()+stationary**2
        precondition=LinearOperator((count,count),matvec=lambda v:v/diagonal,dtype=float)
        cg_iterations=0

        def iteration(_):
            nonlocal cg_iterations
            cg_iterations+=1

        poisson,info=cg(lifted,observable,M=precondition,rtol=2e-11,atol=0,
                        maxiter=50000,callback=iteration)
        assert info==0,(n,c,epsilon,info)
        method='sparse eigsh and diagonally preconditioned CG'
    eigen_residual=float(np.linalg.norm(matrix@eigvector-eigvalue*eigvector))
    eigen_stationary_overlap=float(abs(np.dot(stationary,eigvector)))
    poisson_residual=float(np.linalg.norm(observable-action(poisson))/np.linalg.norm(observable))
    tau=float(np.dot(observable,poisson)/variance)
    bounds=formula(n,c,epsilon)
    fast_tau=-np.expm1(n*np.log1p(-c))/c
    dilute_tau=n+(n-1)*(2*n-1)/(6*epsilon) if epsilon>0 else None
    assert eigen_residual/max(eigvalue,1e-300)<2e-6
    assert poisson_residual<2e-8
    assert tau+1e-8>=float(bounds['count_IAT_lower'])
    assert eigvalue<=float(bounds['gap_upper'])+1e-8
    assert tau+1e-8>=fast_tau
    return dict(N=n,c=c,epsilon=epsilon,Nc=n*c,dimension=count,nonzeros=matrix.nnz,
                gap=eigvalue,count_IAT=tau,infinite_swap_count_IAT=float(fast_tau),
                exact_witness_gap_upper=float(bounds['gap_upper']),
                exact_witness_count_IAT_lower=float(bounds['count_IAT_lower']),
                fixed_N_dilute_count_IAT=dilute_tau,
                relative_difference_from_dilute_IAT=None if dilute_tau is None else tau/dilute_tau-1,
                gap_over_c_squared=eigvalue/(c*c),count_IAT_times_c_squared=tau*c*c,
                stationary_residual=stationary_residual,symmetry_residual=symmetry_residual,
                eigen_residual=eigen_residual,relative_eigen_residual=eigen_residual/eigvalue,
                eigen_stationary_overlap=eigen_stationary_overlap,
                relative_Poisson_residual=poisson_residual,CG_iterations=cg_iterations,
                matvec_calls=matvec_calls,method=method,elapsed_seconds=time.monotonic()-started)


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--large',action='store_true',help='append selected N=14,16,18 cases')
    args=parser.parse_args()
    cases=[]
    for c in (.3,.1,.03,.01,.003):
        for epsilon in (c*c,c,1.,1./c):
            cases.append((8,c,epsilon))
    for n in (4,8,12):
        for c in (.3,.1,.03):
            if (n,c,1.) not in cases:
                cases.append((n,c,1.))
    if args.large:
        cases.extend([(14,.1,1.),(16,.1,1.),(18,.1,1.),(16,.3,1.)])
    output=Path(__file__).with_name('finite_swap_numerics.json')
    rows=[]
    for case in cases:
        row=one_case(*case)
        rows.append(row)
        # Checkpoint each completed case, so a difficult later case loses no results.
        output.write_text(json.dumps(dict(
            status='floating diagnostics; residuals are not formal certificates',
            model='hard East with fixed excited left boundary plus adjacent excitation swaps',
            dependencies={'numpy':np.__version__,'scipy':scipy.__version__},
            important_limit='small c at fixed N approaches the killed-walk plateau; bulk c^-2 scaling requires large Nc',
            cases=rows),indent=2)+'\n')
        print(json.dumps({key:row[key] for key in ('N','c','epsilon','gap','count_IAT',
                          'relative_eigen_residual','relative_Poisson_residual','elapsed_seconds')}),flush=True)


if __name__=='__main__':
    main()
