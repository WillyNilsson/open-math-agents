"""Finite exact checks for the Riesz paper. Python 3.10+ standard library."""
from collections import defaultdict
from fractions import Fraction as Q
from itertools import combinations, product
from math import comb

if not __debug__:
    raise RuntimeError("Run with assertions enabled")


def solve(a, b):
    rows = [r[:] + [t] for r, t in zip(a, b)]
    for j in range(len(b)):
        assert rows[j][j] > 0  # positive definite Gram matrix
        rows[j] = [v / rows[j][j] for v in rows[j]]
        for i in range(len(b)):
            if i != j:
                rows[i] = [u - rows[i][j]*v for u, v in zip(rows[i], rows[j])]
    return [r[-1] for r in rows]


def wall(k):
    # H1-compatible polynomial model of the smooth end-strip step.
    # b=0 on [0,delta], square of smoothstep on [delta,2 delta].
    # Correct in y=3x-1 on x in [1/3,2/3] using y^2(1-y)^2.
    def lost(j, delta):
        # delta^(j+1) integral of (1+t)^j * (1-(3t^2-2t^3)^2)
        return delta**(j+1)*(Q(1,j+1)+sum(
            comb(j,h)*(Q(1,h+1)-Q(9,h+5)+Q(12,h+6)-Q(4,h+7))
            for h in range(j+1)))
    def gram(j):
        return (Q(1,j+3)-Q(2,j+4)+Q(1,j+5))/3
    a = [[gram(i+j) for i in range(k)] for j in range(k)]
    d, lam = 2*k, Q(1,8)
    for exp in range(4,110):
        delta = Q(1,2**exp)
        b = [sum(comb(j,h)*(-1)**(j-h)*3**h*lost(h,delta)
                 for h in range(j+1)) for j in range(k)]
        c = solve(a,b)
        bound = sum(map(abs,c))/16
        if (1+bound)**d <= 1+lam/2 and bound < 1:
            break
    else:
        raise AssertionError("wall amplitude")
    # Integrate the correction in the original x coordinate independently.
    def corrected(j):
        return sum(c[i]*comb(j,h)*gram(i+h) for i in range(k)
                   for h in range(j+1))/3**j
    assert all(corrected(j)==lost(j,delta) for j in range(k))
    assert 1-lam/2 > 0 and 1-(1-lam)*(1+bound)**d >= lam/2
    print(f"wall k={k} d={d} delta=2^-{exp} exact moments 0..{k-1}, height OK")


def rational_laws():
    n = 4
    counts = [0,2,4,5,9]
    prob = [Q(t,14) for t in (1,3,4,5,1)]
    assert sum(prob)==1 and sum(t*u for t,u in zip(counts,prob))==n
    deficit = {i:p*(n-j) for i,(p,j) in enumerate(zip(prob,counts)) if j<n}
    excess = {i:p*(j-n) for i,(p,j) in enumerate(zip(prob,counts)) if j>n}
    total = sum(deficit.values())
    assert total == sum(excess.values())
    laws = [(prob[2],{2:Q(1)})]
    for i,j in product(deficit,excess):
        c = deficit[i]*excess[j]/total
        a,b = c/(n-counts[i]),c/(counts[j]-n)
        laws.append((a+b,{i:a/(a+b),j:b/(a+b)}))
    def weights(den=None):
        out = [Q(0)]*len(prob)
        for mass,law in laws:
            assert sum(law.values())==1
            assert sum(counts[i]*p for i,p in law.items())==n
            keep = Q(int(den*mass),den) if den else mass
            for i,p in law.items():
                out[i] += keep*p
        return out
    assert weights()==prob
    for den in range(1,251):
        kept = weights(den)
        assert all(u<=v for u,v in zip(kept,prob))
        miss = 1-sum(kept)
        assert sum((u-v)*t for u,v,t in zip(prob,kept,counts))==miss*n
    print("rational laws: 250 denominators, missing number = n times missing weight")


def fixed_counts():
    tags = [0,0,1,1,1,2,3,3]
    K = len(tags)
    law = [Q(tags.count(i),K) for i in range(4)]
    for i,j in product(range(4),repeat=2):
        exact = Q(sum(a!=b and tags[a]==i and tags[b]==j
                      for a,b in product(range(K),repeat=2)),K*(K-1))
        assert exact == law[i]*law[j]+(law[i]*law[j]-(i==j)*law[i])/(K-1)
    print("ordered type-pair probabilities: 16 exact comparisons")


def labels(nsites):
    # Two distinct components with nonzero overlap, wedged with + / - labels.
    # Each site has two position modes. Bare components use the last two modes.
    def vector(sign):
        return {tuple(2*i+bit for i,bit in enumerate(bits))+(2*nsites+tail,):
                sign**sum(bits)*(1 if tail==0 else (3 if sign==1 else 2))
                for bits in product(range(2),repeat=nsites) for tail in (0,1)}
    def images(state, order):
        # All annihilation strings of the given order, in canonical order.
        out = defaultdict(lambda:defaultdict(int))
        for occupied,c in state.items():
            for idx in combinations(range(len(occupied)),order):
                active = tuple(occupied[i] for i in idx)
                left = tuple(x for x in occupied if x not in active)
                out[active][left] += c*(-1)**(sum(idx)-order*(order-1)//2)
        return out
    results = []
    for order in range(3):
        a,b = (images(vector(s),order) for s in (1,-1))
        nonzero = sum(sum(x*v.get(t,0) for t,x in u.items())!=0
                      for u,v in product(a.values(),b.values()))
        results.append(nonzero)
    return results


def gradient():
    # Tangent vectors of a square partition and of a real vector wave function.
    # Test the local identity, including nonzero norm gradients.
    h = [Q(3,5),Q(4,5)]
    for j in range(-10,11):
        dh = [-j*h[1],j*h[0]]
        v = [Q(2),Q(3),Q(4)]
        dv = [Q(j+1),Q(-2),Q(1)]
        norm = sum(x*x for x in v)
        proj = sum(x*y for x,y in zip(v,dv))
        rhs = sum(x*x for x in dv)-proj**2/norm
        lhs = Q(0)
        for m,t in zip(h,dh):
            kinetic = sum((m*y+t*x)**2 for x,y in zip(v,dv))
            lhs += kinetic-(m*proj+t*norm)**2/norm
        assert lhs==rhs
    print("kinetic minus amplitude-gradient identity: 21 exact comparisons")


if __name__ == "__main__":
    for k in range(1,7):
        wall(k)
    rational_laws()
    fixed_counts()
    gradient()
    for count in (2,3):
        nz = labels(count)
        print(f"{count} changed labels: nonzero cross entries of orders 0,1,2 = {nz}")
        assert nz[:2]==[0,0] and (nz[2]>0)==(count==2)
    print("Finite checks passed. These checks do not prove the continuum theorem.")
