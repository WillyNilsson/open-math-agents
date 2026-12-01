#!/usr/bin/env python3
"""Exact arithmetic and finite checks for W_opt(10,2,4)=6.

Python standard library only.  Run without -O so that assertions are enabled.
The structural symplectic proof is in PROOF.md; this is not a Lean proof.

The linear identity is credited to Yuxuan Zhang, 17 November 2026,
Optimal check weight for two-logical-qubit codes of lengths eleven and twelve,
Eq. (13)--(14).  The upper-bound generators are from Wei et al.,
arXiv:2601.19848v2, Appendix J, and are not a new construction.

This program and the proposed equality-case argument were prepared by an
OpenAI AI assistant at a user's direction, 1 December 2026.
"""
from collections import Counter
from fractions import Fraction as Q
from itertools import combinations, product
from math import comb
import json

if not __debug__:
    raise RuntimeError("Run without -O: this proof checker requires assertions.")

N, K, R, SIZE = 10, 2, 8, 256


def unit(i):
    return [Q(int(i == j)) for j in range(N + 1)]


def kraw(i, j):
    """[z^i] (1+3z)^(N-j) (1-z)^j, exactly."""
    return sum((-1)**s * 3**(i-s) * comb(N-j, i-s) * comb(j, s)
               for s in range(max(0, i-N+j), min(i, j)+1))


M = [[Q(kraw(i, j), SIZE) for j in range(N+1)] for i in range(N+1)]
SH = [[(-1)**j * M[i][j] for j in range(N+1)] for i in range(N+1)]
D = [[M[i][j] - int(i == j) for j in range(N+1)] for i in range(4)]

# Coefficient identity, before imposing any code constraints:
# 8 A0 - sum(A1..A5)
#   = -28(B0-A0)-12(B1-A1)-4(B2-A2)-(B3-A3)
#     + A1+3A2+3A3+A4+8T0+4T1.
lhs = [Q(8 if j == 0 else -1 if 1 <= j <= 5 else 0)
       for j in range(N+1)]
p = [0, 1, 3, 3, 1, 0, 0, 0, 0, 0, 0]
rhs = [sum(c*D[i][j] for i, c in enumerate([-28, -12, -4, -1]))
       + p[j] + 8*SH[0][j] + 4*SH[1][j] for j in range(N+1)]
assert lhs == rhs


def solve_unique(rows, values, ncols):
    """Exact Gauss--Jordan elimination, including consistency and full rank."""
    a = [[Q(x) for x in row] + [Q(v)] for row, v in zip(rows, values)]
    pivots = []
    for col in range(ncols):
        pivot = next((r for r in range(len(pivots), len(a)) if a[r][col]), None)
        if pivot is None:
            continue
        top = len(pivots)
        a[top], a[pivot] = a[pivot], a[top]
        scale = a[top][col]
        a[top] = [x/scale for x in a[top]]
        for r in range(len(a)):
            if r != top and a[r][col]:
                scale = a[r][col]
                a[r] = [x-scale*y for x, y in zip(a[r], a[top])]
        pivots.append(col)
    assert all(any(row[:-1]) or row[-1] == 0 for row in a)
    assert len(pivots) == ncols
    solution = [Q(0)]*ncols
    for r, col in enumerate(pivots):
        solution[col] = a[r][-1]
    assert all(sum(x*y for x, y in zip(row, solution)) == v
               for row, v in zip(rows, values))
    return solution, len(pivots)


# Eight independent weight <=5 generators imply sum(A1..A5)>=8.
# Nonnegativity in the exact identity forces A1=A2=A3=A4=T0=T1=0,
# and then A5=8.  These and the distance constraints give a unique A.
rows = [unit(i) for i in range(6)] + D + SH[:2]
values = [1, 0, 0, 0, 0, 8] + [0]*6
A, rank = solve_unique(rows, values, N+1)
assert A == list(map(Q, [1, 0, 0, 0, 0, 8, 50, 80, 55, 40, 22]))


def determinant(matrix):
    a = [[Q(x) for x in row] for row in matrix]
    answer = Q(1)
    for col in range(len(a)):
        pivot = next((r for r in range(col, len(a)) if a[r][col]), None)
        if pivot is None:
            return Q(0)
        if pivot != col:
            a[col], a[pivot] = a[pivot], a[col]
            answer *= -1
        answer *= a[col][col]
        for r in range(col+1, len(a)):
            scale = a[r][col]/a[col][col]
            a[r] = [x-scale*y for x, y in zip(a[r], a[col])]
    return answer


# Also check the smaller display matrix in PROOF.md, including its determinant.
reduced_rows = [D[0], D[1], D[2], SH[0], SH[1]]
reduced_matrix = [[SIZE*x for x in row[6:]] for row in reduced_rows]
reduced_rhs = [-SIZE*(row[0]+8*row[5]) for row in reduced_rows]
assert reduced_matrix == [
    [1, 1, 1, 1, 1], [6, 2, -2, -6, -10], [-3, -15, -11, 9, 45],
    [1, -1, 1, -1, 1], [6, -2, -2, 6, -10],
]
assert reduced_rhs == [247, -110, -605, 7, 50]
reduced_determinant = determinant(reduced_matrix)
assert reduced_determinant == -16384
assert solve_unique(reduced_matrix, reduced_rhs, 5)[0] == A[6:]


def transform(matrix, vec):
    return [sum(x*y for x, y in zip(row, vec)) for row in matrix]


B = transform(M, A)
T = transform(SH, A)
assert B == list(map(Q, [1, 0, 0, 0, 90, 248, 560, 1040, 1165, 760, 232]))
assert T == list(map(Q, [0, 0, 5, 0, 80, 216, 730, 720, 1480, 600, 265]))
assert sum(A) == 256 and sum(B) == sum(T) == 4096
assert T[2] == 5

# Finite last step of the structural proof: five disjoint weight-two
# shadow words identify their even span with the even-weight subspace of
# F_2^5.  A stabilizer intersection of dimension >=2 would contain two
# distinct nonzero weight-four binary masks whose sum must also be in it.
admissible_masks = [v for v in range(1, 32) if v.bit_count() == 4]
assert len(admissible_masks) == 5
assert all((u ^ v).bit_count() == 2
           for u, v in combinations(admissible_masks, 2))

# Independently check the publicly known weight-six upper-bound witness.
# Literal signed Pauli multiplication makes group signs explicit.
GENERATORS = [
    "XIIIXIYZZY", "ZIIIXYIYXZ", "IXIIYZYIZX", "IZIIIZZZYY",
    "IIXIIXZXXZ", "IIZIZIYYXX", "IIIXYZZYXI", "IIIZXYXZYI",
]
LOGICAL_WITNESS = "IXIZYIIXII"


def weight(s):
    return len(s) - s.count("I")


def commute(a, b):
    return sum(x != "I" and y != "I" and x != y
               for x, y in zip(a, b)) % 2 == 0


def mul_letter(a, b):
    if a == "I":
        return 0, b
    if b == "I":
        return 0, a
    if a == b:
        return 0, "I"
    return {("X", "Y"): (1, "Z"), ("Y", "Z"): (1, "X"),
            ("Z", "X"): (1, "Y"), ("Y", "X"): (3, "Z"),
            ("Z", "Y"): (3, "X"), ("X", "Z"): (3, "Y")}[a, b]


def multiply(a, b):
    phase = a[0] + b[0]
    letters = []
    for x, y in zip(a[1], b[1]):
        p, z = mul_letter(x, y)
        phase += p
        letters.append(z)
    return phase % 4, "".join(letters)


assert len(GENERATORS) == R and all(len(g) == N for g in GENERATORS)
assert all(weight(g) == 6 for g in GENERATORS)
assert all(commute(a, b) for a, b in combinations(GENERATORS, 2))
group = [(0, "I"*N)]
for g in GENERATORS:
    group += [multiply(h, (0, g)) for h in group]
phase_free_group = {h for _, h in group}
assert len(group) == len(phase_free_group) == SIZE
assert all(p % 2 == 0 for p, _ in group)
assert (2, "I"*N) not in group
assert len(phase_free_group) == 2**R  # rank R, encoding N-R=2 logical qubits
upper_spectrum = Counter(weight(h) for h in phase_free_group)

tested = {}
centralizer_counts = {}
logical_counts = {}
for w in range(1, 5):
    tested[w] = centralizer_counts[w] = logical_counts[w] = 0
    for support in combinations(range(N), w):
        for labels in product("XYZ", repeat=w):
            word = ["I"]*N
            for i, label in zip(support, labels):
                word[i] = label
            word = "".join(word)
            tested[w] += 1
            if all(commute(word, g) for g in GENERATORS):
                centralizer_counts[w] += 1
                if word not in phase_free_group:
                    logical_counts[w] += 1
    assert tested[w] == comb(N, w)*3**w
assert all(logical_counts[w] == 0 for w in range(1, 4))
assert logical_counts[4] > 0
assert weight(LOGICAL_WITNESS) == 4
assert all(commute(LOGICAL_WITNESS, g) for g in GENERATORS)
assert LOGICAL_WITNESS not in phase_free_group


def integers(vec):
    assert all(v.denominator == 1 for v in vec)
    return [int(v) for v in vec]


print(json.dumps({
    "status": "PASS",
    "claim": "W_opt(10,2,4)=6 for binary stabilizer codes, including degenerate codes",
    "scope": "Exact arithmetic certificates and exhaustive upper-witness checks; see PROOF.md for the structural proof",
    "linear_identity_coefficients_checked_exactly": N+1,
    "equality_constraint_count": len(rows),
    "equality_constraint_rank": rank,
    "displayed_five_by_five_determinant": int(reduced_determinant),
    "hypothetical_weight_five_A": integers(A),
    "hypothetical_weight_five_B": integers(B),
    "hypothetical_weight_five_shadow": integers(T),
    "weight_two_shadow_count": int(T[2]),
    "weight_four_binary_masks": admissible_masks,
    "distinct_mask_pairs_checked": comb(len(admissible_masks), 2),
    "upper_witness_stabilizer_rank": R,
    "upper_witness_maximum_generator_weight": 6,
    "upper_witness_stabilizer_weight_enumerator": dict(sorted(upper_spectrum.items())),
    "upper_witness_Paulis_tested_by_weight": tested,
    "upper_witness_centralizer_counts_by_weight": centralizer_counts,
    "upper_witness_logical_counts_by_weight": logical_counts,
    "upper_witness_distance": 4,
    "upper_witness_logical_Pauli": LOGICAL_WITNESS,
}, indent=2))
