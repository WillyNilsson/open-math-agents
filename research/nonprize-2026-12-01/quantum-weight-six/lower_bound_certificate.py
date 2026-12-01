#!/usr/bin/env python3
"""Exact coefficient certificate for the published W_opt(10,4,3) >= 6 bound.

No numerical solver is used. Krawtchouk and shadow transforms use Fraction.
The proof of applicability to every stabilizer is in PROOF.md.
"""
from fractions import Fraction as F
from math import comb
import json


def krawtchouk(i,j,n=10):
    return sum((-1)**s * 3**(i-s) * comb(j,s) * comb(n-j,i-s)
               for s in range(max(0,i-(n-j)),min(i,j)+1))


def audit():
    # For arbitrary A, coefficient-by-coefficient:
    # -sum_{j=1}^5 A_j = 6 A_0 - 9/64 sum A_j
    #   -(B_1-A_1)-(B_2-A_2)+2 Sh_1+4A_1+A_2+2A_3+A_10.
    # At A_0=1, sum A=64 and B_i=A_i (i=1,2), this reads
    # 3-sum_{j=1}^5 A_j = 2 Sh_1+4A_1+A_2+2A_3+A_10 >= 0.
    checked = []
    for j in range(11):
        left = F(-int(1 <= j <= 5))
        right = (6*int(j == 0)-F(9,64)
                 -(F(krawtchouk(1,j),64)-int(j == 1))
                 -(F(krawtchouk(2,j),64)-int(j == 2))
                 +2*F((-1)**j*krawtchouk(1,j),64)
                 +4*int(j == 1)+int(j == 2)+2*int(j == 3)+int(j == 10))
        if left != right:
            raise AssertionError(('identity coefficient mismatch',j,left,right))
        checked.append(str(left))
    return {
        'status':'PASS','arithmetic':'exact fractions',
        'coefficients_checked':11,'common_coefficient_vector':checked,
        'parameters':{'n':10,'k':4,'distance_at_least':3,'stabilizer_order':64},
        'identity':'3 - (A1+A2+A3+A4+A5) = 2 Sh1 + 4 A1 + A2 + 2 A3 + A10',
        'maximum_number_of_nonidentity_stabilizers_of_weight_at_most_five':3,
        'required_independent_generators':6,
        'conclusion':'W_opt(10,4,d>=3) >= 6',
        'scope':'All binary stabilizer codes, including degenerate and non-CSS codes. This certificate reproduces an existing lower bound.',
    }


if __name__ == '__main__':
    print(json.dumps(audit(),indent=2))
