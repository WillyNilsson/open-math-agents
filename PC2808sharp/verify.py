"""Rational proof of the planar threshold away from the first vertical band."""
from fractions import Fraction as F
from math import isqrt
def atan(q,n):
    return sum(F((-1)**i,(2*i+1)*q**(2*i+1)) for i in range(n))
P=31415926535
D=10**10
assert P < D*(16*atan(5,10)-4*atan(239,3))
assert D*(16*atan(5,11)-4*atan(239,4))<P+1
A=20613
B=10000
assert (P+1)*(A*A+B*B)<D*8*A*B
assert 4*P>12*D
# Tangent certificates on n^2 <= y <= (n+1)^2, with common denominator.
Q=10**12
def deficit(n,num=B,den=A):
    lo,hi=n*n*Q,(n+1)**2*Q
    for _ in range(34):
        y=(lo+hi)//2
        # sqrt(Y-i^2) <= (r_i + (Y-i^2)/r_i)/2.
        # r_i=R_i/Q. Round 1/r_i upwards, since Y-i^2 >=0.
        inv=inter=0
        for i in range(1,n+1):
            R=isqrt((y-Q*i*i)*Q)
            H=(Q*Q+R-1)//R
            inv+=H
            inter+=R-H*i*i
        slope=P*(Q//D)-2*inv
        lower=slope*(n if slope>=0 else n+1)**2-2*inter
        if lower*den>=4*Q*n*num:
            return True
        if slope>=0:
            hi=y
        else:
            lo=y
    return False
# The trapezoid estimate works starting at 640.
assert (F(1,2)-F(B,A))**2*640 > (2+F(1,640))/27
need=[n for n in range(2,640) if not deficit(n)]
print('Remaining bands:',len(need),min(need),max(need))
# For a >= 50/23 certify the 0.46 deficit here as well.
assert all(deficit(n,23,50) for n in need)
assert 50**2 < 7*23**2
assert need==list(range(2,59))
# Uniform fixed-point outer grid, denominator Q for a and t.
def certify(n):
    todo=[(A*(Q//B),(50*Q+22)//23,n*Q,(n+1)*Q)]
    boxes=0
    while todo:
        a,b,t,u=todo.pop()
        # Round roots UP before multiplying by b.
        N=n+sum((isqrt(u*u-(i*Q)**2)+1)*b//(Q*Q) for i in range(1,n+1))
        if 4*D*Q**3*N <= P*a*t*t or (n==2 and N==8 and 4*D*Q**3*7 <= P*a*t*t):
            boxes+=1
        elif (b-a)*n>4*(u-t):
            v=(a+b)//2
            assert a<v<b,(n,a,b,t,u,N)
            todo.extend([(a,v,t,u),(v,b,t,u)])
        else:
            v=(t+u)//2
            assert t<v<u,(n,a,b,t,u,N)
            todo.extend([(a,b,t,v),(a,b,v,u)])
    return boxes
print('Certified terminal rectangles:',sum(map(certify,need)))
