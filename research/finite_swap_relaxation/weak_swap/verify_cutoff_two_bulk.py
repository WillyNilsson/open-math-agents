#!/usr/bin/env python3
"""Exact local and symbolic checks for the written cutoff-two bulk theorem.

No numerical extrapolation or full Lean verification is claimed.
Research and code: ChatGPT. Project direction: Willy Nilsson.
"""
from itertools import product
from pathlib import Path
import json
import sympy as sp


def retained(state):
    bits=(state << 1) | 1
    ordinary=bits & ~(bits << 1)
    return ordinary & ~(ordinary << 2)


def marked_positions(bits):
    out=[]
    while bits:
        bit=bits & -bits
        out.append(bit.bit_length()-1)
        bits ^= bit
    return out


def gap_value(n,bits):
    positions=marked_positions(bits)+[n+1]
    return sum((b-a)*(b-a-1)//2 for a,b in zip(positions,positions[1:]))


def neighbors(n,bits,j):
    left=(bits & ((1 << j)-1)).bit_length()-1
    right_bits=bits >> (j+1)
    right=j+1+(right_bits & -right_bits).bit_length()-1 if right_bits else n+1
    return left,right


def geometry_checks():
    counts=dict(births=0,removal_edits=0,insertion_edits=0,both_birth_edits=0,
                swaps_no_initial_retained_mark=0,swaps_initial_retained_mark=0)
    for n in [7,8,10,12]:
        for state in range(1 << n):
            old=retained(state)
            value=gap_value(n,old)
            for i in range(3,n-2):
                if not state & (1 << (i-2)) or state & (1 << (i-1)):continue
                new=retained(state | (1 << (i-1)))
                has_right=bool(state & (1 << i))
                remove=has_right and bool(state & (1 << (i-3)))
                insert=(has_right and not state & (1 << (i+1))
                        and bool(state & (1 << (i+2))))
                mid=old
                first=second=0
                if remove:
                    assert mid & (1 << (i+1))
                    left,right=neighbors(n,mid,i+1)
                    first=(i+1-left)*(right-i-1)
                    mid &= ~(1 << (i+1))
                    assert gap_value(n,mid)-value == first
                if insert:
                    assert not mid & (1 << (i+3))
                    left,right=neighbors(n,mid,i+3)
                    second=-(i+3-left)*(right-i-3)
                    mid |= 1 << (i+3)
                assert mid == new
                delta=gap_value(n,new)-value
                assert delta == first+second
                assert delta*delta <= 2*first*first+2*second*second
                counts['births']+=1
                counts['removal_edits']+=int(remove)
                counts['insertion_edits']+=int(insert)
                counts['both_birth_edits']+=int(remove and insert)
            for i in range(3,n-3):
                if not state & (1 << (i-1)) or state & (1 << i):continue
                new=retained(state ^ (3 << (i-1)))
                delta=gap_value(n,new)-value
                window=((1 << 5)-1) << i
                assert (old ^ new) & ~window == 0
                _,right=neighbors(n,old,i+4)
                assert old & (1 << right) or right == n+1
                assert new & (1 << right) or right == n+1
                distance=right-i
                if not old & (1 << i):
                    left,_=neighbors(n,old,i)
                    assert new & (1 << left)
                    bound=5*(i-left+4)*distance
                    counts['swaps_no_initial_retained_mark']+=1
                else:
                    assert new & (1 << (i+1))
                    left,_=neighbors(n,old,i)
                    bound=(i-left)+10*distance+1
                    counts['swaps_initial_retained_mark']+=1
                assert abs(delta)<=bound,(n,state,i,delta,bound)
    return counts


def bernstein(poly,c):
    t=sp.Symbol('t')
    f=sp.Poly(sp.expand(poly.subs(c,t/4)),t)
    degree=f.degree()
    result=[sp.factor(sum(f.nth(j)*sp.binomial(k,j)/sp.binomial(degree,j)
                         for j in range(k+1))) for k in range(degree+1)]
    assert all(x>=0 for x in result),(poly,result)
    return [str(x) for x in result]


def rational_certificate(expression,c):
    numerator,denominator=sp.cancel(expression).as_numer_denom()
    if denominator.subs(c,sp.Rational(1,8))<0:
        numerator,denominator=-numerator,-denominator
    result={'numerator':bernstein(numerator,c),
            'denominator':bernstein(denominator,c)}
    assert denominator.subs(c,sp.Rational(1,4))>0
    return result


def symbolic_checks():
    c,z=sp.symbols('c z')
    q,p,d=1-c,c*(1-c),1-2*c
    gd=p*z*z/(1-z+p*z*z)
    gs=(gd-p*z*z)/(1-p*z*z)
    assert sp.cancel(gs.subs(z,1)-1)==0
    mean_s=1/(p*(1-p))
    second_s=(2-3*p)/(p*p*(1-p))+4/(1-p)**2
    assert sp.cancel(sp.diff(gs,z).subs(z,1)-mean_s)==0
    assert sp.cancel((sp.diff(gs,z,2)+sp.diff(gs,z)).subs(z,1)-second_s)==0
    mean_f=1/p-2+2*p/(1-p)
    assert sp.cancel((second_s-mean_s)/(2*mean_s)-mean_f)==0
    covariance=-d/p+2*p*d/(1-p)**2
    assert sp.cancel(p*sp.diff(mean_f,c)-covariance)==0
    # Independent finite-word automaton for the no-retained-anchor probabilities.
    triples=list(product([0,1],repeat=3))
    index={s:i for i,s in enumerate(triples)}
    matrix=sp.zeros(8)
    for i,(a,b,last) in enumerate(triples):
        for nxt in [0,1]:
            mark=nxt*(1-last)*(1-b*(1-a))
            if not mark:matrix[i,index[(b,last,nxt)]]+=c if nxt else q
    stationary=sp.Matrix([[c**sum(s)*q**(3-sum(s)) for s in triples]])
    survival_sum=(stationary*matrix*(sp.eye(8)-matrix).inv()*sp.ones(8,1))[0]
    assert sp.cancel(survival_sum-mean_f)==0
    eu,eu2=1/q,(1+c)/q**2
    ej,ej2=p/(1-p),p*(1+p)/(1-p)**2
    def m(a):return eu2+a*a+4*ej2+2*a*eu+4*eu*ej+4*a*ej
    r=c*q*q
    et2=16+15/r+18/r**2
    certificates={
      'covariance_magnitude_at_least_one_over_2c':rational_certificate(-c*covariance-sp.Rational(1,2),c),
      'left_removal_moment_at_most_16':rational_certificate(16-m(2),c),
      'left_insertion_moment_at_most_25':rational_certificate(25-m(3),c),
      'gap_second_moment_at_most_5_over_c2':rational_certificate(5/c**2-second_s,c),
      'independent_right_bound_moment_at_most_116_over_c2':rational_certificate(116/c**2-et2,c),
    }
    assert 2*(16+25)*5 == 410
    assert 25*25*116 == 72500
    assert 3*5+300*116+sp.Rational(3,16)<35000
    assert 72500+35000<=110000
    assert 4*410==1640 and 4*110000==440000
    assert 1640+440000<500000
    return {'renewal_PGF_moments':True,'independent_eight_state_word_automaton':True,
            'exact_mean_density':str(sp.factor(mean_f)),
            'exact_count_covariance_density':str(sp.factor(covariance)),
            'uniform_moment_certificates':certificates,'all_constants':True}


def main():
    result={'status':'all exact local and symbolic checks passed',
            'geometry_checks':geometry_checks(),'symbolic_checks':symbolic_checks(),
            'scope':'Supports the separate written bulk cutoff-two theorem; conditional independence and boundary passage are written arguments, not a complete Lean proof.'}
    Path(__file__).with_name('cutoff_two_bulk_results.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps({k:v for k,v in result.items() if k!='symbolic_checks'},indent=2))
    print('PASS: renewal moments, independent 8-state automaton, uniform rational inequalities and all constants.')


if __name__=='__main__':main()
