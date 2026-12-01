#!/usr/bin/env python3
"""Enumerate the stabilizer span and greedily choose a minimum-weight basis.

Discovery/reproduction only; native QEC validation is required separately.
"""
import json
from pathlib import Path
import sys


def optimize(doc):
    n = doc['n']
    mask = (1 << n)-1
    rows = [sum(1 << i for i in r['X']) |
            (sum(1 << i for i in r['Z']) << n) for r in doc['checks']['S']]
    def weight(v):
        return ((v & mask) | (v >> n)).bit_count()
    span = {0}
    for r in rows:
        span |= {v ^ r for v in tuple(span)}
    pivots = {}
    chosen = []
    for v in sorted(span-{0},key=lambda v:(weight(v),v)):
        reduced = v
        while reduced:
            i = reduced.bit_length()-1
            if i in pivots:
                reduced ^= pivots[i]
            else:
                pivots[i] = reduced
                chosen.append(v)
                break
    strings = [''.join('IXZY'[((v >> i) & 1)+2*((v >> (n+i)) & 1)]
                       for i in range(n)) for v in chosen]
    return {'n':n,'rank':len(chosen),'group_order':len(span),
            'original_weights':list(map(weight,rows)),
            'basis_weights':list(map(weight,chosen)),'basis':strings}


if __name__ == '__main__':
    if len(sys.argv) != 2:
        raise SystemExit('usage: python3 optimize_basis.py original_code.json')
    print(json.dumps(optimize(json.loads(Path(sys.argv[1]).read_text())),indent=2))
