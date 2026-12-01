#!/usr/bin/env python3
"""Independent exact census for the six-row basis of board code 10-4-3-c.

Run with the original code JSON as the first argument.  This complements the
project's unchanged native gate; it is not a substitute for that gate.
Research and implementation: ChatGPT (GPT-6 Astra Pro), directed by Willy Nilsson.
Original board code: @mathysrennela / Beam 1.0, 2026-11-19.
"""
import collections
import json
import pathlib
import sys

N = 10
MASK = (1 << N) - 1
BASIS = [
    'YYXZZIIIII', 'IIIIIZZZZZ', 'IIXXXZYYII',
    'YZIIXYZIYI', 'ZYIXIYIZIY', 'IZYZIIYIZY',
]


def rank(rows):
    pivots = {}
    for row in rows:
        while row:
            i = row.bit_length() - 1
            if i in pivots:
                row ^= pivots[i]
            else:
                pivots[i] = row
                break
    return len(pivots)


def span(rows):
    words = {0}
    for row in rows:
        words |= {word ^ row for word in words}
    return words


def commutator(a, b):
    return (((a & MASK) & (b >> N)).bit_count()
            + ((a >> N) & (b & MASK)).bit_count()) % 2


def weight(word):
    return ((word & MASK) | (word >> N)).bit_count()


def main():
    old = json.loads(pathlib.Path(sys.argv[1]).read_text())
    old_rows = [sum(1 << j for j in c['X'])
                | sum(1 << (N+j) for j in c['Z']) for c in old['checks']['S']]
    rows = [sum(1 << j for j, c in enumerate(s) if c in 'XY')
            | sum(1 << (N+j) for j, c in enumerate(s) if c in 'ZY') for s in BASIS]
    group = span(rows)
    assert group == span(old_rows) and len(group) == 64 and rank(rows) == 6
    assert all(commutator(a, b) == 0 for a in rows for b in rows)
    logical_counts = collections.Counter()
    for word in range(1 << (2*N)):
        if all(commutator(word, g) == 0 for g in rows) and word not in group:
            logical_counts[weight(word)] += 1
    result = {
        'auditor': 'root independent binary-symplectic implementation',
        'physical_qubits': N, 'rank': 6, 'logical_qubits': 4,
        'commuting': True, 'same_projective_stabilizer': True,
        'all_Paulis_checked': 1 << (2*N), 'distance': min(logical_counts),
        'logical_weight_distribution': dict(sorted(logical_counts.items())),
        'basis_weights': list(map(weight, rows)),
        'stabilizer_weight_distribution': dict(sorted(collections.Counter(map(weight, group)).items())),
        'low_weight_span_ranks': {str(w): rank([x for x in group if weight(x) <= w]) for w in range(N+1)},
        'no_unused_qubits': all(any((x | (x >> N)) & (1 << i) for x in rows) for i in range(N)),
    }
    assert result['distance'] == 3
    assert result['basis_weights'] == [5, 5, 6, 6, 6, 6]
    assert result['low_weight_span_ranks']['5'] == 2
    print(json.dumps(result, indent=2))


if __name__ == '__main__':
    main()
