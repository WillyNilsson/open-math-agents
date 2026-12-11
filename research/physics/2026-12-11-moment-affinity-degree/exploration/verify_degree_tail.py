#!/usr/bin/env python3
"""Deterministic finite diagnostics for the written degree-tail theorem.

No numerical check in this script is a proof of an all-size statement.
Only NumPy and SciPy are required. Run with BLAS threads capped at one.
"""
import argparse
import itertools
import json
import math
from pathlib import Path

import numpy as np
from scipy.linalg import eigh, eigh_tridiagonal, expm


PAULI = [np.eye(2, dtype=complex),
         np.array([[0, 1], [1, 0]], dtype=complex),
         np.array([[0, -1j], [1j, 0]], dtype=complex),
         np.diag([1, -1]).astype(complex)]
# Exact products: (integer phase modulo four, Pauli label).
MUL = [[(0, 0), (0, 1), (0, 2), (0, 3)],
       [(0, 1), (0, 0), (1, 3), (3, 2)],
       [(0, 2), (3, 3), (0, 0), (1, 1)],
       [(0, 3), (1, 2), (3, 1), (0, 0)]]


def pmul(a, b):
    phase = a[0] + b[0]
    word = []
    for x, y in zip(a[1], b[1]):
        p, z = MUL[x][y]
        phase += p
        word.append(z)
    return phase % 4, tuple(word)


def dense(a):
    out = np.array([[1]], dtype=complex)
    for x in a[1]:
        out = np.kron(out, PAULI[x])
    return 1j ** a[0] * out


def pword(n, entries):
    w = [0] * n
    for j, p in entries.items():
        w[j] = p
    return 0, tuple(w)


def bits(word):
    n = len(word)
    return sum((int(x in (1, 2)) << j) | (int(x in (2, 3)) << (n+j))
               for j, x in enumerate(word))


def gf2_majorana_inverse(gammas):
    """Invert the exact binary Pauli/JW map, independently of claimed degrees."""
    basis = {}
    for j, gamma in enumerate(gammas):
        v, label = bits(gamma[1]), 1 << j
        while v:
            pivot = v.bit_length()-1
            if pivot not in basis:
                basis[pivot] = (v, label)
                break
            v ^= basis[pivot][0]
            label ^= basis[pivot][1]
        assert v, 'JW generators unexpectedly dependent as binary Pauli vectors'
    def inverse(word):
        v, label = bits(word), 0
        while v:
            pivot = v.bit_length()-1
            v ^= basis[pivot][0]
            label ^= basis[pivot][1]
        return [j for j in range(len(gammas)) if (label >> j) & 1]
    return inverse


def setup(n):
    ident = np.eye(2**n, dtype=complex)
    gs = [pword(n, {j: 1 if j % 2 == 0 else 3,
                    j+1: 1 if j % 2 == 0 else 3}) for j in range(n-1)]
    ps = [pword(n, {n-1: 3})]
    for r in range(n-1):
        phase, word = pmul(gs[n-2-r], ps[-1])
        ps.append(((phase+1) % 4, word))
    gamma = [pword(n, {**{k: 3 for k in range(j)}, j: p})
             for j in range(n) for p in (1, 2)]
    inverse = gf2_majorana_inverse(gamma)
    subsets = [inverse(p[1]) for p in ps]
    degrees = [len(s) for s in subsets]
    assert degrees == [2*(r//2)+2 for r in range(n)]
    # Exact Hermiticity, Clifford anticommutation, degree-pair intersection.
    for r, p in enumerate(ps):
        assert p[0] % 2 == 0
        assert pmul(p, p) == pword(n, {})
        for s in range(r):
            ab, ba = pmul(p, ps[s]), pmul(ps[s], p)
            assert ab[1] == ba[1] and (ab[0]-ba[0]) % 4 == 2
        assert degrees[r]+degrees[n-1-r] == n+2
    for k in range(2, n+1, 2):
        assert len(set(subsets[k-2]) & set(subsets[k-1])) == k-1
    # Independent literal matrix comparison to JW products, up to phase.
    gm = [dense(g) for g in gamma]
    pm = np.array([dense(p) for p in ps])
    for p, subset in zip(pm, subsets):
        prod = ident.copy()
        for j in subset:
            prod = prod @ gm[j]
        phase = np.vdot(prod, p)/(2**n)
        assert abs(abs(phase)-1) < 1e-12
        assert np.linalg.norm(p-phase*prod) < 1e-10
    return np.array([dense(g) for g in gs]), pm, gm, degrees, subsets


def chain(weights):
    n = len(weights)+1
    k = np.zeros((n, n))
    for r, w in enumerate(weights[::-1]):
        k[r+1, r] = 2*w
        k[r, r+1] = -2*w
    return k


def opnorm(a, hermitian=True):
    return float(np.max(np.abs(np.linalg.eigvalsh(a)))) if hermitian else float(np.linalg.norm(a, 2))


def operator_schmidt(a, n, cut):
    axes = list(range(cut))+list(range(n,n+cut))+list(range(cut,n))+list(range(n+cut,2*n))
    mat = (a/np.sqrt(2**n)).reshape([2]*(2*n)).transpose(axes).reshape(4**cut, 4**(n-cut))
    return np.linalg.svd(mat, compute_uv=False)


def gibbs_response(hvals, avec, zvec, beta):
    exponent = -beta*hvals
    p = np.exp(exponent-np.max(exponent))
    p /= p.sum()
    half_weights = np.sqrt(p[:,None]*p[None,:])
    ans = 0.0
    for z in zvec:
        comm = avec @ z - z @ avec
        ans += float(np.sum(half_weights*np.abs(comm)**2))
    return ans


def run():
    rng = np.random.default_rng(20261212)
    records, avg_records, perturb_records, cancel_records = [], [], [], []
    maxima = {k: 0.0 for k in ('closure_error','dynamics_error','tail_norm_error','orbit_norm_error','schmidt_error')}
    smallest_random_complex_margin = math.inf
    for n in (2,4,6,8):
        gs, ps, gammas, degrees, subsets = setup(n)
        z = np.array([dense(pword(n, {j:3})) for j in range(n)])
        engineered = 2/n*np.sqrt(np.arange(1,n)*np.arange(n-1,0,-1))
        raw = rng.uniform(.35,1.0,n-1)*rng.choice([-1,1],n-1)
        reflection = (raw+raw[::-1])/2
        # Ensure no accidental zero bond; preserve reflection, including signs.
        reflection[np.abs(reflection)<.1] += .2
        arbitrary = rng.uniform(-1,1,n-1)
        for name, weights in [('engineered',engineered),('uniform',np.ones(n-1)),
                              ('reflection',reflection),('arbitrary',arbitrary)]:
            h = np.einsum('r,rij->ij',weights,gs)
            k = chain(weights)
            for r in range(n):
                err = opnorm(1j*(h@ps[r]-ps[r]@h)-np.einsum('s,sij->ij',k[:,r],ps))
                maxima['closure_error'] = max(maxima['closure_error'],err)
                assert err<2e-12
            evals, u = eigh(h)
            zvec = np.array([u.conj().T@x@u for x in z])
            source = zvec[-1]
            g = float(np.max(np.abs(weights)))
            for scale in (0.,.173,.5,1.,1.271):
                t = scale*np.pi*n/8
                c = expm(t*k)[:,0]
                a = np.einsum('r,rij->ij',c,ps)
                phase = np.exp(1j*t*evals)
                avec = phase[:,None]*source*phase.conj()[None,:]
                actual = u@avec@u.conj().T
                err = opnorm(actual-a)
                maxima['dynamics_error'] = max(maxima['dynamics_error'],err)
                assert err<2e-11
                cutoffs = sorted(set((0,1,2,n//2,n-1,n)))
                distances = {}
                for d in cutoffs:
                    selected = np.array(degrees)<=d
                    trunc = np.einsum('r,rij->ij',c*selected,ps)
                    target = float(np.linalg.norm(c[~selected]))
                    distance = opnorm(actual-trunc)
                    maxima['tail_norm_error'] = max(maxima['tail_norm_error'],abs(distance-target))
                    assert abs(distance-target)<3e-11
                    distances[str(d)] = target
                    # Counterexample search includes arbitrary complex and odd-degree terms.
                    if n<=6 and d>0 and scale==.5:
                        for _ in range(3):
                            b = trunc.copy()
                            for _ in range(5):
                                count = int(rng.integers(0,min(d,2*n)+1))
                                inds = rng.choice(2*n,count,replace=False)
                                mono = np.eye(2**n,dtype=complex)
                                for j in inds:
                                    mono = mono@gammas[j]
                                b += .1*(rng.normal()+1j*rng.normal())*mono
                            margin = opnorm(actual-b,False)-target
                            smallest_random_complex_margin = min(smallest_random_complex_margin,margin)
                            assert margin>=-3e-11
                orbit_distances = {}
                for degree in range(2,n+1,2):
                    pair = c[degree-2:degree]
                    mag = float(np.linalg.norm(pair))
                    b = (pair[0]*ps[degree-2]+pair[1]*ps[degree-1])/mag if mag>1e-14 else ps[degree-2]
                    target = float(np.sqrt(max(0,2-2*mag)))
                    observed = opnorm(actual-b)
                    maxima['orbit_norm_error'] = max(maxima['orbit_norm_error'],abs(observed-target))
                    assert abs(observed-target)<4e-7
                    orbit_distances[str(degree)] = target
                for cut in range(1,n):
                    schmidt = operator_schmidt(actual,n,cut)
                    left_weight = float(np.sum(c[n-cut:]**2))
                    right_weight = float(np.sum(c[:n-cut]**2))
                    target = sorted([np.sqrt(left_weight),np.sqrt(right_weight)],reverse=True)
                    err = max(float(np.max(schmidt[2:],initial=0)),float(np.max(np.abs(schmidt[:2]-target))))
                    maxima['schmidt_error'] = max(maxima['schmidt_error'],err)
                    assert err<3e-8
                s0 = float(4*sum(2*((r+1)//2)*c[r]**2 for r in range(n)))
                responses = {}
                for beta in (0.,.5,1.,-1.):
                    value = gibbs_response(evals,avec,zvec,beta)
                    lower = s0/np.cosh(3*abs(beta)*g)
                    assert lower-2e-10<=value<=s0+2e-10
                    responses[str(beta)] = value
                records.append({'N':n,'model':name,'t':t,'degrees':degrees,'distances':distances,
                                'even_orbit_distances':orbit_distances,'S0':s0,'responses':responses})
        # Structured per-bond perturbations; actual Gibbs density uses the perturbed H.
        t = np.pi*n/8
        output = ps[-1]
        for scale in (.01,.2):
            eps = scale/n
            delta = rng.uniform(-eps,eps,n-1)
            weights = engineered+delta
            h = np.einsum('r,rij->ij',weights,gs)
            evals,u=eigh(h)
            zvec=np.array([u.conj().T@x@u for x in z])
            phase=np.exp(1j*t*evals)
            avec=phase[:,None]*zvec[-1]*phase.conj()[None,:]
            actual=u@avec@u.conj().T
            error=opnorm(actual-output)
            bound=np.pi*n*eps/2
            assert error<=bound+2e-11
            for beta in (0.,.5,1.):
                thermal=8+4*(n-2)/np.cosh(2*abs(beta)*(1+eps))
                lower=max(0,np.sqrt(thermal)-np.pi*n**1.5*eps)**2
                value=gibbs_response(evals,avec,zvec,beta)
                assert value>=lower-2e-10
                perturb_records.append({'N':n,'epsilon':eps,'beta':beta,'dynamical_error':error,
                                        'error_upper':bound,'response':value,'response_lower':lower})
        cancelled=engineered.copy()
        cancelled[-1]=0
        h=np.einsum('r,rij->ij',cancelled,gs)
        assert opnorm(h@z[-1]-z[-1]@h,False)<1e-13
        cancel_records.append({'N':n,'cancelled_bond_norm':float(engineered[-1]),'source_commutator_norm':0.0})
    # Larger effective-chain checks are separate from full 2^N matrix diagnostics.
    for n in (4,6,8,10,16,32,64,128):
        base=rng.uniform(.8,1.2,n-1)
        profiles={'uniform':np.ones(n-1),'reflection':(base+base[::-1])/2,
                  'engineered':2/n*np.sqrt(np.arange(1,n)*np.arange(n-1,0,-1))}
        for name,w in profiles.items():
            eigenvalues,phi=eigh_tridiagonal(np.zeros(n),2*w[::-1])
            q=(phi**2)@(phi[0,:]**2)
            mirror_error=float(np.max(np.abs(q-q[::-1])))
            assert mirror_error<2e-8
            degree=np.array([2*(r//2)+2 for r in range(n)])
            tail=float(np.sum(q[degree>n//2]))
            assert tail>=.5-2e-8
            if n%4==0:
                assert abs(tail-.5)<2e-8
            s0mean=float(4*sum(2*((r+1)//2)*q[r] for r in range(n)))
            assert abs(s0mean-2*n)<2e-6
            row={'N':n,'model':name,'mean_tail_squared_at_floor_half':tail,
                 'S0_time_mean':s0mean,'mirror_error':mirror_error,
                 'minimum_eigenvalue_gap':float(np.min(np.diff(eigenvalues)))}
            if n<=10:
                times=np.linspace(0,12345.6789,16384)
                amplitudes=phi@(phi[0,:,None]*np.exp(1j*eigenvalues[:,None]*times))
                tails=np.sum(np.abs(amplitudes[degree>n//2,:])**2,axis=0)
                row['sampled_time_mean']=float(tails.mean())
                row['sampled_time_fraction_distance_at_least_half']=float(np.mean(tails>=.25))
                assert abs(tails.mean()-tail)<.012
                assert np.mean(tails>=.25)>1/3-.02
            avg_records.append(row)
    return {'status':'PASS','kind':'deterministic numerical diagnostics, not formal proofs',
            'seed':20261212,'full_matrix_cases':len(records),'perturbed_thermal_cases':len(perturb_records),
            'effective_chain_average_cases':len(avg_records),'maximum_errors':maxima,
            'smallest_sampled_complex_approximant_margin':smallest_random_complex_margin,
            'matrix_cases':records,'perturbed_cases':perturb_records,
            'reflection_average_cases':avg_records,'endpoint_cancellation_cases':cancel_records}


if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--output',type=Path,default=Path(__file__).with_name('degree_tail_diagnostics.json'))
    args=parser.parse_args()
    result=run()
    args.output.write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps({k:v for k,v in result.items() if not isinstance(v,list)},indent=2))
