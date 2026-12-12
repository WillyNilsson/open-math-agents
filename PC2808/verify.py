"""Exact rational certificates for the two numerical lemmas. Python 3.9+."""
from fractions import Fraction as F
from math import isqrt, factorial

def atan_sum(q, n):
    return sum(F((-1)**i, (2*i+1)*q**(2*i+1)) for i in range(n))

p = F(31415926535,10**10)
assert 16*atan_sum(5,10)-4*atan_sum(239,3) > p
Q = 10**10
bounds = []
for n in range(1,64):
    left,right = F(n*n),F((n+1)**2)
    for _ in range(36):
        y = (left+right)/2
        # sqrt(z) <= (z/r+r)/2 for any positive r.
        rs = [F(isqrt(int((y-i*i)*Q*Q)),Q) for i in range(1,n+1)]
        slope = p/4-sum(1/(2*r) for r in rs)
        intercept = sum((i*i/r-r)/2 for i,r in enumerate(rs,1))
        lower = min(slope*n*n,slope*(n+1)**2)+intercept
        if lower > F(46,100)*n:
            bounds.append(lower/n)
            break
        if slope > 0:
            right = y
        else:
            left = y
    else:
        raise ArithmeticError(n)
print('Certified D1/n > 0.46 on', len(bounds), 'unit intervals')
s = F(19,50)
V = [F(1),F(1)]
for j in range(2,10):
    V.append(p*V[j-2]/(2*j))
a = {k:s**k/factorial(k)/V[k+1] for k in range(2,9)}
# a[k+2]/a[k] = 2(k+3)s^2/(p(k+1)(k+2)), decreasing.
ratio = 20*s*s/(p*8*9)
upper = s/F(46,100)+sum(a[k] for k in range(2,7))+(a[7]+a[8])/(1-ratio)
assert upper < F(99987,100000)
print('Certified infinite coefficient sum < 0.99987')
