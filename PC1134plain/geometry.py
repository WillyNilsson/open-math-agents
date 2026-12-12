"""Independent combinatorial checks of the local cycle construction in Appendix A."""
from collections import deque

tour = [(int(v[0]), int(v[1])) for v in
        '00 10 20 30 31 21 11 12 22 32 33 23 13 03 02 01'.split()]
directions = [(1,0), (0,1), (-1,0), (0,-1)]
tails = {(1,0):(3,0), (0,1):(2,3), (-1,0):(0,1), (0,-1):(1,0)}

def add(a,b):
    return (a[0]+b[0], a[1]+b[1])

def site(block, local):
    return add((4*block[0],4*block[1]),local)

def checked_cycles(nmax):
    old = set()
    edges = {}
    for n in range(1,nmax+1):
        region = {(i,j) for i in range(-n,n) for j in range(-n,n)}
        shell = region - old
        for b in sorted(shell):
            for x,y in zip(tour,tour[1:]+tour[:1]):
                edges[site(b,x)] = site(b,y)
        start = min(shell)
        todo = deque([start])
        unseen = shell - {start}
        tree = []
        while todo:
            b = todo.popleft()
            for d in directions:
                c = add(b,d)
                if c in unseen:
                    tree.append((b,d))
                    todo.append(c)
                    unseen.remove(c)
        assert not unseen and len(tree)==len(shell)-1
        if n>1:
            tree.append(((n-2,0),(1,0)))
        for b,d in tree:
            a = site(b,tails[d])
            c = site(add(b,d),tails[(-d[0],-d[1])])
            edges[a],edges[c] = edges[c],edges[a]
        if n>1:
            diff = [(v,w) for v,w in last.items() if edges[v]!=w]
            assert len(diff)==1 and diff[0][0]==site((n-2,0),tails[(1,0)])
            assert edges[diff[0][0]] not in last
            assert sum(v not in last and w in last for v,w in edges.items())==1
        assert set(edges)==set(edges.values()) and len(edges)==(8*n)**2
        origin = v = (0,0)
        seen = set()
        for _ in range((8*n)**2):
            assert v not in seen
            seen.add(v)
            w = edges[v]
            assert abs(v[0]-w[0])+abs(v[1]-w[1])==1
            v = w
        assert v==origin
        old, last = region,edges.copy()
    print(f'{nmax} cycles passed, sides 8 through {8*nmax}, {nmax-1} nested joins verified')

if __name__=='__main__':
    checked_cycles(32)
