#!/usr/bin/env python3
"""Exact independent-source certificates; Python standard library only.

This checks finite cases of the analytic all-size theorems in
LOCAL_SOURCES_AND_FULL_DYNAMICS.md. It does not solve PC-308.
"""
from fractions import Fraction as F
from itertools import product, combinations
from pathlib import Path
import json


def cycle_energy(s):
    return sum((s[i] + s[(i+1) % len(s)])**2 for i in range(len(s)))


def covariance_from_cycles(n, cycles):
    C = [[F(0) for _ in range(n)] for _ in range(n)]
    channels = []
    for vertices, weight in cycles:
        assert len(vertices) >= 3 and len(vertices) % 2 == 1
        assert len(set(vertices)) == len(vertices) and weight > 0
        for k, i in enumerate(vertices):
            j = vertices[(k+1) % len(vertices)]
            q = weight / 2
            C[i][i] += q
            C[j][j] += q
            C[i][j] += q
            C[j][i] += q
            channels.append((i, j, q))
    return C, channels


def check_architecture(name, n, cycles):
    C, channels = covariance_from_cycles(n, cycles)
    tr = sum(C[i][i] for i in range(n))
    selected = 2 * sum(map(sum, C))
    assert selected == 4 * tr
    minimum = None
    witness = None
    patterns = 0
    for s in product((-1, 0, 1), repeat=n):
        if not any(s):
            continue
        q = sum(w * (s[i]+s[j])**2 for i,j,w in channels)
        q2 = sum(C[i][j] * s[i]*s[j] for i in range(n) for j in range(n))
        assert q == q2
        for i in range(n):
            if s[i]:
                assert q >= C[i][i]
        if minimum is None or q < minimum:
            minimum, witness = q, s
        patterns += 1
    assert minimum == min(C[i][i] for i in range(n))
    return dict(name=name, n=n, trace=str(tr), selected_rate=str(selected),
                worst_rate=str(2*minimum), diagonal=[str(C[i][i]) for i in range(n)],
                witness=list(witness), patterns=patterns,
                independent_two_site_channel_terms=len(channels))


def main():
    cycle_checks = []
    for n in (3,5,7,9):
        vals = [cycle_energy(s) for s in product((-1,0,1), repeat=n) if any(s)]
        assert min(vals) == 2
        assert all(v >= 2 for v in vals)
        cycle_checks.append(dict(n=n, patterns=len(vals), minimum_edge_square_sum=min(vals)))
    examples = []
    examples.append(check_architecture('five_cycle', 5, [(tuple(range(5)), F(1,5))]))
    examples.append(check_architecture('complete_four_via_four_triangles', 4,
                         [(t,F(1,12)) for t in combinations(range(4),3)]))
    lines = []
    for x in range(3):
        lines.append((tuple(3*x+y for y in range(3)),F(1,18)))
    for y in range(3):
        lines.append((tuple(3*x+y for x in range(3)),F(1,18)))
    examples.append(check_architecture('three_by_three_periodic_grid',9,lines))
    bowtie = check_architecture('bow_tie_sharp_obstruction',5,
                              [((0,1,2),F(1,6)),((0,3,4),F(1,6))])
    assert bowtie['trace']=='1' and bowtie['selected_rate']=='4' and bowtie['worst_rate']=='1/3'
    # The analytic upper certificate at Gamma=4 uses only two test vectors:
    # d/2 <= min(a+b,2b), 4a+8b=1. Their affine crossing gives a=b=1/12.
    a=b=F(1,12)
    assert 4*a+8*b==1 and a+b==2*b==F(1,6)
    examples.append(bowtie)
    # Bipartite architecture: every plus-edge channel has a dark alternating record pair.
    s=(1,-1,1,-1)
    assert cycle_energy(s)==0
    result=dict(status='all exact source-architecture checks passed',
                cycle_lemma=cycle_checks, architectures=examples,
                bipartite_four_cycle_worst_rate='0',
                bow_tie_upper_bound='d <= 2 min(1/4-b,2b) <= 1/3',
                scope='finite exact examples; all-size proof is written, not Lean; no outcome-selection or PC-308 solution')
    out=Path(__file__).with_name('local_sources_results.json')
    out.write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps(result,indent=2))

if __name__=='__main__':
    main()
