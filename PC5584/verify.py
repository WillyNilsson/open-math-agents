"""Finite exact diagnostics, not a pure representability or Lean checker."""
from fractions import Fraction as F
from math import ceil
count=0
for N in (8,9,16,31,128,1000):
    t=F(N,N+8)
    # Geometric spectrum with sum N and first entry t.
    for k in (1,8,17,100):
        tail=N*(1-t/N)**k
        r=max(2*N-k,ceil(tail/t),1)
        assert k+r>=2*N and 0<tail/r<=t
        assert t*sum((1-t/N)**i for i in range(k))+tail==N
        count+=1
    for d in (2,3,4,10,37):
        assert (1/t)**2 <= (1+F(8,N))**d
        assert N**2<=N**d
for n in range(1,8):
    assert 3*sum(j*j for j in range(n)) <= n**3
print(count,'exact compressions preserve trace and cap')
print('Dimension inequalities and small-number sums passed')
