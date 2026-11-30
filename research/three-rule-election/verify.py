"""Verify a three-voter election and its Banks, Slater, and Copeland winners.

Python 3.10+, standard library. Run from any directory.
"""
from collections import Counter
from functools import lru_cache
from itertools import combinations, permutations
from pathlib import Path
import json

def require(test, message):
    if not test:
        raise ValueError(message)

def majority(ballots):
    vs = set(ballots[0])
    require(len(ballots)==3 and len(vs)==50, 'Expected three voters and 50 candidates')
    require(all(len(b)==len(vs) and set(b)==vs for b in ballots),'Invalid ballot')
    where = [{x:i for i,x in enumerate(vote)} for vote in ballots]
    return {(a,b) for a in vs for b in vs if sum(p[a]<p[b] for p in where)>=2}

def maximal_transitive(vertices, edges):
    # In a tournament, a set is transitive precisely when it has no directed triangle.
    n = len(vertices)
    if not n:
        return set(), []
    triangles = []
    for i,j,k in combinations(range(n),3):
        a,b,c = vertices[i],vertices[j],vertices[k]
        if ((a,b) in edges) == ((b,c) in edges) == ((c,a) in edges):
            triangles.append((1<<i)|(1<<j)|(1<<k))
    all_bits=(1<<n)-1
    good=bytearray([1])*(1<<n)
    for cycle in triangles:
        free = all_bits ^ cycle
        subset = free
        while True:
            good[cycle|subset] = 0
            if not subset:break
            subset = (subset-1)&free
    acyclic=[]
    heads=set()
    for mask in range(1,all_bits+1):
        if not good[mask] or any(good[mask|(1<<i)] for i in range(n) if not mask&(1<<i)):
            continue
        subset = [u for i,u in enumerate(vertices) if mask&(1<<i)]
        acyclic.append(subset)
        top = [a for a in subset if all(a==b or (a,b) in edges for b in subset)]
        require(len(top)==1,'Transitive tournament has the wrong number of heads')
        heads.add(top[0])
    return heads,acyclic

def slater_dp(vertices, edges, weight):
    # For each set, try every possible last vertex. A preceding vertex u
    # incurs one reversal of weight w[u]*w[v] if v beats u.
    @lru_cache(None)
    def solve(mask):
        if not mask:
            return 0,frozenset()
        best=None
        heads=set()
        for i,v in enumerate(vertices):
            if mask & (1<<i):
                rest=mask^(1<<i)
                cost,first=solve(rest)
                cost+=sum(weight[v]*weight[u] for j,u in enumerate(vertices)
                          if rest&(1<<j) and (v,u) in edges)
                if best is None or cost<best:
                    best=cost;heads.clear()
                if cost==best:
                    heads.update(first or {v})
        return best,frozenset(heads)
    return solve((1<<len(vertices))-1)

def slater_permutations(vertices, edges, weight):
    best=None
    heads=Counter()
    for order in permutations(vertices):
        cost=sum(weight[a]*weight[b] for a,b in combinations(order,2) if (b,a) in edges)
        if best is None or cost<best:
            best=cost;heads.clear()
        if cost==best:
            heads[order[0]]+=1
    return best,heads

def main():
    data=json.loads(Path(__file__).with_name('ballots.json').read_text())
    ballots=data['ballots']
    blocks=data['blocks']
    edges=majority(ballots)
    vs=sorted(ballots[0])
    require(sorted(x for b in blocks for x in b)==vs,'Blocks fail to partition candidates')
    outer=list(range(len(blocks)))
    weight={i:len(b) for i,b in enumerate(blocks)}
    block_edges=set()
    for i,j in combinations(outer,2):
        outcomes={(u,v) in edges for u in blocks[i] for v in blocks[j]}
        require(len(outcomes)==1,'Between-block victories are not uniform')
        block_edges.add((i,j) if outcomes.pop() else (j,i))
    banks_outer, outer_chains=maximal_transitive(outer,block_edges)
    opt,slater_outer=slater_dp(outer,block_edges,weight)
    check,hist=slater_permutations(outer,block_edges,weight)
    require(check==opt and set(hist)==slater_outer,'Slater verification disagrees')
    banks=set();slater=set();cost=opt
    for i,block in enumerate(blocks):
        local_banks,chains=maximal_transitive(block,edges)
        if len(chains)==1 and set(chains[0])==set(block):
            local_cost,local_slater=0,local_banks
        else:
            local_cost,local_slater=slater_dp(block,edges,{u:1 for u in block})
        if i in banks_outer:banks.update(local_banks)
        if i in slater_outer:slater.update(local_slater)
        cost+=local_cost
        if i==0:
            print(f'Core: {len(chains)} maximal transitive sets, Banks {sorted(local_banks)}, '
                  f'Slater {sorted(local_slater)}, reversal cost {local_cost}.')
    wins=Counter(u for u,v in edges)
    copeland={u for u in vs if wins[u]==max(wins.values())}
    require(banks=={6,7,9,10,12,13,16,17,37} and slater=={19} and copeland=={11},
            'Winner data differ from the stated result')
    require(not(banks&slater or banks&copeland or slater&copeland),'Winner sets intersect')
    require(len(edges)==1225 and cost==278 and max(wins.values())==32,'Unexpected totals')
    print(f'Outer (block numbers 1 to 8): {len(outer_chains)} maximal transitive sets; '
          f'Banks blocks {sorted(i+1 for i in banks_outer)}; '
          f'{sum(hist.values())} optimal block orders, heads {sorted(i+1 for i in hist)}, '
          f'reversal cost {opt}.')
    print(f'{len(edges)} pairwise victories; full Slater cost {cost}.')
    print(f'Banks {sorted(banks)}; Slater {sorted(slater)}; Copeland {sorted(copeland)} '
          f'({max(wins.values())} wins).')
if __name__=='__main__':
    main()
