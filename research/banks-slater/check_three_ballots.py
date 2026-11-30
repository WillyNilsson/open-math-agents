"""Reconstruct the Ostergard--Vaskelainen election from three strict ballots.

Run with Python 3.10+ using only the standard library. Candidate labels start
at 1. Within a ballot the earlier candidate is preferred.
Published 14-candidate tournament: https://doi.org/10.1016/j.dam.2009.10.003
"""
from itertools import combinations

BALLOTS = [
    (2, 3, 4, 6, 7, 8, 9, 5, 13, 14, 1, 10, 11, 12),
    (1, 5, 6, 10, 11, 12, 4, 7, 8, 9, 13, 14, 2, 3),
    (14, 13, 12, 11, 10, 1, 3, 2, 9, 8, 7, 4, 5, 6),
]
REVERSED_BLOCKS = [
    ((13, 14), (1, 2, 3, 10, 11, 12)),
    ((10, 11, 12), (2, 3, 4, 7, 8, 9)),
    ((7, 8, 9), (5,)),
]

def members(mask):
    while mask:
        bit = mask & -mask
        yield bit.bit_length() - 1
        mask ^= bit


n = 14
labels = set(range(1, n + 1))
assert all(set(ballot) == labels and len(ballot) == n for ballot in BALLOTS)
reverse = {(a,b) for winners, losers in REVERSED_BLOCKS for a in winners for b in losers}
beats = [0] * n
for a, b in combinations(range(1, n + 1), 2):
    votes = sum(ballot.index(a) < ballot.index(b) for ballot in BALLOTS)
    lower_label_wins = votes >= 2
    assert lower_label_wins == ((b, a) not in reverse)
    winner, loser = (a,b) if lower_label_wins else (b,a)
    beats[winner - 1] |= 1 << (loser - 1)

full = (1 << n) - 1
cost = [0] * (full + 1)
for mask in range(1, full + 1):
    cost[mask] = min(cost[mask ^ (1 << v)] + (beats[v] & mask).bit_count()
                     for v in members(mask))  # Put v last.
slater = {v + 1 for v in range(n)
          if cost[full ^ (1 << v)] + n - 1 - beats[v].bit_count() == cost[full]}
banks = set()
for mask in range(1, full + 1):
    if cost[mask] or any(cost[mask | (1 << v)] == 0 for v in members(full ^ mask)):
        continue
    for v in members(mask):
        if (beats[v] & mask).bit_count() == mask.bit_count() - 1:
            banks.add(v + 1)
assert cost[full] == 18 and banks == {1, 4, 5, 13} and slater == {6}
print("91 pairwise majorities match the published tournament.")
print("Banks winners:", sorted(banks), "Slater winners:", sorted(slater),
      "Optimal ranking cost:", cost[full])
