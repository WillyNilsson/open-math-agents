#!/usr/bin/env python3
"""Exact independent audit of a lighter basis of the known [[10,4,3]] code.

Standard library only. The parent and proposed rows are transcribed explicitly.
All 4^10 unsigned Paulis and all 2^6 signed stabilizer products are checked.
The global W_opt lower bound is a cited result, not inferred from this census.
"""
from collections import Counter
import json

N = 10
MASK = (1 << N) - 1
ORIGINAL = [
    'IIIIIZZZZZ', 'XIXYZXZIZX', 'ZIZXYZYIYZ',
    'IXXZYXIZXZ', 'IZZYXZIYZY', 'IIXXXIXXZZ',
]
PROPOSED = [
    'YYXZZIIIII', 'IIIIIZZZZZ', 'IIXXXZYYII',
    'YZIIXYZIYI', 'ZYIXIYIZIY', 'IZYZIIYIZY',
]


def binary(word):
    if len(word) != N or any(c not in 'IXYZ' for c in word):
        raise ValueError('Malformed Pauli')
    x = sum((1 << j) for j,c in enumerate(word) if c in 'XY')
    z = sum((1 << j) for j,c in enumerate(word) if c in 'ZY')
    return x | (z << N)


def string(v):
    return ''.join('IXZY'[((v >> i) & 1) + 2*((v >> (N+i)) & 1)]
                   for i in range(N))


def weight(v):
    return ((v & MASK) | (v >> N)).bit_count()


def commute(a,b):
    return (((a & MASK) & (b >> N)).bit_count()
            + ((a >> N) & (b & MASK)).bit_count()) % 2 == 0


def rank(rows):
    pivots = {}
    for r in rows:
        while r:
            p = r.bit_length()-1
            if p in pivots:
                r ^= pivots[p]
            else:
                pivots[p] = r
                break
    return len(pivots)


def product(a,b):
    """Multiply i^p X^x Z^z triples, preserving the full Pauli phase."""
    p,x,z = a
    q,u,v = b
    return ((p+q+2*(z & u).bit_count()) % 4, x ^ u, z ^ v)


def signed_products(words):
    rows = [binary(w) for w in words]
    hermitian = [((v & MASK & (v >> N)).bit_count() % 4,
                  v & MASK, v >> N) for v in rows]
    out = []
    for subset in range(1 << len(rows)):
        value = (0,0,0)
        for i,row in enumerate(hermitian):
            if (subset >> i) & 1:
                value = product(value,row)
        p,x,z = value
        rel_phase = (p-(x & z).bit_count()) % 4
        assert rel_phase in (0,2)
        out.append({'subset':subset,'binary':x | (z << N),
                    'sign':1 if rel_phase == 0 else -1})
    assert len({r['binary'] for r in out}) == 64
    assert not any(r['binary'] == 0 and r['sign'] == -1 for r in out)
    return out


def audit():
    if not __debug__:
        raise RuntimeError('Assertions must remain enabled')
    old = [binary(w) for w in ORIGINAL]
    new = [binary(w) for w in PROPOSED]
    assert rank(old) == rank(new) == 6
    assert all(commute(a,b) for a in new for b in new)
    assert all(commute(a,b) for a in old for b in old)
    oldproducts = signed_products(ORIGINAL)
    newproducts = signed_products(PROPOSED)
    oldspace = {r['binary'] for r in oldproducts}
    space = {r['binary'] for r in newproducts}
    assert space == oldspace
    relations = []
    for word,v in zip(PROPOSED,new):
        p = next(r for r in oldproducts if r['binary'] == v)
        relations.append({'word':word,
                          'parent_rows_one_based':[i+1 for i in range(6)
                                                   if (p['subset'] >> i) & 1],
                          'sign_of_parent_product':p['sign']})
    spans = {w:rank(v for v in space if weight(v) <= w) for w in range(N+1)}
    assert [weight(v) for v in new] == [5,5,6,6,6,6]
    assert spans[5] < 6 and spans[6] == 6

    stabilizer = Counter(weight(v) for v in space)
    centralizer = Counter()
    logical = Counter()
    witness = None
    for v in range(1 << (2*N)):
        if all(commute(v,g) for g in new):
            w = weight(v)
            centralizer[w] += 1
            if v not in space:
                logical[w] += 1
                if witness is None or w < weight(witness):
                    witness = v
    assert sum(centralizer.values()) == 1 << (N+4)
    assert sum(logical.values()) == (1 << (N+4))-64
    assert min(logical) == 3
    assert stabilizer[1] == stabilizer[2] == 0
    # No unused or individually fixed physical qubit: all three one-qubit
    # Paulis have nonzero syndrome at every coordinate.
    assert all(not all(commute(e,g) for g in new)
               for q in range(N) for e in
               (1 << q, 1 << (q+N), (1 << q) | (1 << (q+N))))
    # Keep the existing board's witness, separately from the census's choice.
    inherited = binary('IIIZIIZIIZ')
    assert weight(inherited) == 3 and inherited not in space
    assert all(commute(inherited,g) for g in new)
    return {
        'status':'PASS','n':N,'k':4,'rank':6,'exact_distance':3,
        'original_maximum_generator_weight':max(map(weight,old)),
        'revised_generator_weights':list(map(weight,new)),
        'optimal_basis_weight_for_this_group':6,
        'same_binary_stabilizer_row_space':True,
        'signed_stabilizer_size':64,'negative_identity_present':False,
        'unsigned_paulis_enumerated':1 << (2*N),
        'stabilizer_weight_counts':dict(sorted(stabilizer.items())),
        'centralizer_weight_counts':dict(sorted(centralizer.items())),
        'logical_weight_counts':dict(sorted(logical.items())),
        'rank_of_words_of_weight_at_most':spans,
        'logical_witness':string(witness),
        'inherited_logical_witness':string(inherited),
        'all_one_qubit_paulis_have_nonzero_syndrome':True,
        'signed_parent_basis_relations':relations,
        'scope':'Exact finite verification; global W_opt lower bound is separately cited from Wei et al.',
    }


if __name__ == '__main__':
    print(json.dumps(audit(),indent=2))
