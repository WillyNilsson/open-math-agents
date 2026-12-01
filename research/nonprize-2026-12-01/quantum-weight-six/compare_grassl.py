#!/usr/bin/env python3
"""Reproduce the basis comparison with Grassl's stored 2005 [[10,4,3]] code."""
from collections import Counter
from itertools import combinations, product
import json
from optimize_basis import optimize

ROWS = [
    ('1000110000','0001101010'),
    ('0001101010','1001011010'),
    ('0100111111','0001100110'),
    ('0001100110','0101011001'),
    ('0011111111','0000000000'),
    ('0000000000','0011111111'),
]


def audit():
    n = 10
    rows = [(sum(int(c) << i for i,c in enumerate(x)),
             sum(int(c) << i for i,c in enumerate(z))) for x,z in ROWS]
    def symp(a,b):
        return ((a[0] & b[1]).bit_count()+(a[1] & b[0]).bit_count()) % 2
    if any(symp(a,b) for a,b in combinations(rows,2)):
        raise AssertionError('The transcribed rows do not commute')
    span = {(0,0)}
    for x,z in rows:
        span |= {(u ^ x,v ^ z) for u,v in tuple(span)}
    if len(span) != 64:
        raise AssertionError('Rank is not six')
    central = Counter()
    logical = Counter()
    witness = None
    for w in range(1,4):
        for support in combinations(range(n),w):
            for letters in product((1,2,3),repeat=w):
                x = sum((a & 1) << q for q,a in zip(support,letters))
                z = sum((a >> 1) << q for q,a in zip(support,letters))
                if all(symp((x,z),g) == 0 for g in rows):
                    central[w] += 1
                    if (x,z) not in span:
                        logical[w] += 1
                        if witness is None:
                            witness = ''.join('IXZY'[((x >> q)&1)+2*((z >> q)&1)]
                                              for q in range(n))
    if logical[1] or logical[2] or not logical[3]:
        raise AssertionError('Distance is not exactly three')
    doc = {'n':n,'checks':{'S':[{'X':[i for i in range(n) if (x >> i)&1],
                               'Z':[i for i in range(n) if (z >> i)&1]}
                              for x,z in rows]}}
    result = optimize(doc)
    if result['basis_weights'] != [6]*6:
        raise AssertionError('The stored code does not yield the asserted basis')
    return {'status':'PASS',
            'source_url':'https://www.codetables.de/QECC/QECC.php?k=4&n=10&q=4',
            'source_last_modified':'2005-06-24','original_binary_rows':ROWS,
            **result,'exact_distance':3,
            'low_weight_centralizer_counts':dict(sorted(central.items())),
            'low_weight_logical_counts':dict(sorted(logical.items())),
            'logical_witness':witness,
            'method':'all stabilizer products and all Paulis of weights one through three'}


if __name__ == '__main__':
    print(json.dumps(audit(),indent=2))
