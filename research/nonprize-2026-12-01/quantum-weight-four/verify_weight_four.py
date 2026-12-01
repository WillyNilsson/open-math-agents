#!/usr/bin/env python3
"""Exact independent verification of a [[10,1,4]] weight-four stabilizer.

Standard library only. Signed Pauli multiplication verifies the stabilizer;
all 4^10 phase-free Pauli operators are then checked, without a search cutoff.
"""
from collections import Counter
import json

GENERATORS = [
    'XIIIIIZIZZ',
    'IXZIZIIIIZ',
    'IZXIIZZIII',
    'IIXXXIIIZI',
    'YIIIIXYZII',
    'XIIZZIIXII',
    'IXIXIYIYII',
    'IIIIZYXIYI',
    'ZIXIIIIYIY',
]

N = 10
MASK = (1 << N) - 1
PAULIS = 'IXZY'
PHASE = {('X','Z'):3, ('Z','X'):1, ('X','Y'):1,
         ('Y','X'):3, ('Z','Y'):3, ('Y','Z'):1}


def multiply(first, second):
    phase, a = first
    other_phase, b = second
    phase += other_phase
    letters = []
    for x, y in zip(a, b):
        phase += PHASE.get((x,y), 0)
        letters.append(PAULIS[PAULIS.index(x) ^ PAULIS.index(y)])
    return phase % 4, ''.join(letters)


def binary(word):
    x = sum((letter in 'XY') << i for i, letter in enumerate(word))
    z = sum((letter in 'ZY') << i for i, letter in enumerate(word))
    return x | (z << N)


def word(vector):
    return ''.join(PAULIS[((vector >> i) & 1) + 2 * ((vector >> (i+N)) & 1)]
                   for i in range(N))


def weight(vector):
    return ((vector & MASK) | (vector >> N)).bit_count()


def symplectic(first, second):
    return ((((first & MASK) & (second >> N)).bit_count()
              + ((first >> N) & (second & MASK)).bit_count()) & 1)


def verify():
    assert __debug__, 'Assertions must be enabled.'
    assert len(GENERATORS) == 9
    assert all(len(g) == N and set(g) <= set(PAULIS) for g in GENERATORS)
    assert all(sum(c != 'I' for c in g) == 4 for g in GENERATORS)
    for a in GENERATORS:
        for b in GENERATORS:
            assert multiply((0,a),(0,b)) == multiply((0,b),(0,a))

    signed = {(0, 'I'*N)}
    for g in GENERATORS:
        extension = {multiply(s, (0,g)) for s in signed}
        assert signed.isdisjoint(extension)
        signed |= extension
    assert len(signed) == 512
    assert (2, 'I'*N) not in signed
    assert all(phase in (0,2) for phase, _ in signed)
    stabilizer = {binary(g) for _, g in signed}
    assert len(stabilizer) == 512

    generators = list(map(binary, GENERATORS))
    centralizer = [v for v in range(1 << (2*N))
                   if all(symplectic(v,g) == 0 for g in generators)]
    assert len(centralizer) == 2048
    logical = sorted((weight(v),v) for v in centralizer if v not in stabilizer)
    assert logical[0][0] == 4
    logical_x = logical[0][1]
    logical_z = next(v for w,v in logical if w == 4 and symplectic(v,logical_x))
    assert logical_x not in stabilizer and logical_z not in stabilizer

    A = Counter(map(weight, stabilizer))
    B = Counter(map(weight, centralizer))
    L = Counter(w for w,_ in logical)
    assert A == {0:1, 4:10, 6:160, 8:285, 10:56}
    assert B == {0:1, 4:50, 5:72, 6:440, 7:240, 8:885, 9:200, 10:160}
    assert L[4] == 40
    return {
        'status':'PASS', 'n':N, 'k':1, 'distance':4,
        'maximum_generator_weight':4,
        'generators':GENERATORS,
        'stabilizer_rank':9,
        'signed_stabilizer_elements':len(signed),
        'minus_identity_present':False,
        'phase_free_Pauli_space_enumerated':1 << (2*N),
        'centralizer_size':len(centralizer),
        'stabilizer_weight_enumerator':dict(sorted(A.items())),
        'centralizer_weight_enumerator':dict(sorted(B.items())),
        'logical_weight_enumerator':dict(sorted(L.items())),
        'logical_X':word(logical_x), 'logical_Z':word(logical_z),
        'logical_pair_anticommutes':True,
        'arithmetic':'Exact integer and literal signed Pauli multiplication',
    }


if __name__ == '__main__':
    if not __debug__:
        raise SystemExit('Run without -O: assertions are part of verification.')
    print(json.dumps(verify(), indent=2))
