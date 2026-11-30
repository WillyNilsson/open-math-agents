from itertools import product
from math import comb


def continuant(conductances):
    previous, current = 1, conductances[0] + conductances[1]
    for i in range(1, len(conductances) - 1):
        diagonal = conductances[i] + conductances[i + 1]
        previous, current = current, diagonal * current - previous
    return current


def local_windows(conductances):
    return tuple((a + b, -b, b + c) for a, b, c in zip(
        conductances, conductances[1:], conductances[2:]
    ))


for m in range(2, 11):
    length = 2 * (m - 1)
    positive = (1, ) * m + (-1, ) * (m - 2)
    negative = (-1, ) * length
    assert len(positive) == len(negative) == length
    for r in range(1, 12):
        singular_count = 0
        for word in product((positive, negative), repeat=r):
            edges = sum(word, ())
            is_singular = continuant(edges) == 0
            assert is_singular == (r == m * word.count(negative))
            singular_count += is_singular
            windows = local_windows(edges)
            if windows:
                decoded = []
                for a, d, b in windows:
                    assert {a, d, b} <= {-2, -1, 0, 1, 2}
                    triple = (a + d, -d, b + d)
                    if decoded:
                        assert tuple(decoded[-2:]) == triple[:2]
                        decoded.append(triple[2])
                    else:
                        decoded.extend(triple)
                assert edges == tuple(decoded)
        assert singular_count == (comb(r, r // m) if r % m == 0 else 0)
print("Passed all fixed-alphabet words with 1–11 blocks, for degrees 2–10.")
