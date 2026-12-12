#!/usr/bin/env python3
"""Exact certificates for finite-rate East-plus-swap variational witnesses.

Standard library only.  The formula checks compare product-measure sums over
all bit configurations with independently derived one-dimensional formulas.
No input data, private files, or network access are required.
"""
from fractions import Fraction as F
from pathlib import Path
import json


def witness_values(n):
    values=[]
    for state in range(1 << n):
        run=total=0
        for i in range(n):
            run=0 if (state >> i) & 1 else run+1
            total+=run
        values.append(total)
    return values


def formula(n,c,epsilon):
    q=1-c
    mu=[F(0)]
    second=[F(0)]
    for i in range(1,n+1):
        mu.append(mu[-1]+q**i)
        second.append(second[-1]+(2*i-1)*q**i)
    mean=sum(mu)
    variance=sum((second[i]-mu[i]**2)*(1+2*mu[n-i]) for i in range(1,n+1))
    d=sum(i*(n-i+1)*q**i for i in range(1,n+1))
    covariance=-c*d
    east=c*second[n]+c*c*sum(second[1:n])
    swap=c*q*sum(second[i-1]+second[n-i-1]-2*mu[i-1]*mu[n-i-1]
                 for i in range(1,n))
    energy=east+epsilon*swap
    return dict(mean=mean,variance=variance,covariance_K=covariance,
                east_energy=east,unit_swap_energy=swap,energy=energy,
                gap_upper=energy/variance,
                count_IAT_lower=covariance**2/(n*c*q*energy))


def enumerate_witness(n,c,epsilon):
    q=1-c
    s=witness_values(n)
    pi=[c**state.bit_count()*q**(n-state.bit_count()) for state in range(1 << n)]
    mean=sum(p*v for p,v in zip(pi,s))
    variance=sum(p*(v-mean)**2 for p,v in zip(pi,s))
    covariance=sum(pi[x]*(x.bit_count()-n*c)*(s[x]-mean) for x in range(1 << n))
    east=swap=F(0)
    for x,p in enumerate(pi):
        for i in range(n):
            if i==0 or (x >> (i-1)) & 1:
                rate=q if (x >> i) & 1 else c
                east+=p*rate*(s[x ^ (1 << i)]-s[x])**2/2
        for i in range(n-1):
            if ((x >> i) ^ (x >> (i+1))) & 1:
                y=x ^ (1 << i) ^ (1 << (i+1))
                swap+=p*(s[y]-s[x])**2/2
    return dict(mean=mean,variance=variance,covariance_K=covariance,
                east_energy=east,unit_swap_energy=swap,energy=east+epsilon*swap)


def killed_walk_certificate(n,epsilon):
    times=[F(n)+(i-1)*(2*n-i)/(2*epsilon) for i in range(1,n+1)]
    for j in range(n):
        minus_generator=F(0)
        if j:
            minus_generator+=epsilon*(times[j]-times[j-1])
        if j+1<n:
            minus_generator+=epsilon*(times[j]-times[j+1])
        if j==0:
            minus_generator+=times[j]
        assert minus_generator==1
    average=sum(times)/n
    expected=F(n)+F((n-1)*(2*n-1),6)/epsilon
    assert average==expected
    return expected


def main():
    rows=[]
    for n in range(1,9):
        for c in (F(1,10),F(1,3)):
            for epsilon in (F(0),F(1,100),F(1),F(10)):
                predicted=formula(n,c,epsilon)
                measured=enumerate_witness(n,c,epsilon)
                for key,value in measured.items():
                    assert predicted[key]==value,(n,c,epsilon,key)
                rows.append(dict(N=n,c=str(c),epsilon=str(epsilon),
                                 all_exact_moments_and_energies_verified=True,
                                 gap_upper=float(predicted['gap_upper']),
                                 count_IAT_lower=float(predicted['count_IAT_lower'])))
    lifetimes=[]
    for n in (1,2,3,8,18,101):
        for epsilon in (F(1,100),F(1),F(10)):
            value=killed_walk_certificate(n,epsilon)
            lifetimes.append(dict(N=n,epsilon=str(epsilon),fixed_N_dilute_IAT=str(value)))
    out=dict(status='all exact finite-volume witness and killed-walk checks passed',
             arithmetic='Python fractions.Fraction; no floating assertions',
             scope='finite cases certify formulas; all-size and limiting arguments are written separately',
             moment_and_energy_cases=rows,killed_walk_cases=lifetimes)
    Path(__file__).with_name('empty_interval_witness_results.json').write_text(json.dumps(out,indent=2)+'\n')
    print(json.dumps(dict(status=out['status'],exact_configurational_cases=len(rows),
                          exact_killed_walk_cases=len(lifetimes)),indent=2))


if __name__=='__main__':
    main()
